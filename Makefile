
-include .env

.PHONY: all test clean deploy fund help install snapshot format anvil submodules remove update build

DEFAULT_ANVIL_KEY := 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

help:
	@echo "Usage:"
	@echo "  make deploy [ARGS=...]"
	@echo "  example: make deploy ARGS=\"--network latestnet\""

# remove everything, re-install, update, build
all: clean remove install build

# Clean Foundry Artifacts
clean:
	forge clean

# Remove modules
remove :; rm -rf .gitmodules && rm -rf .git/modules/* && rm -rf lib && touch .gitmodules && git add . && git commit -m "modules"

# Install Dependencies
install :; forge install OpenZeppelin/openzeppelin-contracts@v4.7.3 --no-commit && forge install foundry-rs/forge-std@v1.8.2 --no-commit 

# Update Dependencies If Needed
update:
	forge update

# Build Project
build:
	forge build

# Test Project
test:
	forge test

# Snapshot (for differential testing)
snapshot:
	forge snapshot

# Coverage
coverage:
	forge coverage --no-match-coverage ".*mocks.*"

# Format Solidity Code
format:
	forge fmt

# Start Local Anvil Chain with a Deterministic Mnemonic
anvil:
	anvil -m "test test test test test test test test test test test junk" --steps-tracing

NETWORK_ARGS := --rpc-url http://localhost:8545 --private-key $(DEFAULT_ANVIL_KEY) --broadcast

ifeq ($(findstring --network latestnet,$(ARGS)),--network latestnet)
	NETWORK_ARGS := --rpc-url $(LATESTNET_RPC_URL) --keystore $(KEYSTORE_PATH) --password $(KEYSTORE_PASSWORD) --broadcast --with-gas-price 1000000007 --priority-gas-price 1000000000
	VERIFY_ARGS := --verify --chain-id 418 --verifier blockscout --verifier-url $(LATESTNET_VERIFIER_URL) 

else ifeq ($(findstring --network lachain,$(ARGS)),--network lachain)
	NETWORK_ARGS := --rpc-url $(LACHAIN_RPC_URL) --keystore $(KEYSTORE_PATH) --password $(KEYSTORE_PASSWORD) --broadcast --with-gas-price 1000000007 --priority-gas-price 1000000000
	VERIFY_ARGS := --verify --chain-id 274 --verifier blockscout --verifier-url $(LACHAIN_VERIFIER_URL) 

else
	VERIFY_ARGS :=
endif

# Extract wallet address from private key
ifneq ($(KEYSTORE_PATH),)
WALLET_ADDRESS := $(shell cast wallet address \
  --keystore $(KEYSTORE_PATH) \
  --password $(KEYSTORE_PASSWORD))
endif

deploy-capyfi-protocol:
	@forge script script/DeployCapyfiProtocolAll.s.sol:DeployCapyfiProtocolAll $(NETWORK_ARGS)

deploy-irm:
	@forge script script/capyfi/DeployInterestRateModels.s.sol:DeployInterestRateModels $(NETWORK_ARGS) $(VERIFY_ARGS) --sig "run(address)" $(WALLET_ADDRESS)

deploy-cLac:
	@forge script script/capyfi/DeployCLac.s.sol:DeployCLac $(NETWORK_ARGS) $(VERIFY_ARGS) --sig "run(address)" $(WALLET_ADDRESS)


# cast wallet import --interactive key.json --keystore-dir keys