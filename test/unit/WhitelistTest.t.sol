// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.10;

import "./CapyfiBaseTest.sol"; 
import {Whitelist} from "src/contracts/Access/Whitelist.sol"; 

// ---------------------------------------------------------------------
// Whitelist Tests
// ---------------------------------------------------------------------
contract WhitelistTest is CapyfiBaseTest {
    /// @notice Verifies that the deployer has the whitelist admin role by default
    function testInitialAdminRole() public view {
        // admin was the msg.sender in Whitelist's constructor
        bool isAdminRole = whitelist.hasRole(whitelist.WHITELIST_ADMIN_ROLE(), admin);
        assertTrue(isAdminRole, "admin should be whitelist admin");
    }

    /// @notice Ensures an admin can add a user to the whitelist
    function testAddUserToWhitelist() public {
        // user1 is not whitelisted
        assertFalse(whitelist.isWhitelisted(user1));

        // admin adds user1
        vm.prank(admin);
        whitelist.addWhitelisted(user1);

        // Now user1 is whitelisted
        assertTrue(whitelist.isWhitelisted(user1));
    }

    /// @notice Ensures a non-admin cannot add a user to the whitelist
    function testNonAdminCannotAddWhitelist() public {
        // user2 tries
        vm.prank(user2);
        vm.expectRevert("WhitelistAccess: caller does not have the WHITELIST_ADMIN_ROLE role");
        whitelist.addWhitelisted(user1);

        // still not whitelisted
        assertFalse(whitelist.isWhitelisted(user1));
    }

    /// @notice Ensures an admin can remove a user from the whitelist
    function testRemoveWhitelisted() public {
        // admin whitelists user1
        vm.startPrank(admin);
        whitelist.addWhitelisted(user1);
        assertTrue(whitelist.isWhitelisted(user1));

        // remove user1
        whitelist.removeWhitelisted(user1);
        vm.stopPrank();

        // user1 no longer whitelisted
        assertFalse(whitelist.isWhitelisted(user1));
    }

    /// @notice Ensures only an existing whitelist admin can add a new whitelist admin
    function testOnlyWhitelistAdminCanAddAdmin() public {
        // user2 tries to add user1 as a new whitelist admin => revert
        vm.prank(user2);
        vm.expectRevert("WhitelistAccess: caller does not have the WHITELIST_ADMIN_ROLE role");
        whitelist.addWhitelistAdmin(user1);

        // admin can successfully add user1 as an admin
        vm.prank(admin);
        whitelist.addWhitelistAdmin(user1);

        // Check the role
        bool hasAdminRole = whitelist.hasRole(whitelist.WHITELIST_ADMIN_ROLE(), user1);
        assertTrue(hasAdminRole, "user1 should have WHITELIST_ADMIN_ROLE now");
    }

    /// @notice Verifies that a newly added admin can also add addresses to the whitelist
    function testNewWhitelistAdminCanAddWhitelisted() public {
        // admin adds user2 as a new admin
        vm.startPrank(admin);
        whitelist.addWhitelistAdmin(user2);
        vm.stopPrank();

        // user2 is now an admin and can add user1 to the whitelist
        vm.prank(user2);
        whitelist.addWhitelisted(user1);
        assertTrue(whitelist.isWhitelisted(user1), "user1 should be whitelisted by user2");
    }

    /// @notice Ensures only a whitelist admin can remove another admin
    function testOnlyWhitelistAdminCanRemoveAdmin() public {
        // admin grants user1 the admin role
        vm.startPrank(admin);
        whitelist.addWhitelistAdmin(user1);
        vm.stopPrank();

        // user2 (non-admin) tries to remove admin from user1 => revert
        vm.prank(user2);
        vm.expectRevert("WhitelistAccess: caller does not have the WHITELIST_ADMIN_ROLE role");
        whitelist.removeWhitelistAdmin(user1);

        // admin can remove user1 as an admin
        vm.prank(admin);
        whitelist.removeWhitelistAdmin(user1);
        bool stillAdmin = whitelist.hasRole(whitelist.WHITELIST_ADMIN_ROLE(), user1);
        assertFalse(stillAdmin, "user1 should no longer have WHITELIST_ADMIN_ROLE");
    }
}