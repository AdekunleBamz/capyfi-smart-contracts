// SPDX-License-Identifier: BSD-3-Clause
pragma solidity ^0.8.10;

/**
 * @title MarketMath
 * @notice A library providing common math utilities for lending market calculations
 * @dev Designed for use across Capyfi protocol contracts. Includes exchange rate,
 *      interest rate, and position health calculations.
 */
library MarketMath {
    /// @notice The scale for mantissa-based calculations (1e18)
    uint256 public constant MANTISSA_ONE = 1e18;
    
    /// @notice The scale for basis points (10000 = 100%)
    uint256 public constant BPS_SCALE = 10_000;
    
    /// @notice Blocks per year for rate calculations (assuming ~12 second blocks)
    uint256 public constant BLOCKS_PER_YEAR = 2_628_000;
    
    /// @notice Seconds per year for timestamp-based calculations
    uint256 public constant SECONDS_PER_YEAR = 365 days;

    // ============ Basic Math ============

    /**
     * @notice Returns the minimum of two values
     * @param a First value
     * @param b Second value
     * @return The smaller value
     */
    function min(uint256 a, uint256 b) internal pure returns (uint256) {
        return a < b ? a : b;
    }

    /**
     * @notice Returns the maximum of two values
     * @param a First value
     * @param b Second value
     * @return The larger value
     */
    function max(uint256 a, uint256 b) internal pure returns (uint256) {
        return a > b ? a : b;
    }

    /**
     * @notice Safe subtraction that returns 0 if b > a
     * @param a Value to subtract from
     * @param b Value to subtract
     * @return Result or 0 if underflow would occur
     */
    function safeSub(uint256 a, uint256 b) internal pure returns (uint256) {
        return a > b ? a - b : 0;
    }

    /**
     * @notice Absolute difference between two values
     * @param a First value
     * @param b Second value
     * @return The absolute difference |a - b|
     */
    function absDiff(uint256 a, uint256 b) internal pure returns (uint256) {
        return a > b ? a - b : b - a;
    }

    // ============ Mantissa Operations ============

    /**
     * @notice Multiplies a value by a mantissa (scaled by 1e18)
     * @param value The base value
     * @param mantissa The mantissa multiplier (1e18 = 1x)
     * @return The result scaled back down
     */
    function mulMantissa(uint256 value, uint256 mantissa) internal pure returns (uint256) {
        return (value * mantissa) / MANTISSA_ONE;
    }

    /**
     * @notice Divides a value by a mantissa (scaled by 1e18)
     * @param value The base value
     * @param mantissa The mantissa divisor (1e18 = 1x)
     * @return The result scaled appropriately
     */
    function divMantissa(uint256 value, uint256 mantissa) internal pure returns (uint256) {
        if (mantissa == 0) return 0;
        return (value * MANTISSA_ONE) / mantissa;
    }

    /**
     * @notice Multiplies two mantissas together
     * @param a First mantissa
     * @param b Second mantissa
     * @return Result mantissa
     */
    function mulMantissas(uint256 a, uint256 b) internal pure returns (uint256) {
        return (a * b) / MANTISSA_ONE;
    }

    /**
     * @notice Divides two mantissas
     * @param a Numerator mantissa
     * @param b Denominator mantissa
     * @return Result mantissa
     */
    function divMantissas(uint256 a, uint256 b) internal pure returns (uint256) {
        if (b == 0) return 0;
        return (a * MANTISSA_ONE) / b;
    }

    // ============ Exchange Rate Calculations ============

    /**
     * @notice Converts cToken amount to underlying amount using exchange rate
     * @param cTokenAmount The amount of cTokens
     * @param exchangeRateMantissa The exchange rate mantissa
     * @return The equivalent underlying amount
     */
    function cTokenToUnderlying(
        uint256 cTokenAmount,
        uint256 exchangeRateMantissa
    ) internal pure returns (uint256) {
        return mulMantissa(cTokenAmount, exchangeRateMantissa);
    }

    /**
     * @notice Converts underlying amount to cToken amount using exchange rate
     * @param underlyingAmount The amount of underlying tokens
     * @param exchangeRateMantissa The exchange rate mantissa
     * @return The equivalent cToken amount
     */
    function underlyingToCToken(
        uint256 underlyingAmount,
        uint256 exchangeRateMantissa
    ) internal pure returns (uint256) {
        return divMantissa(underlyingAmount, exchangeRateMantissa);
    }

    // ============ Interest Rate Calculations ============

    /**
     * @notice Converts per-block rate to APR (Annual Percentage Rate)
     * @param ratePerBlock The interest rate per block (mantissa)
     * @return The annual rate (mantissa)
     */
    function blockRateToAPR(uint256 ratePerBlock) internal pure returns (uint256) {
        return ratePerBlock * BLOCKS_PER_YEAR;
    }

    /**
     * @notice Converts APR to per-block rate
     * @param apr The annual percentage rate (mantissa)
     * @return The per-block rate (mantissa)
     */
    function aprToBlockRate(uint256 apr) internal pure returns (uint256) {
        return apr / BLOCKS_PER_YEAR;
    }

    /**
     * @notice Calculates simple interest accrued over a number of blocks
     * @param principal The principal amount
     * @param ratePerBlock The interest rate per block (mantissa)
     * @param blocks Number of blocks elapsed
     * @return The interest accrued
     */
    function calculateSimpleInterest(
        uint256 principal,
        uint256 ratePerBlock,
        uint256 blocks
    ) internal pure returns (uint256) {
        return mulMantissa(principal, ratePerBlock * blocks);
    }

    /**
     * @notice Calculates the borrow index after accruing interest
     * @param currentIndex The current borrow index
     * @param ratePerBlock The borrow rate per block (mantissa)
     * @param blocks Number of blocks elapsed
     * @return The new borrow index
     */
    function calculateBorrowIndex(
        uint256 currentIndex,
        uint256 ratePerBlock,
        uint256 blocks
    ) internal pure returns (uint256) {
        uint256 interestFactor = ratePerBlock * blocks;
        return currentIndex + mulMantissa(currentIndex, interestFactor);
    }

    // ============ Position Health Calculations ============

    /**
     * @notice Calculates the collateral value adjusted by collateral factor
     * @param underlyingValue The underlying collateral value
     * @param collateralFactorMantissa The collateral factor (1e18 = 100%)
     * @return The adjusted collateral value (borrowing power)
     */
    function calculateBorrowingPower(
        uint256 underlyingValue,
        uint256 collateralFactorMantissa
    ) internal pure returns (uint256) {
        return mulMantissa(underlyingValue, collateralFactorMantissa);
    }

    /**
     * @notice Calculates the liquidity of a position
     * @param totalCollateralValue Total collateral value (adjusted by collateral factors)
     * @param totalBorrowValue Total borrow value
     * @return liquidity The excess liquidity (positive = healthy)
     * @return shortfall The shortfall (positive = underwater)
     */
    function calculateLiquidity(
        uint256 totalCollateralValue,
        uint256 totalBorrowValue
    ) internal pure returns (uint256 liquidity, uint256 shortfall) {
        if (totalCollateralValue > totalBorrowValue) {
            liquidity = totalCollateralValue - totalBorrowValue;
            shortfall = 0;
        } else {
            liquidity = 0;
            shortfall = totalBorrowValue - totalCollateralValue;
        }
    }

    /**
     * @notice Checks if a position is liquidatable
     * @param totalCollateralValue Total collateral value (adjusted)
     * @param totalBorrowValue Total borrow value
     * @return True if the position can be liquidated
     */
    function isLiquidatable(
        uint256 totalCollateralValue,
        uint256 totalBorrowValue
    ) internal pure returns (bool) {
        return totalBorrowValue > totalCollateralValue;
    }

    /**
     * @notice Calculates the health factor of a position
     * @param totalCollateralValue Total collateral value (adjusted)
     * @param totalBorrowValue Total borrow value
     * @return Health factor as mantissa (1e18 = 1.0 = at liquidation threshold)
     */
    function calculateHealthFactor(
        uint256 totalCollateralValue,
        uint256 totalBorrowValue
    ) internal pure returns (uint256) {
        if (totalBorrowValue == 0) return type(uint256).max;
        return divMantissas(totalCollateralValue, totalBorrowValue);
    }

    // ============ Liquidation Calculations ============

    /**
     * @notice Calculates the maximum repay amount for liquidation
     * @param borrowBalance The total borrow balance
     * @param closeFactorMantissa The close factor (max % that can be liquidated)
     * @return The maximum amount that can be repaid
     */
    function calculateMaxRepay(
        uint256 borrowBalance,
        uint256 closeFactorMantissa
    ) internal pure returns (uint256) {
        return mulMantissa(borrowBalance, closeFactorMantissa);
    }

    /**
     * @notice Calculates collateral to seize during liquidation
     * @param repayAmount Amount of debt being repaid
     * @param liquidationIncentiveMantissa Liquidation incentive (1.08e18 = 8% bonus)
     * @param borrowedAssetPrice Price of borrowed asset
     * @param collateralAssetPrice Price of collateral asset
     * @param collateralExchangeRateMantissa Exchange rate of collateral cToken
     * @return The amount of cTokens to seize
     */
    function calculateSeizeTokens(
        uint256 repayAmount,
        uint256 liquidationIncentiveMantissa,
        uint256 borrowedAssetPrice,
        uint256 collateralAssetPrice,
        uint256 collateralExchangeRateMantissa
    ) internal pure returns (uint256) {
        if (collateralAssetPrice == 0 || collateralExchangeRateMantissa == 0) {
            return 0;
        }
        
        // Calculate the value of debt being repaid in collateral terms
        uint256 repayValue = mulMantissa(repayAmount, borrowedAssetPrice);
        
        // Add liquidation incentive
        uint256 seizeValue = mulMantissa(repayValue, liquidationIncentiveMantissa);
        
        // Convert to collateral underlying amount
        uint256 seizeUnderlying = divMantissa(seizeValue, collateralAssetPrice);
        
        // Convert to cTokens
        return underlyingToCToken(seizeUnderlying, collateralExchangeRateMantissa);
    }

    // ============ Utilization & Reserve Calculations ============

    /**
     * @notice Calculates the utilization rate of a market
     * @param cash Total cash in market
     * @param borrows Total borrows
     * @param reserves Total reserves
     * @return Utilization rate as mantissa
     */
    function calculateUtilizationRate(
        uint256 cash,
        uint256 borrows,
        uint256 reserves
    ) internal pure returns (uint256) {
        if (borrows == 0) return 0;
        uint256 totalAssets = cash + borrows - reserves;
        if (totalAssets == 0) return 0;
        return (borrows * MANTISSA_ONE) / totalAssets;
    }

    /**
     * @notice Calculates the amount to add to reserves from interest
     * @param interestAccumulated Total interest accumulated
     * @param reserveFactorMantissa Reserve factor (portion going to reserves)
     * @return Amount to add to reserves
     */
    function calculateReserveAddition(
        uint256 interestAccumulated,
        uint256 reserveFactorMantissa
    ) internal pure returns (uint256) {
        return mulMantissa(interestAccumulated, reserveFactorMantissa);
    }

    // ============ Supply/Borrow Cap Calculations ============

    /**
     * @notice Checks if a supply would exceed the supply cap
     * @param currentSupply Current total supply in underlying
     * @param additionalSupply Amount being supplied
     * @param supplyCap Maximum allowed supply (0 = no cap)
     * @return True if supply would exceed cap
     */
    function wouldExceedSupplyCap(
        uint256 currentSupply,
        uint256 additionalSupply,
        uint256 supplyCap
    ) internal pure returns (bool) {
        if (supplyCap == 0) return false;
        return currentSupply + additionalSupply > supplyCap;
    }

    /**
     * @notice Checks if a borrow would exceed the borrow cap
     * @param currentBorrows Current total borrows
     * @param additionalBorrow Amount being borrowed
     * @param borrowCap Maximum allowed borrows (0 = no cap)
     * @return True if borrow would exceed cap
     */
    function wouldExceedBorrowCap(
        uint256 currentBorrows,
        uint256 additionalBorrow,
        uint256 borrowCap
    ) internal pure returns (bool) {
        if (borrowCap == 0) return false;
        return currentBorrows + additionalBorrow > borrowCap;
    }

    /**
     * @notice Calculates remaining capacity under a cap
     * @param current Current amount
     * @param cap Maximum allowed (0 = unlimited)
     * @return Remaining capacity (type(uint256).max if no cap)
     */
    function remainingCapacity(
        uint256 current,
        uint256 cap
    ) internal pure returns (uint256) {
        if (cap == 0) return type(uint256).max;
        return safeSub(cap, current);
    }
}
