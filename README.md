​
# 🎲  Foundry Smart Contract Lottery

*[⭐️ Updraft | Foundry Smart Contract Lottery](https://updraft.cyfrin.io/courses/foundry/smart-contract-lottery/introduction)*

## About

This project implements a decentralized lottery (raffle) smart contract. Users can enter the lottery by paying a fixed entrance fee in ETH. The lottery runs in recurring rounds, and at the end of each round, a random winner is selected automatically using Chainlink VRF (Verifiable Random Function) for provable randomness. The contract also uses Chainlink Automation to trigger the pick winner process without manual intervention. The winner receives the full balance of the lottery contract, ensuring transparency and fairness.

⚠️ This is an educational project, and the code is adapted from course materials for learning purposes.

## 🔍 Proof of Execution (Sepolia Testnet)

Below are key steps proving the successful deployment and execution of the Lottery contract on Sepolia:

- 📜 **Contract Deployment & Verification**  
  [0x98d8958d559670f426a768b6f4a3be4401bf93c6](https://sepolia.etherscan.io/address/0x98d8958d559670f426a768b6f4a3be4401bf93c6)

- 🔗 **Consumer Added to Chainlink VRF Subscription**  
  [Transaction](https://sepolia.etherscan.io/tx/0xe8572e1c73cbb4dd55afd067eb62444363cfba1c181e8b0b69959110e42fe8be)

- 🎟️ **Lottery Entries**  
  1. [Entered via script](https://sepolia.etherscan.io/tx/0x93b0a825336a48c5aae21f0b327489cf6eafec0b432927046821a79e0119572f) (`make interact-sepolia-enter-raffle`)  
  2. [Entered manually](https://sepolia.etherscan.io/tx/0xcc54d4db1bce42d9e0fae84563109d4a3bea24092a09d4c734682f5ee646e5a0)

- 🏆 **Winner Picked & Prize Sent**  
  [Transaction with internal transfer](https://sepolia.etherscan.io/tx/0xb0523eb432328df2a7c9add35dad13a4268da72085ab3a42c70df4e43fd0abed)

## ⚙️ Setup

Clone the repository and install dependencies:
```bash
git clone https://github.com/metodiykozhuharov/updraft-foundry-smart-contract-lottery.git
cd updraft-foundry-smart-contract-lottery
make install
```

## 🔑 Environment Variables
Create a .env file in the project root with the following content:

```ini
# Local network (Anvil)
LOC_PRIVATE_KEY=<one of Anvil keys>
LOC_RPC_URL=http://127.0.0.1:8545

# Sepolia test network
SEPOLIA_RPC_URL=<RPC URL of the Sepolia node your are working with, e.g., from Alchemy>
ETHERSCAN_API_KEY=<your Etherscan API key>
```
**⚠️ Important: do not commit .env to git. Always use test accounts / fake ETH for local and Sepolia testing.**


## ⛓️ Chainlink Setup

This project uses Chainlink VRF v2.5 and Chainlink Automation.

1. Create a subscription on Chainlink VRF dashboard
2. Fund the subscription with LINK
3. Add your deployed Lottery contract as a consumer. NB! This step would be automatically performed during deployment.
4. Register new Upkeep.
   
📚 Refer to the course materials for detailed steps.

## 🛠️ HelperConfig.s.sol

Network-specific addresses and parameters are managed in HelperConfig.s.sol.
For Sepolia, the configuration includes:
- **vrfCoordinator**: 0x9DdfaCa8183c41ad55329BdeeD9F6A8d53168B1B
- **keyHash**: 0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae
- **subscriptionId**: your Chainlink subscription ID
- **entranceFee**: 0.001 ether
- **interval**: 30 seconds
- l**ink token**: 0x779877A7B0D9E8603169DdbD7836e478b4624789

## 🔨 Build
Compile the contracts:

```bash
forge build
```

## 🧪 Test
Run tests locally:
```bash
make test-local
```

Run tests against Sepolia fork:
```bash
make test-sepolia
```

## 🚀 Deploy
Local (Anvil must be running)
```bash
make deploy-local
```

Sepolia Testnet
Import your wallet:
```bash
cast wallet import my-sepolia-account --interactive
```
Deploy:
```bash
make deploy-sepolia
```
**⚠️ Warning: Ensure your Sepolia wallet has enough ETH and LINK before deploying.**

## 🎮 Interact
Local
Enter the lottery:
```bash
make interact-local-enter-raffle
```
Sepolia
Enter the lottery:
```bash
make interact-sepolia-enter-raffle
```

✅ With this setup, you can build, test, deploy, and interact with the Lottery smart contract on both local and Sepolia networks.