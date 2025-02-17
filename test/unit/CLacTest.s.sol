// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.10;

import "./CapyfiBaseTest.sol"; 
import {Whitelist} from "src/contracts/Access/Whitelist.sol"; 
import {TokenErrorReporter} from "src/contracts/ErrorReporter.sol"; 

/**
 * @title CLacTest
 * @notice Test CLac with Whitelist contract
 */
contract CLacTest is CapyfiBaseTest {
    Whitelist internal whitelistContract;

    function setUp() public override {
        super.setUp();

        // Deploy Whitelist contract
        whitelistContract = new Whitelist();

        // Set admin from BaseTest as the initial admin
        whitelistContract.addWhitelistAdmin(admin);
        whitelistContract.renounceRole(whitelistContract.WHITELIST_ADMIN_ROLE(), address(this));
        whitelistContract.renounceRole(whitelistContract.DEFAULT_ADMIN_ROLE(), address(this));
    }

    function testAdminCanSetWhitelist() public {
        // Initially, cLac.whitelist() should be address(0) or whatever default
        assertEq(address(cLac.whitelist()), address(0), "whitelist should be unset by default");

        // Admin calls _setWhitelist
        vm.prank(admin);
        cLac._setWhitelist(whitelistContract);

        // Now the cLac's whitelist is the new contract
        assertEq(address(cLac.whitelist()), address(whitelistContract), "whitelist should be newly set");
    }

    function testNonAdminCannotSetWhitelist() public {
        // user1 attempts to set the whitelist => revert
        vm.prank(user1);
        vm.expectRevert(abi.encodeWithSelector(TokenErrorReporter.SetWhitelistAdminOwnerCheck.selector));
        cLac._setWhitelist(whitelistContract);

        // Confirm it did not change
        assertEq(address(cLac.whitelist()), address(0), "whitelist must still be unset");
    }

    // ----------------------------------------------------
    // TEST: Mint with NO whitelist set
    //       If address(whitelist) == address(0), no checks
    // ----------------------------------------------------
    function testMintWithoutWhitelist() public {
        // cLac has no whitelist set => anyone can mint
        assertEq(address(cLac.whitelist()), address(0), "no whitelist set initially");

        // user1 tries to mint => should succeed
        vm.prank(user1);
        cLac.mint{value: 1 ether}();

        uint256 bal = cLac.balanceOf(user1);
        assertGt(bal, 0, "user1 should have minted cTokens");
    }

    // ----------------------------------------------------
    // TEST: Setting a whitelist and requiring it
    // ----------------------------------------------------
    function testMintFailsIfUserNotWhitelisted() public {
        // Admin sets the Whitelist contract
        vm.prank(admin);
        cLac._setWhitelist(whitelistContract);

        // user1 is not whitelisted (WHITELISTED_ROLE) => revert
        vm.prank(user1);
        vm.expectRevert("WhitelistAccess: not whitelisted");
        cLac.mint{value: 1 ether}();
    }

    function testMintSucceedsIfUserIsWhitelisted() public {
        // Admin sets the Whitelist contract
        vm.prank(admin);
        cLac._setWhitelist(whitelistContract);

        // admin (as a WHITELIST_ADMIN) adds user1
        vm.prank(admin);
        whitelistContract.addWhitelisted(user1);

        // user1 is now whitelisted and can mint
        vm.prank(user1);
        cLac.mint{value: 2 ether}();

        // check cLAC balance
        uint256 cBal = cLac.balanceOf(user1);
        assertGt(cBal, 0, "should have minted cLAC tokens");
    }

    // ----------------------------------------------------
    // TEST: Directly sending ETH to cLac (receive/fallback)
    //       -> triggers mintInternal w/ _checkWhitelist
    // ----------------------------------------------------
    function testReceiveEtherRevertsIfSenderNotWhitelisted() public {
        // Admin sets the Whitelist contract
        vm.prank(admin);
        cLac._setWhitelist(whitelistContract);

        // user1 is not whitelisted => expect revert
        vm.prank(user1);
        // vm.expectRevert("WhitelistAccess: not whitelisted");
        (bool success, ) = address(cLac).call{value: 1 ether}("");
        assertFalse(success, "call should fail for non-whitelisted user");
    }


    function testReceiveEtherWorksForWhitelistedUser() public {
        // Admin sets the Whitelist contract
        vm.prank(admin);
        cLac._setWhitelist(whitelistContract);

        // add user1 to the whitelist
        vm.prank(admin);
        whitelistContract.addWhitelisted(user1);

        // user1 sends ETH directly to cLac => should succeed
        vm.prank(user1);
        (bool success, ) = address(cLac).call{value: 3 ether}("");
        assertTrue(success, "call should succeed for whitelisted user");

        // check cToken balance
        uint256 cBal = cLac.balanceOf(user1);
        assertGt(cBal, 0, "user1 should have minted via receive()");
    }

    // ----------------------------------------------------
    // TEST: Changing the whitelist mid-lifecycle
    // ----------------------------------------------------
    function testChangingWhitelistRemovesOldUser() public {
        // Step 1: Admin sets the Whitelist contract
        vm.startPrank(admin);
        cLac._setWhitelist(whitelistContract);
        // user1 is whitelisted
        whitelistContract.addWhitelisted(user1);
        vm.stopPrank();

        // user1 can mint
        vm.prank(user1);
        cLac.mint{value: 1 ether}();
        uint oldBal = cLac.balanceOf(user1);
        assertGt(oldBal, 0, "user1 minted under current whitelist");

        // Deploy a new Whitelist instance
        Whitelist secondList = new Whitelist();
        // Set admin in the new instance
        secondList.addWhitelistAdmin(admin);
        
        // secondList only whitelists user2, not user1
        vm.prank(admin);
        secondList.addWhitelisted(user2);

        // Step 2: Admin changes the cLac's whitelist to secondList
        vm.prank(admin);
        cLac._setWhitelist(secondList);

        // user1 is no longer whitelisted => revert
        vm.prank(user1);
        vm.expectRevert("WhitelistAccess: not whitelisted");
        cLac.mint{value: 1 ether}();

        // user2 can now mint
        vm.prank(user2);
        cLac.mint{value: 2 ether}();
        assertGt(cLac.balanceOf(user2), 0, "user2 minted from new whitelist");
    }
}
