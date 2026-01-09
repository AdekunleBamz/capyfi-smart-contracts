// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.10;

import "forge-std/Test.sol";
import {MarketMath} from "src/contracts/lib/MarketMath.sol";

contract MarketMathTest is Test {
    uint256 constant MANTISSA = 1e18;

    // ============ Constants Tests ============

    function test_Constants() public pure {
        assertEq(MarketMath.MANTISSA_ONE, 1e18);
        assertEq(MarketMath.BPS_SCALE, 10_000);
        assertEq(MarketMath.BLOCKS_PER_YEAR, 2_628_000);
        assertEq(MarketMath.SECONDS_PER_YEAR, 365 days);
    }

    // ============ Basic Math Tests ============

    function test_Min() public pure {
        assertEq(MarketMath.min(10, 20), 10);
        assertEq(MarketMath.min(20, 10), 10);
        assertEq(MarketMath.min(10, 10), 10);
    }

    function test_Max() public pure {
        assertEq(MarketMath.max(10, 20), 20);
        assertEq(MarketMath.max(20, 10), 20);
        assertEq(MarketMath.max(10, 10), 10);
    }

    function test_SafeSub() public pure {
        assertEq(MarketMath.safeSub(100, 30), 70);
        assertEq(MarketMath.safeSub(30, 100), 0);
        assertEq(MarketMath.safeSub(100, 100), 0);
    }

    function test_AbsDiff() public pure {
        assertEq(MarketMath.absDiff(100, 30), 70);
        assertEq(MarketMath.absDiff(30, 100), 70);
        assertEq(MarketMath.absDiff(100, 100), 0);
    }

    function testFuzz_SafeSub(uint256 a, uint256 b) public pure {
        uint256 result = MarketMath.safeSub(a, b);
        if (a > b) {
            assertEq(result, a - b);
        } else {
            assertEq(result, 0);
        }
    }

    // ============ Mantissa Operations Tests ============

    function test_MulMantissa() public pure {
        // 100 * 1.5 = 150
        assertEq(MarketMath.mulMantissa(100e18, 15e17), 150e18);
        
        // 1000 * 0.5 = 500
        assertEq(MarketMath.mulMantissa(1000e18, 5e17), 500e18);
        
        // 100 * 1.0 = 100
        assertEq(MarketMath.mulMantissa(100e18, MANTISSA), 100e18);
    }

    function test_DivMantissa() public pure {
        // 100 / 2.0 = 50
        assertEq(MarketMath.divMantissa(100e18, 2e18), 50e18);
        
        // 100 / 0.5 = 200
        assertEq(MarketMath.divMantissa(100e18, 5e17), 200e18);
        
        // 100 / 0 = 0 (safe)
        assertEq(MarketMath.divMantissa(100e18, 0), 0);
    }

    function test_MulMantissas() public pure {
        // 1.5 * 2.0 = 3.0
        assertEq(MarketMath.mulMantissas(15e17, 2e18), 3e18);
        
        // 0.5 * 0.5 = 0.25
        assertEq(MarketMath.mulMantissas(5e17, 5e17), 25e16);
    }

    function test_DivMantissas() public pure {
        // 3.0 / 1.5 = 2.0
        assertEq(MarketMath.divMantissas(3e18, 15e17), 2e18);
        
        // 1.0 / 2.0 = 0.5
        assertEq(MarketMath.divMantissas(1e18, 2e18), 5e17);
        
        // X / 0 = 0 (safe)
        assertEq(MarketMath.divMantissas(1e18, 0), 0);
    }

    // ============ Exchange Rate Tests ============

    function test_CTokenToUnderlying() public pure {
        // 100 cTokens at 2.0 exchange rate = 200 underlying
        assertEq(MarketMath.cTokenToUnderlying(100e8, 2e18), 200e8);
        
        // 1000 cTokens at 1.5 exchange rate = 1500 underlying
        assertEq(MarketMath.cTokenToUnderlying(1000e8, 15e17), 1500e8);
    }

    function test_UnderlyingToCToken() public pure {
        // 200 underlying at 2.0 exchange rate = 100 cTokens
        assertEq(MarketMath.underlyingToCToken(200e8, 2e18), 100e8);
        
        // 1500 underlying at 1.5 exchange rate = 1000 cTokens
        assertEq(MarketMath.underlyingToCToken(1500e8, 15e17), 1000e8);
    }

    function testFuzz_ExchangeRateRoundTrip(uint256 cTokenAmount, uint256 exchangeRate) public pure {
        vm.assume(cTokenAmount > 0 && cTokenAmount < type(uint128).max);
        vm.assume(exchangeRate >= 1e18 && exchangeRate < type(uint128).max); // reasonable exchange rates (>= 1.0)
        
        uint256 underlying = MarketMath.cTokenToUnderlying(cTokenAmount, exchangeRate);
        uint256 backToCToken = MarketMath.underlyingToCToken(underlying, exchangeRate);
        
        // Should be approximately equal (may differ due to rounding, especially with small exchange rates)
        // Allow 0.01% tolerance for rounding errors
        assertApproxEqRel(backToCToken, cTokenAmount, 1e14);
    }

    // ============ Interest Rate Tests ============

    function test_BlockRateToAPR() public pure {
        // 1e-6 per block * 2,628,000 blocks = 2.628 APR (262.8%)
        uint256 ratePerBlock = 1e12; // 0.0001% per block
        uint256 apr = MarketMath.blockRateToAPR(ratePerBlock);
        assertEq(apr, ratePerBlock * MarketMath.BLOCKS_PER_YEAR);
    }

    function test_AprToBlockRate() public pure {
        uint256 apr = 5e16; // 5% APR
        uint256 blockRate = MarketMath.aprToBlockRate(apr);
        assertEq(blockRate, apr / MarketMath.BLOCKS_PER_YEAR);
    }

    function test_CalculateSimpleInterest() public pure {
        // 1000 principal, 10% APR, 1 year worth of blocks
        uint256 principal = 1000e18;
        uint256 ratePerBlock = MarketMath.aprToBlockRate(1e17); // 10% APR
        uint256 blocks = MarketMath.BLOCKS_PER_YEAR;
        
        uint256 interest = MarketMath.calculateSimpleInterest(principal, ratePerBlock, blocks);
        // Should be approximately 100 (10% of 1000)
        assertApproxEqRel(interest, 100e18, 1e15); // 0.1% tolerance
    }

    function test_CalculateBorrowIndex() public pure {
        uint256 currentIndex = 1e18;
        uint256 ratePerBlock = 1e12; // ~0.26% APR
        uint256 blocks = 100;
        
        uint256 newIndex = MarketMath.calculateBorrowIndex(currentIndex, ratePerBlock, blocks);
        assertTrue(newIndex > currentIndex);
    }

    // ============ Position Health Tests ============

    function test_CalculateBorrowingPower() public pure {
        // 1000 USD collateral with 75% collateral factor = 750 USD borrowing power
        assertEq(MarketMath.calculateBorrowingPower(1000e18, 75e16), 750e18);
        
        // 1000 USD collateral with 50% collateral factor = 500 USD borrowing power
        assertEq(MarketMath.calculateBorrowingPower(1000e18, 5e17), 500e18);
    }

    function test_CalculateLiquidity_Healthy() public pure {
        (uint256 liquidity, uint256 shortfall) = MarketMath.calculateLiquidity(1000e18, 500e18);
        assertEq(liquidity, 500e18);
        assertEq(shortfall, 0);
    }

    function test_CalculateLiquidity_Underwater() public pure {
        (uint256 liquidity, uint256 shortfall) = MarketMath.calculateLiquidity(500e18, 1000e18);
        assertEq(liquidity, 0);
        assertEq(shortfall, 500e18);
    }

    function test_CalculateLiquidity_Equal() public pure {
        (uint256 liquidity, uint256 shortfall) = MarketMath.calculateLiquidity(1000e18, 1000e18);
        assertEq(liquidity, 0);
        assertEq(shortfall, 0);
    }

    function test_IsLiquidatable() public pure {
        assertTrue(MarketMath.isLiquidatable(500e18, 1000e18));
        assertFalse(MarketMath.isLiquidatable(1000e18, 500e18));
        assertFalse(MarketMath.isLiquidatable(1000e18, 1000e18));
    }

    function test_CalculateHealthFactor() public pure {
        // 1500 collateral / 1000 borrow = 1.5 health factor
        assertEq(MarketMath.calculateHealthFactor(1500e18, 1000e18), 15e17);
        
        // 1000 / 1000 = 1.0 health factor
        assertEq(MarketMath.calculateHealthFactor(1000e18, 1000e18), 1e18);
        
        // No borrows = max health
        assertEq(MarketMath.calculateHealthFactor(1000e18, 0), type(uint256).max);
    }

    function testFuzz_HealthFactor(uint256 collateral, uint256 borrow) public pure {
        vm.assume(borrow > 0 && borrow < type(uint128).max);
        vm.assume(collateral < type(uint128).max);
        
        uint256 health = MarketMath.calculateHealthFactor(collateral, borrow);
        assertEq(health, (collateral * MANTISSA) / borrow);
    }

    // ============ Liquidation Tests ============

    function test_CalculateMaxRepay() public pure {
        // 1000 borrow with 50% close factor = 500 max repay
        assertEq(MarketMath.calculateMaxRepay(1000e18, 5e17), 500e18);
        
        // 1000 borrow with 25% close factor = 250 max repay
        assertEq(MarketMath.calculateMaxRepay(1000e18, 25e16), 250e18);
    }

    function test_CalculateSeizeTokens() public pure {
        uint256 repayAmount = 100e18;           // 100 tokens repaid
        uint256 liquidationIncentive = 108e16;  // 8% incentive
        uint256 borrowedPrice = 1e18;           // $1 per borrowed token
        uint256 collateralPrice = 2e18;         // $2 per collateral token
        uint256 exchangeRate = 1e18;            // 1:1 exchange
        
        uint256 seize = MarketMath.calculateSeizeTokens(
            repayAmount,
            liquidationIncentive,
            borrowedPrice,
            collateralPrice,
            exchangeRate
        );
        
        // Repay $100 worth, get $108 worth of collateral at $2 each = 54 cTokens
        assertEq(seize, 54e18);
    }

    function test_CalculateSeizeTokens_ZeroPrice() public pure {
        assertEq(MarketMath.calculateSeizeTokens(100e18, 108e16, 0, 1e18, 1e18), 0);
        assertEq(MarketMath.calculateSeizeTokens(100e18, 108e16, 1e18, 0, 1e18), 0);
        assertEq(MarketMath.calculateSeizeTokens(100e18, 108e16, 1e18, 1e18, 0), 0);
    }

    // ============ Utilization Tests ============

    function test_CalculateUtilizationRate() public pure {
        // 500 borrowed, 500 cash, 0 reserves = 50% utilization
        assertEq(MarketMath.calculateUtilizationRate(500e18, 500e18, 0), 5e17);
        
        // 800 borrowed, 200 cash, 0 reserves = 80% utilization
        assertEq(MarketMath.calculateUtilizationRate(200e18, 800e18, 0), 8e17);
        
        // No borrows = 0% utilization
        assertEq(MarketMath.calculateUtilizationRate(1000e18, 0, 0), 0);
    }

    function test_CalculateUtilizationRate_WithReserves() public pure {
        // 500 cash, 500 borrow, 100 reserves
        // Total assets = 500 + 500 - 100 = 900
        // Utilization = 500 / 900 = 55.55%
        uint256 utilization = MarketMath.calculateUtilizationRate(500e18, 500e18, 100e18);
        assertApproxEqRel(utilization, 555555555555555555, 1e15);
    }

    function test_CalculateReserveAddition() public pure {
        // 100 interest with 10% reserve factor = 10 to reserves
        assertEq(MarketMath.calculateReserveAddition(100e18, 1e17), 10e18);
        
        // 100 interest with 20% reserve factor = 20 to reserves
        assertEq(MarketMath.calculateReserveAddition(100e18, 2e17), 20e18);
    }

    // ============ Cap Tests ============

    function test_WouldExceedSupplyCap() public pure {
        // Under cap
        assertFalse(MarketMath.wouldExceedSupplyCap(500e18, 100e18, 1000e18));
        
        // At cap
        assertFalse(MarketMath.wouldExceedSupplyCap(900e18, 100e18, 1000e18));
        
        // Over cap
        assertTrue(MarketMath.wouldExceedSupplyCap(900e18, 200e18, 1000e18));
        
        // No cap (0 = unlimited)
        assertFalse(MarketMath.wouldExceedSupplyCap(1000000e18, 1000000e18, 0));
    }

    function test_WouldExceedBorrowCap() public pure {
        assertFalse(MarketMath.wouldExceedBorrowCap(500e18, 100e18, 1000e18));
        assertTrue(MarketMath.wouldExceedBorrowCap(900e18, 200e18, 1000e18));
        assertFalse(MarketMath.wouldExceedBorrowCap(1000000e18, 1000000e18, 0));
    }

    function test_RemainingCapacity() public pure {
        // 500 current, 1000 cap = 500 remaining
        assertEq(MarketMath.remainingCapacity(500e18, 1000e18), 500e18);
        
        // At cap
        assertEq(MarketMath.remainingCapacity(1000e18, 1000e18), 0);
        
        // Over cap
        assertEq(MarketMath.remainingCapacity(1100e18, 1000e18), 0);
        
        // No cap
        assertEq(MarketMath.remainingCapacity(500e18, 0), type(uint256).max);
    }
}
