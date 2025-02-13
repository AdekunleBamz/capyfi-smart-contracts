// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.10;

import "./CapyfiBaseTest.sol";

contract SimplePriceOracleTest is CapyfiBaseTest {

    /// @notice Verifies that unauthorized addresses cannot set the direct price
    function testNonAuthorizedCannotSetPrice() public {
        vm.prank(user2);
        vm.expectRevert("Only the owner or an authorized address can call this function");
        oracle.setDirectPrice(address(cLac), 2e18);
    }

    /// @notice Verifies that the authorized priceSetter can set the underlying price
    function testAuthorizedPriceSetterCanSetPrice() public {
        vm.prank(priceSetter);
        oracle.setUnderlyingPrice(CToken(cLac), 5e18);

        uint newP = oracle.getUnderlyingPrice(cLac);
        assertEq(newP, 5e18);
    }

    /// @notice Verifies that the oracle's owner (admin) can update the price
    function testOwnerCanUpdatePrice() public {
        vm.prank(admin);
        oracle.setUnderlyingPrice(CToken(cLac), 10e18);

        uint p = oracle.getUnderlyingPrice(cLac);
        assertEq(p, 10e18);
    }

    /// @notice Verifies that only the owner can add a new authorized address
    function testOnlyOwnerCanAddAuthorizedAddress() public {
        // user2 attempts to add user1 as an authorized address
        vm.prank(user2);
        vm.expectRevert("Ownable: caller is not the owner");
        oracle.addAuthorizedAddress(user1);

        // admin (owner) can add user1
        vm.prank(admin);
        oracle.addAuthorizedAddress(user1);
        // Confirm user1 is authorized
        bool isAuthorized = oracle.authorizedAddresses(user1);
        assertTrue(isAuthorized, "user1 should now be authorized");
    }

    /// @notice Verifies that an authorized address can set a direct price
    function testAuthorizedAddressCanSetDirectPrice() public {
        // Admin authorizes user1
        vm.prank(admin);
        oracle.addAuthorizedAddress(user1);

        // user1 sets a price
        vm.prank(user1);
        oracle.setDirectPrice(address(cLac), 2e18);

        uint storedPrice = oracle.assetPrices(address(cLac));
        assertEq(storedPrice, 2e18, "Expected direct price to match");
    }

    /// @notice Verifies that only the owner can remove an authorized address
    function testOnlyOwnerCanRemoveAuthorizedAddress() public {
        // Admin adds user1
        vm.prank(admin);
        oracle.addAuthorizedAddress(user1);
        assertTrue(oracle.authorizedAddresses(user1), "user1 should be authorized");

        // Non-owner tries to remove user1 => revert
        vm.prank(user2);
        vm.expectRevert("Ownable: caller is not the owner");
        oracle.removeAuthorizedAddress(user1);

        // Now owner removes user1
        vm.prank(admin);
        oracle.removeAuthorizedAddress(user1);
        assertFalse(oracle.authorizedAddresses(user1), "user1 should no longer be authorized");
    }

    /// @notice Verifies that a removed authorized address can no longer set prices
    function testRemovedAuthorizedAddressCannotSetPrice() public {
        // Admin adds user1 as authorized
        vm.prank(admin);
        oracle.addAuthorizedAddress(user1);

        // Now admin removes user1
        vm.prank(admin);
        oracle.removeAuthorizedAddress(user1);

        // user1 tries to set price => revert
        vm.prank(user1);
        vm.expectRevert("Only the owner or an authorized address can call this function");
        oracle.setUnderlyingPrice(CToken(cLac), 20e18);
    }
}