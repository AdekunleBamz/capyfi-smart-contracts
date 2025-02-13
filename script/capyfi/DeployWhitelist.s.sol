// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

import { Script } from "forge-std/Script.sol";
import { Whitelist } from "../../src/contracts/Access/Whitelist.sol";
import { console } from "forge-std/console.sol";

contract DeployWhitelist is Script {
    function run(address account) external {
        // Deploy the Whitelist contract
        console.log("Deploying Whitelist contract...");

        vm.startBroadcast(account);

        Whitelist whitelist = new Whitelist();

        vm.stopBroadcast();

        console.log("Whitelist contract deployed at:", address(whitelist));
    }
}
