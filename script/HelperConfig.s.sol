// SPDX-License-Identifier: MIT

pragma solidity ^0.8.10;

import { Script } from "forge-std/Script.sol";
import { DeployCapyfiProtocol } from "./capyfi/DeployCapyfiProtocol.s.sol";
import { DeployInterestRateModels } from "./capyfi/DeployInterestRateModels.s.sol";
import { DeployMockTokens } from "./capyfi/DeployMockTokens.s.sol";
import { DeployCTokens } from "./capyfi/DeployCTokens.s.sol";
import { Config } from "./capyfi/config/Config.sol";

abstract contract CodeConstants {
    address public FOUNDRY_DEFAULT_SENDER = 0x1804c8AB1F12E6bbf3894d4083f33e07309d1f38;

    address public ANVIL_DEFAULT_SENDER = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;

    uint256 public constant LATESTNET_CHAIN_ID = 418;
    uint256 public constant LACHAIN_CHAIN_ID = 274;
    uint256 public constant LOCAL_CHAIN_ID = 31_337;
}

contract HelperConfig is CodeConstants, Script {
    /*//////////////////////////////////////////////////////////////
                                 ERRORS
    //////////////////////////////////////////////////////////////*/
    error HelperConfig__InvalidChainId();

    /*//////////////////////////////////////////////////////////////
                                 TYPES
    //////////////////////////////////////////////////////////////*/

    struct NetworkConfig {
        address unitroller; // Unitroller contract address
        address comptroller; // Comptroller contract address
        address oracle; // Oracle contract address
        Config.DeployedInterestRateModels interestRateModels;
        Config.DeployedCTokens cTokens;
        Config.DeployedUnderlyingTokens underlyingTokens;
        address account;
    }

    /*//////////////////////////////////////////////////////////////
                            STATE VARIABLES
    //////////////////////////////////////////////////////////////*/
    // Local network state variables
    NetworkConfig public localNetworkConfig;
    mapping(uint256 => NetworkConfig) public networkConfigs;

    /*//////////////////////////////////////////////////////////////
                               FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    constructor() {
        networkConfigs[LATESTNET_CHAIN_ID] = getLaTestnetConfig();
        networkConfigs[LACHAIN_CHAIN_ID] = getLaChainConfig();
        // Note: We skip doing the local config
    }

    function getConfig() public returns (NetworkConfig memory) {
        return getConfigByChainId(block.chainid);
    }

    function setConfig(uint256 chainId, NetworkConfig memory networkConfig) public {
        networkConfigs[chainId] = networkConfig;
    }

    function getConfigByChainId(uint256 chainId) public returns (NetworkConfig memory) {
        if (networkConfigs[chainId].unitroller != address(0)) {
            return networkConfigs[chainId];
        } else if (chainId == LOCAL_CHAIN_ID) {
            return getOrCreateAnvilEthConfig();
        } else {
            revert HelperConfig__InvalidChainId();
        }
    }

    function getTokenAddress(string memory tokenName) public returns (address) {
        NetworkConfig memory config = getConfigByChainId(block.chainid);

        if (keccak256(abi.encodePacked(tokenName)) == keccak256(abi.encodePacked("weth"))) {
            return config.underlyingTokens.weth;
        } else if (keccak256(abi.encodePacked(tokenName)) == keccak256(abi.encodePacked("wbtc"))) {
            return config.underlyingTokens.wbtc;
        } else if (keccak256(abi.encodePacked(tokenName)) == keccak256(abi.encodePacked("cLAC"))) {
            return 0xEeeeeEeeeEeEeeEeEeEeeEEEeeeeEeeeeeeeEEeE;
        } else if (keccak256(abi.encodePacked(tokenName)) == keccak256(abi.encodePacked("uxd"))) {
            return config.underlyingTokens.uxd;
        } else {
            revert("Token not found");
        }
    }

    function getCTokenAddress(string memory tokenName) public returns (address) {
        NetworkConfig memory config = getConfigByChainId(block.chainid);

        if (keccak256(abi.encodePacked(tokenName)) == keccak256(abi.encodePacked("cWETH"))) {
            return config.cTokens.cWETH;
        } else if (keccak256(abi.encodePacked(tokenName)) == keccak256(abi.encodePacked("cWBTC"))) {
            return config.cTokens.cWBTC;
        } else if (keccak256(abi.encodePacked(tokenName)) == keccak256(abi.encodePacked("cLAC"))) {
            return config.cTokens.cLAC;
        } else if (keccak256(abi.encodePacked(tokenName)) == keccak256(abi.encodePacked("cUXD"))) {
            return config.cTokens.cUXD;
        } else {
            revert("cToken not found");
        }
    }

    function getLaTestnetConfig() public pure returns (NetworkConfig memory latestnetConfig) {
        latestnetConfig = NetworkConfig({
            unitroller: 0x6a672B8Ab304Fd8BDEBF817a456bB67834c580B8,
            comptroller: 0x891BBb982E2B4A5768E11141a90D91022Cfab7a1,
            oracle: 0xB0aB685705d1eC031CB305946FDc775848139308,
            interestRateModels: Config.DeployedInterestRateModels({
                iRM_UXD_Updateable: 0xB07D9989dd1BF10894a5B67dF8204df9a86c0F05,
                iRM_WETH_Updateable: 0x64D1CF3CcE14Ecf64a6d5365F5301C50DAE6BE04,
                iRM_LAC_Updateable: 0x844b2d34E00631Ee3Df1AB5865F78484d06e57C3,
                iRM_WBTC_Updateable: 0x12B0e76F3D5240Bd8463b7060C7533C6Fb278Db1,
                iRM_USDT_Updateable: 0xc36e31EB3C2c61Bf9AAd43Da6233b248D775BFb6,
                iRM_USDC_Updateable: 0x0000000000000000000000000000000000000000,
                iRM_MockCToken_Updateable: 0x0000000000000000000000000000000000000000
            }),
            cTokens: Config.DeployedCTokens({
                cUXD: 0x75CEf1817587DcB40498019C65335D7d8b490985,
                cWETH: 0x4f385642b0dB52B644adF2716633309F74F3705F,
                cLAC: 0xF5B67b03C2523b2C60d1218555166E9B1B102852,
                cWBTC: 0x9BF347805a27c9fc3afE21A10A94B3bF98FF1798,
                cUSDT: 0x838D312461072A1dAc2c912449c97142b274CFAC,
                cUSDC: 0x0000000000000000000000000000000000000000,
                cMOCK: 0x0000000000000000000000000000000000000000
            }),
            underlyingTokens: Config.DeployedUnderlyingTokens({
                uxd: 0xf6Ca7FD7722b5Fa683788aE56b82df3501B54386,
                weth: 0x5bc9577E712E4AE153268feFCb1ef17e81e1D8ea,
                wbtc: 0x1CAf8ecb17fAc1693c9F0af5f9DfC7596b835954,
                usdt: 0x1CD17f8e3C4dD2e897Ee8b2660b5E9AD56387953,
                usdc: 0x0000000000000000000000000000000000000000,
                mockUnderlying: 0x0000000000000000000000000000000000000000
            }),
            account: 0x4F379424719a1feF0196F4913DccF3eB6d49AdE9
        });
    }

    function getLaChainConfig() public pure returns (NetworkConfig memory lachainConfig) {
        lachainConfig = NetworkConfig({
            unitroller: 0x123Abe3A273FDBCeC7fc0EBedc05AaeF4eE63060,
            comptroller: 0xB45435f4d5Fa43C8Fd59199beA39D5A023D0d20c,
            oracle: 0x4E07BDEec540D3a2318A91fAEe130E692506a360,
            interestRateModels: Config.DeployedInterestRateModels({
                iRM_UXD_Updateable: 0x5164Ebab89dE284b1b8f8839C6240B7f76d5B2D6,
                iRM_WETH_Updateable: 0x64bC091f97764f30c86A153254c8bfE0106a1746,
                iRM_LAC_Updateable: 0x53898cb3f79790a6F077e2D3f877011b1aeB553c,
                iRM_WBTC_Updateable: 0xb92fBb1FAa5ff3213Afb02B881eF30Ca4c2109fC,
                iRM_USDT_Updateable: 0x021097EB068De295CDB6829960bb92643FB23653,
                iRM_USDC_Updateable: 0xD6f850Cf3688f2423bd004cd06c998db2CE49423,
                iRM_MockCToken_Updateable: 0x0000000000000000000000000000000000000000
            }),
            cTokens: Config.DeployedCTokens({
                cUXD: 0x8A3e793Ea2120A615dA2119b03CA015ceE59DB5c,
                cWETH: 0xe06651160F514b8a6bA65f83f07dEca2889b3C46,
                cLAC: 0x465ebFCeB3953e2922B686F2B4006173664D16cE,
                cWBTC: 0x694C3940B4680504a82d6c30E64377B0D2e9d251,
                cUSDT: 0x87153302A2b8B2dCf29642D149F5C88C73ee4bf6,
                cUSDC: 0x08dfCC0eE2659d131bb82e4f15e15513F643063E,
                cMOCK: 0x0000000000000000000000000000000000000000
            }),
            underlyingTokens: Config.DeployedUnderlyingTokens({
                uxd: 0xDe09E74d4888Bc4e65F589e8c13Bce9F71DdF4c7,
                weth: 0x42C8C9C0f0A98720dACdaeaC0C319cb272b00d7E,
                wbtc: 0xf54B8cb8eeEe3823A55dDDF5540ceADdf9724626,
                usdt: 0x7dC8b9e3B083C26C68f0B124cA923AaEc7FBee39,
                usdc: 0x51115241c7b8361EeE88D8610f71d0A92cee5323,
                mockUnderlying: 0x0000000000000000000000000000000000000000
            }),
            account: 0x0000000000000000000000000000000000000000
        });
    }

    function getOrCreateAnvilEthConfig() public returns (NetworkConfig memory) {
        // Check to see if we set an active network config
        if (localNetworkConfig.unitroller != address(0)) {
            return localNetworkConfig;
        }

        // Deploy Capyfi Protocol
        DeployCapyfiProtocol deployCapyfiProtocol = new DeployCapyfiProtocol();
        Config.DeployedProtocolContracts memory capyfiProtocolAddresses = deployCapyfiProtocol.run(ANVIL_DEFAULT_SENDER);

        // Deploy InterestRateModels
        DeployInterestRateModels deployInterestRateModels = new DeployInterestRateModels();
        Config.DeployedInterestRateModels memory irmAddresses = deployInterestRateModels.run(ANVIL_DEFAULT_SENDER);

        // Deploy Mock ERC20s
        DeployMockTokens deployMockTokens = new DeployMockTokens();
        Config.DeployedUnderlyingTokens memory mockTokenAddresses = deployMockTokens.run(ANVIL_DEFAULT_SENDER);

        // DeployCTokens
        DeployCTokens deployCTokens = new DeployCTokens();
        Config.DeployedCTokens memory cTokenAddresses = deployCTokens.run(
            ANVIL_DEFAULT_SENDER,
            capyfiProtocolAddresses,
            irmAddresses,
            mockTokenAddresses
        );

        localNetworkConfig = NetworkConfig({
            unitroller: capyfiProtocolAddresses.unitroller,
            comptroller: capyfiProtocolAddresses.comptroller,
            oracle: capyfiProtocolAddresses.priceOracle,
            interestRateModels: Config.DeployedInterestRateModels({
                iRM_UXD_Updateable: irmAddresses.iRM_UXD_Updateable,
                iRM_WETH_Updateable: irmAddresses.iRM_WETH_Updateable,
                iRM_LAC_Updateable: irmAddresses.iRM_LAC_Updateable,
                iRM_WBTC_Updateable: irmAddresses.iRM_WBTC_Updateable,
                iRM_USDT_Updateable: irmAddresses.iRM_USDT_Updateable,
                iRM_USDC_Updateable: irmAddresses.iRM_USDC_Updateable,
                iRM_MockCToken_Updateable: irmAddresses.iRM_MockCToken_Updateable
            }),
            cTokens: Config.DeployedCTokens({
                cUXD: cTokenAddresses.cUXD,
                cWETH: cTokenAddresses.cWETH,
                cLAC: cTokenAddresses.cLAC,
                cWBTC: cTokenAddresses.cWBTC,
                cUSDT: cTokenAddresses.cUSDT,
                cUSDC: cTokenAddresses.cUSDC,
                cMOCK: cTokenAddresses.cMOCK
            }),
            underlyingTokens: Config.DeployedUnderlyingTokens({
                uxd: mockTokenAddresses.uxd,
                weth: mockTokenAddresses.weth,
                wbtc: mockTokenAddresses.wbtc,
                usdt: mockTokenAddresses.usdt,
                usdc: mockTokenAddresses.usdc,
                mockUnderlying: mockTokenAddresses.mockUnderlying
            }),
            account: ANVIL_DEFAULT_SENDER
        });

        return localNetworkConfig;
    }
}
