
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