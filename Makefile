-include .env

.PHONY: all test deploy

install :
		forge install foundry-rs/forge-std && forge install Cyfrin/foundry-devops && forge install smartcontractkit/chainlink-brownie-contracts && forge install transmissions11/solmate

test-local : 
		forge test -vvvv

test-sepolia : 
		forge test --fork-url $(SEPOLIA_RPC_URL) -vvvv

# Make sure anvil is running before execute deploy
deploy-local : 
		forge script script/DeployRaffle.s.sol:DeployRaffle --rpc-url $(LOC_RPC_URL) --private-key $(LOC_PRIVATE_KEY) --broadcast -vvvv

interact-local-enter-raffle :
		forge script script/Interactions.s.sol:PlayerEnterRaffle --rpc-url $(LOC_RPC_URL) --private-key $(LOC_PRIVATE_KEY) --broadcast -vvvv


# In order to import a wallet with Private Key -> cast wallet import my-sepolia-account --interactive
# --delay 60 -> gives enough time for contract verification
deploy-sepolia :
		@forge script script/DeployRaffle.s.sol:DeployRaffle --rpc-url $(SEPOLIA_RPC_URL) --account my-sepolia-account --broadcast --verify --etherscan-api-key $(ETHERSCAN_API_KEY) --delay 60 -vvvv

interact-sepolia-enter-raffle :
		@forge script script/Interactions.s.sol:PlayerEnterRaffle --rpc-url $(SEPOLIA_RPC_URL) --account my-sepolia-account --broadcast -vvvv