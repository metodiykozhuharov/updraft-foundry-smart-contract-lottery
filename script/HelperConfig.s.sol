// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/* Imports */
import {Script} from "forge-std/Script.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {LinkToken} from "test/mocks/LinkToken.sol";

abstract contract CodeConstants {
    /* State variables */
    uint256 public constant SEPOLIA_CHAINID = 11155111;
    uint256 public constant LOCAL_ANVIL_CHAINID = 31337;
    address public constant FOUNDRY_DEFAULT_SENDER =
        // 0x1804c8AB1F12E6bbf3894d4083f33e07309d1f38; -> FOUNDRY DEFAULT
        0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266; // ANVIL public key associated with the private key used to deploy
    // VRF Constants
    uint96 public constant MOCK_BASE_FEE = 0.25 ether;
    uint96 public constant MOCK_GAS_PRICE_LINK = 1e9;
    int256 public constant MOCK_WEI_PER_UNIT_LINK = 4e15; // LINK / ETH price
}

contract HelperConfig is CodeConstants, Script {
    /* Errors*/
    error HelperConfig__InvalidChainId();

    /* Type Declarations */
    struct NetworkConfig {
        address vrfCoordinator;
        bytes32 keyHash;
        uint256 subscriptionId;
        uint32 callbackGasLimit;
        uint256 interval;
        uint256 entranceFee;
        address link;
        address account;
    }

    /* State Variables */
    NetworkConfig public localNetworkConfig;
    mapping(uint256 chainId => NetworkConfig) public networkConfigs;

    /* Functions */
    constructor() {
        networkConfigs[SEPOLIA_CHAINID] = getSepoliaEthConfig();
    }

    function getConfig() public returns (NetworkConfig memory) {
        return getConfigByChainId(block.chainid);
    }

    function getConfigByChainId(
        uint256 chainId
    ) public returns (NetworkConfig memory) {
        if (networkConfigs[chainId].vrfCoordinator != address(0)) {
            return networkConfigs[chainId];
        } else if (chainId == LOCAL_ANVIL_CHAINID) {
            return getOrCreateAnvilEthConfig();
        } else {
            revert HelperConfig__InvalidChainId();
        }
    }

    // Data from https://docs.chain.link/vrf/v2-5/supported-networks#ethereum-sepolia-testnet
    function getSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        return
            NetworkConfig({
                vrfCoordinator: 0x9DdfaCa8183c41ad55329BdeeD9F6A8d53168B1B,
                keyHash: 0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae,
                subscriptionId: 81237081671281558491947617415297650646508011748514592682262032484668430927536,
                callbackGasLimit: 500000,
                interval: 30, // 30 seconds
                entranceFee: 0.001 ether,
                link: 0x779877A7B0D9E8603169DdbD7836e478b4624789,
                account: 0x82e6dbf306F399Cc89eC33C52EeBBB80F842472F
            });
    }

    // not pure because we might have to deploy a mock
    function getOrCreateAnvilEthConfig() public returns (NetworkConfig memory) {
        // Check to see if we set an active network config
        if (localNetworkConfig.vrfCoordinator != address(0)) {
            return localNetworkConfig;
        }

        // If not, we deploy the mock and return that config

        // We do not execute the Broadcast with account as param here, as we populate it a litle bit later in localNetworkConfig.
        vm.startBroadcast();
        VRFCoordinatorV2_5Mock vrfCoordinatorMock = new VRFCoordinatorV2_5Mock(
            MOCK_BASE_FEE,
            MOCK_GAS_PRICE_LINK,
            MOCK_WEI_PER_UNIT_LINK
        );
        LinkToken linkToken = new LinkToken();
        vm.stopBroadcast();

        localNetworkConfig = NetworkConfig({
            vrfCoordinator: address(vrfCoordinatorMock),
            // Doesn't matter what we put here, but it cannot be zero
            keyHash: 0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae,
            subscriptionId: 0,
            callbackGasLimit: 500000,
            interval: 30, // 30 seconds
            entranceFee: 0.001 ether,
            link: address(linkToken),
            account: FOUNDRY_DEFAULT_SENDER
        });

        return localNetworkConfig;
    }
}
