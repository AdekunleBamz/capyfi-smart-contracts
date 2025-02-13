// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

import { Config } from "./Config.sol";


contract ProdConfig is Config {
    address constant MULTISIG_ADDRESS = 0x8D3bdc2E35097B46Cd5Cc13808e47d79AF5FbB3C;

    function getInterestRateModels() public pure override returns (CInterestRateModel[] memory models) {
        models = new CInterestRateModel[](6);

        // Dynamically add elements to the array using push
        models[0] = (
            CInterestRateModel({
                name: "IRM_UXD_Updateable",
                modelType: InterestRateModelType.JumpRateModelV2,
                args: InterestRateModelArgs({
                    baseRatePerYear: 0,
                    multiplierPerYear: 0.15e18,
                    jumpMultiplierPerYear: 1.09e18,
                    kink: 0.8e18,
                    owner: MULTISIG_ADDRESS
                })
            })
        );

        models[1] = (
            CInterestRateModel({
                name: "IRM_WETH_Updateable",
                modelType: InterestRateModelType.JumpRateModelV2,
                args: InterestRateModelArgs({
                    baseRatePerYear: 0,
                    multiplierPerYear: 0.05e18,
                    jumpMultiplierPerYear: 6e18,
                    kink: 0.8e18,
                    owner: MULTISIG_ADDRESS
                })
            })
        );

        models[2] = (
            CInterestRateModel({
                name: "IRM_LAC_Updateable",
                modelType: InterestRateModelType.JumpRateModelV2,
                args: InterestRateModelArgs({
                    baseRatePerYear: 0.02e18,
                    multiplierPerYear: 0.28e18,
                    jumpMultiplierPerYear: 6e18,
                    kink: 0.8e18,
                    owner: MULTISIG_ADDRESS
                })
            })
        );

        models[3] = (
            CInterestRateModel({
                name: "IRM_WBTC_Updateable",
                modelType: InterestRateModelType.JumpRateModelV2,
                args: InterestRateModelArgs({
                    baseRatePerYear: 0,
                    multiplierPerYear: 0.015e18,
                    jumpMultiplierPerYear: 1e18,
                    kink: 0.8e18,
                    owner: MULTISIG_ADDRESS
                })
            })
        );

        models[4] = (
            CInterestRateModel({
                name: "IRM_USDT_Updateable",
                modelType: InterestRateModelType.JumpRateModelV2,
                args: InterestRateModelArgs({
                    baseRatePerYear: 0,
                    multiplierPerYear: 0.08e18,
                    jumpMultiplierPerYear: 1.09e18,
                    kink: 0.8e18,
                    owner: MULTISIG_ADDRESS
                })
            })
        );

        models[5] = (
            CInterestRateModel({
                name: "IRM_USDC_Updateable",
                modelType: InterestRateModelType.JumpRateModelV2,
                args: InterestRateModelArgs({
                    baseRatePerYear: 0,
                    multiplierPerYear: 0.015e18,
                    jumpMultiplierPerYear: 1.09e18,
                    kink: 0.8e18,
                    owner: MULTISIG_ADDRESS
                })
            })
        );

        return models;
    }

    function getCTokens() public pure override returns (CTokenInfo[] memory cTokens) {
        cTokens = new CTokenInfo[](6);
        cTokens[0] = (
            CTokenInfo({
                cTokenType: CTokenType.CErc20Delegator,
                args: CTokenArgs({
                    underlying: 0x0000000000000000000000000000000000000000,
                    unitroller: 0x0000000000000000000000000000000000000000,
                    interestRateModel: 0x0000000000000000000000000000000000000000,
                    initialExchangeRateMantissa: 200_000_000_000_000_000_000_000_000,
                    name: "Capyfi Criptodolar UXD",
                    symbol: "cUXD",
                    decimals: 8,
                    admin: 0x0000000000000000000000000000000000000000,
                    implementation: 0x0000000000000000000000000000000000000000
                }),
                config: CtokenConfig({
                    collateralFactor: 0,
                    underlyingPrice: 1_000_000_000_000_000_000,
                    reserveFactor: 0.075e18
                })
            })
        );

        cTokens[1] = (
            CTokenInfo({
                cTokenType: CTokenType.CLAC,
                args: CTokenArgs({
                    underlying: 0xEeeeeEeeeEeEeeEeEeEeeEEEeeeeEeeeeeeeEEeE,
                    unitroller: 0x0000000000000000000000000000000000000000,
                    interestRateModel: 0x0000000000000000000000000000000000000000,
                    initialExchangeRateMantissa: 200_000_000_000_000_000_000_000_000,
                    name: "Capyfi La Coin",
                    symbol: "cLAC",
                    decimals: 8,
                    admin: 0x0000000000000000000000000000000000000000,
                    implementation: 0x0000000000000000000000000000000000000000
                }),
                config: CtokenConfig({
                    collateralFactor: 0.75e18,
                    underlyingPrice: 11_548_500_000_000_000,
                    reserveFactor: 0.5e18
                })
            })
        );

        cTokens[2] = (
            CTokenInfo({
                cTokenType: CTokenType.CErc20Delegator,
                args: CTokenArgs({
                    underlying: 0x0000000000000000000000000000000000000000,
                    unitroller: 0x0000000000000000000000000000000000000000,
                    interestRateModel: 0x0000000000000000000000000000000000000000,
                    initialExchangeRateMantissa: 200_000_000_000_000_000_000_000_000,
                    name: "Capyfi Wrapped Ether",
                    symbol: "cWETH",
                    decimals: 8,
                    admin: 0x0000000000000000000000000000000000000000,
                    implementation: 0x0000000000000000000000000000000000000000
                }),
                config: CtokenConfig({
                    collateralFactor: 0.825e18,
                    underlyingPrice: 2_654_640_000_000_000_000_000,
                    reserveFactor: 0.1e18
                })
            })
        );

        cTokens[3] = (
            CTokenInfo({
                cTokenType: CTokenType.CErc20Delegator,
                args: CTokenArgs({
                    underlying: 0x0000000000000000000000000000000000000000,
                    unitroller: 0x0000000000000000000000000000000000000000,
                    interestRateModel: 0x0000000000000000000000000000000000000000,
                    initialExchangeRateMantissa: 20_000_000_000_000_000,
                    name: "Capyfi Wrapped Bitcoin",
                    symbol: "cWBTC",
                    decimals: 8,
                    admin: 0x0000000000000000000000000000000000000000,
                    implementation: 0x0000000000000000000000000000000000000000
                }),
                config: CtokenConfig({
                    collateralFactor: 0.7e18,
                    underlyingPrice: 969_166_300_000_000_000_000_000_000_000_000,
                    reserveFactor: 0.1e18
                })
            })
        );

        cTokens[4] = (
            CTokenInfo({
                cTokenType: CTokenType.CErc20Delegator,
                args: CTokenArgs({
                    underlying: 0x0000000000000000000000000000000000000000,
                    unitroller: 0x0000000000000000000000000000000000000000,
                    interestRateModel: 0x0000000000000000000000000000000000000000,
                    initialExchangeRateMantissa: 200000000000000,
                    name: "Capyfi USDT",
                    symbol: "cUSDT",
                    decimals: 8,
                    admin: 0x0000000000000000000000000000000000000000,
                    implementation: 0x0000000000000000000000000000000000000000
                }),
                config: CtokenConfig({
                    collateralFactor: 0,
                    underlyingPrice: 1000000000000000000000000000000,
                    reserveFactor: 0.15e18
                })
            })
        );

        cTokens[5] = (
            CTokenInfo({
                cTokenType: CTokenType.CErc20Delegator,
                args: CTokenArgs({
                    underlying: 0x0000000000000000000000000000000000000000,
                    unitroller: 0x0000000000000000000000000000000000000000,
                    interestRateModel: 0x0000000000000000000000000000000000000000,
                    initialExchangeRateMantissa: 200000000000000,
                    name: "Capyfi USDC",
                    symbol: "cUSDC",
                    decimals: 8,
                    admin: 0x0000000000000000000000000000000000000000,
                    implementation: 0x0000000000000000000000000000000000000000
                }),
                config: CtokenConfig({
                    collateralFactor: 0,
                    underlyingPrice: 1000000000000000000000000000000,
                    reserveFactor: 0.15e18
                })
            })
        );
        return cTokens;
    }

    function getERC20s() public pure override returns (ERC20Args[] memory erc20s) {
        erc20s = new ERC20Args[](4);
        erc20s[0] = (
            ERC20Args({
                initialOwner: 0x0000000000000000000000000000000000000000,
                name: "Criptodolar UXD",
                symbol: "UXD",
                initialSupply: 1_000_000e18,
                decimals: 18
            })
        );

        erc20s[1] = (
            ERC20Args({
                initialOwner: 0x0000000000000000000000000000000000000000,
                name: "Wrapped Ether",
                symbol: "WETH",
                initialSupply: 1_000_000e18,
                decimals: 18
            })
        );

        erc20s[2] = (
            ERC20Args({
                initialOwner: 0x0000000000000000000000000000000000000000,
                name: "Wrapped Bitcoin",
                symbol: "WBTC",
                initialSupply: 1_000_000e8,
                decimals: 8
            })
        );

        erc20s[3] = (
            ERC20Args({
                initialOwner: 0x0000000000000000000000000000000000000000,
                name: "Mock Token",
                symbol: "MOCK",
                initialSupply: 1_000_000e18,
                decimals: 18
            })
        );

        return erc20s;
    }
}
