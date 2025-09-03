/* Learning notes */
// Order of Layout of Solidity Files:
//  Pragma statements
//  Imports
//  Interfaces
//  Libraries
//  Contracts
// Inside each contract, library, interface:
//  Error Codes
//  Type declarations
//  State variables
//  Events
//  Modifiers
//  Functions
// Layout of Functions:
//  constructor
//  receive function (if exists)
//  fallback function (if exists)
//  external
//  public
//  internal
//  private
//  view & pure functions

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/* Imports */
import {VRFConsumerBaseV2Plus} from "@chainlink/contracts/src/v0.8/vrf/dev/VRFConsumerBaseV2Plus.sol";
import {VRFV2PlusClient} from "@chainlink/contracts/src/v0.8/vrf/dev/libraries/VRFV2PlusClient.sol";

/**
 * @title Raffle Contract
 * @author Metodiy Kozhuharov, powered by Patrick Collins
 * @notice This contract is for creating a sample raffle
 * @dev Implements the Chainlink VRFv2.5
 */
contract Raffle is VRFConsumerBaseV2Plus {
    /* Errors */
    error Raffle__SendMoreETHToEnterRaffle();
    error Raffle__TransferFailed();
    error Raffle__RaffleNotOpen();
    error Raffle__UpkeepNotNeeded(
        uint256 currentBalance,
        uint256 numPlayers,
        uint256 raffleState
    );

    /* Type Declarations */
    enum RaffleState {
        OPEN, // 0
        CALCULATING // 1
    }

    /* State Variables */
    uint16 private constant REQUEST_CONFIRMATIONS = 3;
    uint32 private constant NUM_WORDS = 1;
    // @dev Time interval in seconds
    uint256 private immutable i_interval;
    uint256 private immutable i_entranceFee;
    bytes32 private immutable i_keyHash;
    uint256 private immutable i_subscriptionId;
    uint32 private immutable i_callbackGasLimit;
    address payable[] private s_players;
    address payable private s_recentWinner;
    uint256 private s_lastTimeStamp;
    RaffleState private s_raffleState; // Starts with 0 = OPEN

    /* Events */
    event RaffleEntered(address indexed player);
    event WinnerPicked(address indexed winner);
    event RequestedRaffleWinner(uint256 indexed requestId);

    /* Functions */
    // CEI - Checks, Effects, Interactions
    // 1. Checks - require, revert, if statements. More gas efficient
    // 2. Effects - update state variables
    // 3. Interactions - transfer, call, send

    // We send vrfCoordinator to the VRFConsumerBaseV2Plus as well since our Raffle contract inherits VRFConsumerBaseV2Plus.
    constructor(
        uint256 subscriptionId,
        bytes32 keyHash, // gas lane
        uint256 interval,
        uint256 entranceFee,
        uint32 callbackGasLimit,
        address vrfCoordinator
    ) VRFConsumerBaseV2Plus(vrfCoordinator) {
        i_interval = interval;
        i_entranceFee = entranceFee;
        i_keyHash = keyHash;
        i_subscriptionId = subscriptionId;
        i_callbackGasLimit = callbackGasLimit;

        s_lastTimeStamp = block.timestamp;
        s_raffleState = RaffleState.OPEN;
    }

    // The receive function
    function enterRaffle() external payable {
        // Checks
        if (msg.value < i_entranceFee) {
            revert Raffle__SendMoreETHToEnterRaffle();
        }
        if (s_raffleState != RaffleState.OPEN) {
            revert Raffle__RaffleNotOpen();
        }

        // Effects
        s_players.push(payable(msg.sender));
        // Rule of thumb - whenever you update a state variable, you should emit an event
        // 1. Makes migration easier
        // 2. Makes frontend event indexing easier
        // 3. Makes event listening easier
        emit RaffleEntered(msg.sender);
    }

    /**
     * @dev This is the function that the Chainlink Keeper nodes call to see if
     * the lottery is ready for a winner to be picked.
     * The followoing should be true in order for upkeepNeeded to return true:
     * 1. The time interval should have passed between raffle runs.
     * 2. The lottery should be in an "open" state.
     * 3. The lottery should have at least 1 player, and have some ETH.
     * 4. Implicitly, your subscription must be funded with LINK.
     * @param - ignored
     * @return upkeepNeeded - true if the lottery should pick a winner, false otherwise.
     * @return - performData - ignored
     */
    function checkUpkeep(
        bytes memory /* checkData */
    ) public view returns (bool upkeepNeeded, bytes memory /* performData */) {
        bool timeHasPassed = (block.timestamp - s_lastTimeStamp) >= i_interval;
        bool isOpen = s_raffleState == RaffleState.OPEN;
        bool hasBalance = address(this).balance > 0;
        bool hasPlayers = s_players.length > 0;

        upkeepNeeded = timeHasPassed && isOpen && hasPlayers && hasBalance;
        return (upkeepNeeded, "0x0");
    }

    /**
     * @dev Once checkUpkeep returns true, this function is called and it
     * kicks off a Chainlink VRF call to get a random winner.
     * It will be called by the Chainlink Keeper network.
     * @param - ignored
     */
    function performUpkeep(bytes calldata /* checkData */) external {
        // Checks - Check if it is time to pick a winner
        (bool upkeepNeeded, ) = checkUpkeep("");
        if (!upkeepNeeded) {
            revert Raffle__UpkeepNotNeeded(
                address(this).balance,
                s_players.length,
                uint256(s_raffleState)
            );
        }

        // Effects
        // Prevent entering the Raffle
        s_raffleState = RaffleState.CALCULATING;

        // By calling this contrtact, we can use this struct to pass in all the parameters
        VRFV2PlusClient.RandomWordsRequest memory request = VRFV2PlusClient
            .RandomWordsRequest({
                keyHash: i_keyHash,
                subId: i_subscriptionId,
                requestConfirmations: REQUEST_CONFIRMATIONS,
                callbackGasLimit: i_callbackGasLimit,
                numWords: NUM_WORDS,
                extraArgs: VRFV2PlusClient._argsToBytes(
                    // Set native payment to true to pay for VRF requests with Sepolana ETH instead of LINK
                    VRFV2PlusClient.ExtraArgsV1({nativePayment: false})
                )
            });

        // Interactions
        // s_vrfCoordinator comes from contract VRFConsumerBaseV2Plus
        uint256 requestId = s_vrfCoordinator.requestRandomWords(request);

        // Redundant as an event will be emitted from VRFCoordinatorV2 -> requestRandomWords func, but we keep it for testing and learning.
        emit RequestedRaffleWinner(requestId);
    }

    /**
     * @dev This is the function that the Chainlink VRF node will call to send the money to the rondom winner.
     * @notice An external function within the VRFConsumerBaseV2Plus contract will call this function so that upfront validations are performed.
     */
    function fulfillRandomWords(
        uint256 /* requestId */,
        uint256[] calldata randomWords
    ) internal override {
        // Checks - none

        // Effects
        // Pick a winner
        uint256 indexOfWinner = randomWords[0] % s_players.length;
        address payable recentWinner = s_players[indexOfWinner];
        s_recentWinner = recentWinner;

        // Reset the lottery for the next round
        s_players = new address payable[](0);
        s_lastTimeStamp = block.timestamp;
        s_raffleState = RaffleState.OPEN;

        emit WinnerPicked(recentWinner);

        // Interactions - Pay the winner
        (bool success, ) = recentWinner.call{value: address(this).balance}("");
        if (!success) {
            revert Raffle__TransferFailed();
        }
    }

    /* Getter Functions */
    function getEntranceFee() external view returns (uint256) {
        return i_entranceFee;
    }

    function getRaffleState() external view returns (RaffleState) {
        return s_raffleState;
    }

    function getPlayer(uint256 indexOfPlayer) external view returns (address) {
        return s_players[indexOfPlayer];
    }

    function getLastTimeStamp() external view returns (uint256) {
        return s_lastTimeStamp;
    }

    function getRecentWinner() external view returns (address) {
        return s_recentWinner;
    }
}
