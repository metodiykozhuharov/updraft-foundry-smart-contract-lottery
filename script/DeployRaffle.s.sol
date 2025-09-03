// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/* Imports */
import {Script} from "forge-std/Script.sol";
import {HelperConfig} from "./HelperConfig.s.sol";
import {Raffle} from "../src/Raffle.sol";
import {CreateSubscription, FundSubscription, AddConsumer} from "./Interactions.s.sol";

contract DeployRaffle is Script {
    /* Functions */
    function run() public {
        deployRaffle();
    }

    // Keep a separate function so that it can be called from tests and interactions script.
    function deployRaffle() public returns (Raffle, HelperConfig) {
        HelperConfig helperConfig = new HelperConfig();
        // local - deploy mock
        // sepolia - get sepolia config
        HelperConfig.NetworkConfig memory networkConfig = helperConfig
            .getConfig();

        // Check if we are not deploying on local network but on Sepolia for example.
        // Steps should be:
        // 1. Create Subscription
        // 2. Fund Subscription
        // 3. Add Consumer
        if (networkConfig.subscriptionId == 0) {
            CreateSubscription createSubscription = new CreateSubscription();
            (
                networkConfig.subscriptionId,
                networkConfig.vrfCoordinator
            ) = createSubscription.createSubscription(
                networkConfig.vrfCoordinator,
                networkConfig.account
            );

            FundSubscription fundSubscription = new FundSubscription();
            fundSubscription.fundSubscription(
                networkConfig.vrfCoordinator,
                networkConfig.subscriptionId,
                networkConfig.link,
                networkConfig.account
            );
        }

        vm.startBroadcast(networkConfig.account);
        Raffle raffle = new Raffle(
            networkConfig.subscriptionId,
            networkConfig.keyHash,
            networkConfig.interval,
            networkConfig.entranceFee,
            networkConfig.callbackGasLimit,
            networkConfig.vrfCoordinator
        );
        vm.stopBroadcast();

        AddConsumer addConsumer = new AddConsumer();
        // No need to broadcas as we broadcast within AddConsumer
        addConsumer.addConsumer(
            address(raffle),
            networkConfig.vrfCoordinator,
            networkConfig.subscriptionId,
            networkConfig.account
        );
        return (raffle, helperConfig);
    }
}
