// SPDX-License-Identifier: BSD-3-Clause
pragma solidity ^0.8.10;

import "../CToken.sol";
import "../PriceOracle.sol";
import "../ComptrollerInterface.sol";

/**
 * @title PositionHelper
 * @notice A helper contract for calculating user position metrics across markets
 * @dev Provides convenient read-only functions for UI and off-chain integrations
 */
contract PositionHelper {
    /// @notice The scale for mantissa-based calculations
    uint256 public constant MANTISSA_ONE = 1e18;

    /// @notice Position summary for a single market
    struct MarketPosition {
        address cToken;
        address underlying;
        uint256 supplyBalance;          // Underlying tokens supplied
        uint256 borrowBalance;          // Underlying tokens borrowed
        uint256 supplyBalanceValue;     // USD value of supply
        uint256 borrowBalanceValue;     // USD value of borrow
        uint256 collateralFactor;       // Collateral factor mantissa
        uint256 borrowingPower;         // USD borrowing power from this market
        uint256 exchangeRate;           // Current exchange rate
        bool isCollateral;              // Whether user has entered this market
    }

    /// @notice Aggregate position data for a user
    struct AggregatePosition {
        uint256 totalSupplyValue;       // Total USD value of all supplies
        uint256 totalBorrowValue;       // Total USD value of all borrows
        uint256 totalBorrowingPower;    // Total USD borrowing power
        uint256 availableBorrowPower;   // Remaining USD borrowing power
        uint256 healthFactor;           // Health factor (1e18 = 1.0)
        uint256 utilizationRate;        // Borrow / BorrowingPower (mantissa)
        bool isLiquidatable;            // Whether position can be liquidated
        uint256 liquidationThreshold;   // Shortfall if liquidatable
    }

    /// @notice Market overview data
    struct MarketOverview {
        address cToken;
        uint256 totalSupply;            // Total cTokens minted
        uint256 totalBorrows;           // Total underlying borrowed
        uint256 totalCash;              // Underlying in market
        uint256 totalReserves;          // Protocol reserves
        uint256 exchangeRate;           // Current exchange rate
        uint256 supplyRate;             // Supply APR per block
        uint256 borrowRate;             // Borrow APR per block
        uint256 utilizationRate;        // Borrow utilization
        uint256 underlyingPrice;        // Price from oracle
    }

    // ============ Single Market Functions ============

    /**
     * @notice Get a user's position in a single market
     * @param cToken The cToken market
     * @param oracle The price oracle
     * @param account The user account
     * @return position The user's position in this market
     */
    function getMarketPosition(
        CToken cToken,
        PriceOracle oracle,
        address account
    ) public view returns (MarketPosition memory position) {
        position.cToken = address(cToken);
        
        // Get exchange rate
        position.exchangeRate = cToken.exchangeRateStored();
        
        // Get balances
        uint256 cTokenBalance = cToken.balanceOf(account);
        position.supplyBalance = (cTokenBalance * position.exchangeRate) / MANTISSA_ONE;
        position.borrowBalance = cToken.borrowBalanceStored(account);
        
        // Get price
        uint256 price = oracle.getUnderlyingPrice(cToken);
        
        // Calculate values
        position.supplyBalanceValue = (position.supplyBalance * price) / MANTISSA_ONE;
        position.borrowBalanceValue = (position.borrowBalance * price) / MANTISSA_ONE;
        
        // Get collateral factor from comptroller
        ComptrollerInterface comptroller = cToken.comptroller();
        (bool isListed, uint256 collateralFactor) = _getMarketInfo(comptroller, address(cToken));
        
        if (isListed) {
            position.collateralFactor = collateralFactor;
            position.borrowingPower = (position.supplyBalanceValue * collateralFactor) / MANTISSA_ONE;
        }
        
        // Check if user has entered market
        position.isCollateral = _isInMarket(comptroller, account, address(cToken));
        
        // Try to get underlying address
        position.underlying = _getUnderlying(cToken);
    }

    /**
     * @notice Get overview of a market
     * @param cToken The cToken market
     * @param oracle The price oracle
     * @return overview The market overview
     */
    function getMarketOverview(
        CToken cToken,
        PriceOracle oracle
    ) public view returns (MarketOverview memory overview) {
        overview.cToken = address(cToken);
        overview.totalSupply = cToken.totalSupply();
        overview.totalBorrows = cToken.totalBorrows();
        overview.totalCash = cToken.getCash();
        overview.totalReserves = cToken.totalReserves();
        overview.exchangeRate = cToken.exchangeRateStored();
        overview.supplyRate = cToken.supplyRatePerBlock();
        overview.borrowRate = cToken.borrowRatePerBlock();
        overview.underlyingPrice = oracle.getUnderlyingPrice(cToken);
        
        // Calculate utilization
        if (overview.totalBorrows > 0) {
            uint256 totalAssets = overview.totalCash + overview.totalBorrows - overview.totalReserves;
            if (totalAssets > 0) {
                overview.utilizationRate = (overview.totalBorrows * MANTISSA_ONE) / totalAssets;
            }
        }
    }

    // ============ Aggregate Position Functions ============

    /**
     * @notice Get a user's aggregate position across all markets
     * @param comptroller The comptroller
     * @param oracle The price oracle
     * @param account The user account
     * @return aggregate The aggregate position data
     */
    function getAggregatePosition(
        ComptrollerInterface comptroller,
        PriceOracle oracle,
        address account
    ) external view returns (AggregatePosition memory aggregate) {
        CToken[] memory markets = _getAssetsIn(comptroller, account);
        
        for (uint256 i = 0; i < markets.length; i++) {
            MarketPosition memory pos = getMarketPosition(markets[i], oracle, account);
            
            aggregate.totalSupplyValue += pos.supplyBalanceValue;
            aggregate.totalBorrowValue += pos.borrowBalanceValue;
            
            if (pos.isCollateral) {
                aggregate.totalBorrowingPower += pos.borrowingPower;
            }
        }
        
        // Calculate derived metrics
        if (aggregate.totalBorrowingPower > aggregate.totalBorrowValue) {
            aggregate.availableBorrowPower = aggregate.totalBorrowingPower - aggregate.totalBorrowValue;
        }
        
        if (aggregate.totalBorrowValue > 0) {
            aggregate.healthFactor = (aggregate.totalBorrowingPower * MANTISSA_ONE) / aggregate.totalBorrowValue;
            aggregate.utilizationRate = (aggregate.totalBorrowValue * MANTISSA_ONE) / aggregate.totalBorrowingPower;
        } else {
            aggregate.healthFactor = type(uint256).max;
        }
        
        aggregate.isLiquidatable = aggregate.totalBorrowValue > aggregate.totalBorrowingPower;
        if (aggregate.isLiquidatable) {
            aggregate.liquidationThreshold = aggregate.totalBorrowValue - aggregate.totalBorrowingPower;
        }
    }

    /**
     * @notice Get positions for a user across multiple markets
     * @param cTokens Array of cToken markets
     * @param oracle The price oracle
     * @param account The user account
     * @return positions Array of market positions
     */
    function getMultipleMarketPositions(
        CToken[] calldata cTokens,
        PriceOracle oracle,
        address account
    ) external view returns (MarketPosition[] memory positions) {
        positions = new MarketPosition[](cTokens.length);
        for (uint256 i = 0; i < cTokens.length; i++) {
            positions[i] = getMarketPosition(cTokens[i], oracle, account);
        }
    }

    /**
     * @notice Get overview of multiple markets
     * @param cTokens Array of cToken markets
     * @param oracle The price oracle
     * @return overviews Array of market overviews
     */
    function getMultipleMarketOverviews(
        CToken[] calldata cTokens,
        PriceOracle oracle
    ) external view returns (MarketOverview[] memory overviews) {
        overviews = new MarketOverview[](cTokens.length);
        for (uint256 i = 0; i < cTokens.length; i++) {
            overviews[i] = getMarketOverview(cTokens[i], oracle);
        }
    }

    // ============ Liquidation Helper Functions ============

    /**
     * @notice Calculate if and how much of a position can be liquidated
     * @param cTokenBorrowed The cToken for the borrowed asset
     * @param cTokenCollateral The cToken for the collateral
     * @param oracle The price oracle
     * @param borrower The account to check
     * @param closeFactorMantissa The close factor
     * @param liquidationIncentiveMantissa The liquidation incentive
     * @return canLiquidate Whether the position is liquidatable
     * @return maxRepayAmount Maximum amount that can be repaid
     * @return seizeTokens Amount of collateral cTokens that would be seized
     */
    function getLiquidationInfo(
        CToken cTokenBorrowed,
        CToken cTokenCollateral,
        PriceOracle oracle,
        address borrower,
        uint256 closeFactorMantissa,
        uint256 liquidationIncentiveMantissa
    ) external view returns (
        bool canLiquidate,
        uint256 maxRepayAmount,
        uint256 seizeTokens
    ) {
        // Get borrow balance
        uint256 borrowBalance = cTokenBorrowed.borrowBalanceStored(borrower);
        if (borrowBalance == 0) {
            return (false, 0, 0);
        }
        
        // Calculate max repay
        maxRepayAmount = (borrowBalance * closeFactorMantissa) / MANTISSA_ONE;
        
        // Get prices
        uint256 borrowedPrice = oracle.getUnderlyingPrice(cTokenBorrowed);
        uint256 collateralPrice = oracle.getUnderlyingPrice(cTokenCollateral);
        
        if (borrowedPrice == 0 || collateralPrice == 0) {
            return (false, 0, 0);
        }
        
        // Calculate collateral to seize
        uint256 exchangeRate = cTokenCollateral.exchangeRateStored();
        
        // seize = repay * (borrowPrice / collateralPrice) * incentive / exchangeRate
        uint256 repayValue = (maxRepayAmount * borrowedPrice) / MANTISSA_ONE;
        uint256 seizeValue = (repayValue * liquidationIncentiveMantissa) / MANTISSA_ONE;
        uint256 seizeUnderlying = (seizeValue * MANTISSA_ONE) / collateralPrice;
        seizeTokens = (seizeUnderlying * MANTISSA_ONE) / exchangeRate;
        
        // Check if borrower has enough collateral
        uint256 collateralBalance = cTokenCollateral.balanceOf(borrower);
        canLiquidate = seizeTokens <= collateralBalance && seizeTokens > 0;
    }

    // ============ Internal Helper Functions ============

    function _getMarketInfo(
        ComptrollerInterface comptroller,
        address cToken
    ) internal view returns (bool isListed, uint256 collateralFactor) {
        // Try to call markets() - different comptroller versions may have different signatures
        (bool success, bytes memory data) = address(comptroller).staticcall(
            abi.encodeWithSignature("markets(address)", cToken)
        );
        
        if (success && data.length >= 64) {
            (isListed, collateralFactor) = abi.decode(data, (bool, uint256));
        }
    }

    function _isInMarket(
        ComptrollerInterface comptroller,
        address account,
        address cToken
    ) internal view returns (bool) {
        (bool success, bytes memory data) = address(comptroller).staticcall(
            abi.encodeWithSignature("checkMembership(address,address)", account, cToken)
        );
        
        if (success && data.length >= 32) {
            return abi.decode(data, (bool));
        }
        return false;
    }

    function _getAssetsIn(
        ComptrollerInterface comptroller,
        address account
    ) internal view returns (CToken[] memory) {
        (bool success, bytes memory data) = address(comptroller).staticcall(
            abi.encodeWithSignature("getAssetsIn(address)", account)
        );
        
        if (success && data.length > 0) {
            return abi.decode(data, (CToken[]));
        }
        return new CToken[](0);
    }

    function _getUnderlying(CToken cToken) internal view returns (address) {
        // Try to get underlying - will fail for CEther
        (bool success, bytes memory data) = address(cToken).staticcall(
            abi.encodeWithSignature("underlying()")
        );
        
        if (success && data.length >= 32) {
            return abi.decode(data, (address));
        }
        return address(0); // For CEther
    }
}
