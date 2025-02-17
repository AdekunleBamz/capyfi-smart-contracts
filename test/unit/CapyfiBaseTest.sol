// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.10;

import "forge-std/Test.sol";

import {Whitelist} from "src/contracts/Access/Whitelist.sol";
import {WhitelistAccess} from "src/contracts/Access/WhitelistAccess.sol";
import {CLac} from "src/contracts/CLac.sol";
import {SimplePriceOracle} from "src/contracts/SimplePriceOracle.sol";
import {ComptrollerInterface} from "src/contracts/ComptrollerInterface.sol";
import {InterestRateModel} from "src/contracts/InterestRateModel.sol";
import {CToken} from "src/contracts/CToken.sol";

import {MockComptroller} from "../mocks/MockComptroller.sol";
import {MockInterestRateModel} from "../mocks/MockInterestRateModel.sol";


contract CapyfiBaseTest is Test {
    // Some test addresses
    address internal admin;
    address internal priceSetter;
    address internal user1;
    address internal user2;
    address internal attacker;

    Whitelist internal whitelist;
    CLac internal cLac;
    SimplePriceOracle internal oracle;
    MockComptroller internal comptroller;
    MockInterestRateModel internal irModel;

    function setUp() public virtual {
        // create addresses
        admin = makeAddr("admin");
        priceSetter = makeAddr("priceSetter");
        user1 = makeAddr("user1");
        user2 = makeAddr("user2");
        attacker = makeAddr("attacker");

        // Give them some ETH
        vm.deal(admin, 100 ether);
        vm.deal(user1, 50 ether);
        vm.deal(user2, 50 ether);
        vm.deal(attacker, 50 ether);

        // Start deploying from admin
        vm.startPrank(admin);

        whitelist = new Whitelist();

        comptroller = new MockComptroller();
        irModel = new MockInterestRateModel();

        // Deploy cLAC
        cLac = new CLac(
            ComptrollerInterface(address(comptroller)),
            InterestRateModel(address(irModel)),
            2e26,       // initial exchange rate
            "Capyfi La Coin",
            "cLAC",
            8,
            payable(admin)
        );

        // Deploy Oracle
        oracle = new SimplePriceOracle();
        // Authorize `priceSetter` to set the price
        oracle.addAuthorizedAddress(priceSetter);

        vm.stopPrank();

        // Set initial price for cLAC
        vm.prank(priceSetter);
        oracle.setUnderlyingPrice(CToken(cLac), 1e18); // 1 LAC
    }
}
