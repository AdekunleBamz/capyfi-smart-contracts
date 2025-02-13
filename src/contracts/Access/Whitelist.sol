// SPDX-License-Identifier: BSD-3-Clause
pragma solidity ^0.8.10;

import {AccessControlEnumerable} from "openzeppelin-contracts/access/AccessControlEnumerable.sol";
import {WhitelistAccess} from "./WhitelistAccess.sol";

/**
 * @title Whitelist
 * @dev Whitelist contract
 */
contract Whitelist is AccessControlEnumerable, WhitelistAccess {
    bytes32 public constant WHITELIST_ADMIN_ROLE = keccak256("WHITELIST_ADMIN_ROLE");
    bytes32 public constant WHITELISTED_ROLE = keccak256("WHITELISTED_ROLE");

    constructor() {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(WHITELIST_ADMIN_ROLE, msg.sender);
    }

    modifier onlyWhitelistAdmin() {
        require(
            hasRole(WHITELIST_ADMIN_ROLE, msg.sender),
            "WhitelistAccess: caller does not have the WHITELIST_ADMIN_ROLE role"
        );
        _;
    }

    modifier onlyWhitelisted() {
        require(
            hasRole(WHITELISTED_ROLE, msg.sender), "WhitelistAccess: caller does not have the WHITELISTED_ROLE role"
        );
        _;
    }

    function addWhitelistAdmin(address account) public onlyWhitelistAdmin {
        _grantRole(WHITELIST_ADMIN_ROLE, account);
    }

    function removeWhitelistAdmin(address account) public onlyWhitelistAdmin {
        _revokeRole(WHITELIST_ADMIN_ROLE, account);
    }

    function addWhitelisted(address account) public onlyWhitelistAdmin {
        _grantRole(WHITELISTED_ROLE, account);
    }

    function removeWhitelisted(address account) public onlyWhitelistAdmin {
        _revokeRole(WHITELISTED_ROLE, account);
    }

    function isWhitelisted(address account) public view override returns (bool) {
        return hasRole(WHITELISTED_ROLE, account);
    }
}
