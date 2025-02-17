# Capyfi - Audit Documentation

## 1. Overview

This repository is a fork of the **Compound V2 Protocol**. Our goal is to minimize changes to the original code while adding specific features for our deployment. This document provides:

1. A description of the **base version** (the Compound V2 commit we forked).  
2. An overview of **new features**, organized via Git tags.  
3. Guidance on **how to review** only our modifications (via Git diffs between tags).  
4. Instructions on **testing** and **deployment** scripts.  

Where possible, we have left original code and warnings intact to reduce diff size and make it clear exactly what changed.

---

## 2. Repository & Tag Structure

We forked Compound V2 from the official Compound Finance repository (https://github.com/compound-finance/compound-protocol) at branch `master`, commit `a3214f67b73310d547e00fc578e8355911c9d376`.

We use **tags** to differentiate between the original code and our modifications:

1. **`v1.0`**  
   - Contains the unmodified Compound V2 code up to the **last commit** we forked from the official repository.  
   - This state is tagged so we can reference the exact upstream version.

2. **`v-current-deployment`**  
   - Based on `v1.0`, it includes the changes currently deployed in our environment.  
   - Main changes include:  
     - Custom `SimplePriceOracle` (with Ownable functionality).  
     - `CLac` native token contract.  
     - Setting `compAddress` to `address(0)` (unused).  
     - Adjusting `blocksPerYear` for 5-second block times.  
     - Removing unused `GovernorBravoDelegateG2.sol`.  
     - New tests, deployment scripts, and configuration for these modifications.

3. **`v-whitelist`**  
   - Contains additional changes related to **whitelisting** for restricted minting of `CLac` (and possibly other tokens).  
   - Includes new tests, a deploy script for whitelist functionality, and necessary contract modifications.

Additionally, the **`main` branch** now contains the latest version with all changes integrated.

---

## 3. Changes Summary

Below is a high-level summary of the modifications from the original Compound code (`v1.0`) to our deployment (`v-current-deployment`) and whitelist feature (`v-whitelist`):

1. **Custom `SimplePriceOracle`**  
   - Extended the original `SimplePriceOracle` with ownable functionality to control who can set prices.  
   - Relevant commit: `4c4d05bf` (custom ownable `SimplePriceOracle`).

2. **`CLac` Native Token**  
   - A new CToken wrapper for a native token (`LAC`), similar in structure to `CEther` and other cTokens, but adapted for our needs.  
   - Relevant commit: `5f00af37` (add `CLac` native token).

3. **Interest Rate Models**  
   - Adjusted `blocksPerYear` to `6,307,200` for an approximate 5-second block time (vs. the original 2-second assumption).  
   - Relevant commit: `e6946c05` (adjust IR model).

4. **Unused `compAddress`**  
   - Set `compAddress` to `address(0)` since COMP distribution is not used in our deployment.  
   - Relevant commit: `f8af1648`.

### Whitelist Feature (in `v-whitelist` Tag)

The **`v-whitelist`** tag introduces changes for enabling whitelist-based minting of `CLac` (and possibly other cTokens). Changes include:

- New contract logic that checks a whitelist before allowing minting.
- Added scripts and tests for whitelist functionality.

Relevant commit: `d65930ef` (whitelist smart contract changes).

---

## 4. How to Review the Changes

To focus only on modifications within the `src/contracts` directory, we recommend comparing the following tags:

### Using GitHub Compare View

1. Navigate to your repository.
2. Use the “Compare” feature to view differences in the `src/contracts` directory between:
   - **`v1.0`** and **`v-current-deployment`** for core deployment modifications.
   - **`v-current-deployment`** and **`v-whitelist`** for whitelist-specific changes.

### Using Local Git Diff

Run the following commands to limit the diff to the `src/contracts` directory:

```bash
# For core deployment modifications
git diff v1.0 v-current-deployment -- src/contracts

# For whitelist modifications
git diff v-current-deployment v-whitelist -- src/contracts
```

These diffs highlight only the changed or added lines. Using `--word-diff` or other diff tools can provide additional clarity.

---

## 5. Warnings and Formatting

We intentionally **left most original warnings intact** to preserve upstream context and keep diffs minimal. Likewise, **the code is not auto-formatted** to match Compound’s original style, helping to distinguish changes from stylistic modifications.

- **Why?** This approach makes it easier to identify intentional changes versus reformatting or linting differences.
- **Result:** You might see compiler warnings (e.g., about unused variables) that existed in the original code.

---

## 6. Testing & Validation

We use **Foundry** (Forge, Anvil, etc.) to compile and test the project. The main tasks are:

1. **Install Dependencies**  
   ```bash
   make install
   # or manually: forge install
   ```

2. **Build**  
   ```bash
   make build
   # or manually: forge build
   ```

3. **Test**  
   ```bash
   make test
   # or manually: forge test
   ```

New tests have been added for the custom `SimplePriceOracle`, `CLac`, and the whitelist logic (in the `v-whitelist` tag).

---

## 7. Deployment scritps

Foundry scripts in the `script/` directory handle contract deployment:

- **`DeployCapyfiProtocolAll.s.sol`**  
  Deploys or configures all core protocol contracts.

- **`DeployInterestRateModels.s.sol`**  
  Deploys interest rate models with the updated `blocksPerYear` parameter.

- **`DeployCLac.s.sol`**  
  Deploys the `CLac` contract.

- **`_setWhitelist(address)`** scripts (included in the `v-whitelist` tag).

You can check the `Makefile` for tasks like `make deploy-capyfi-protocol` or run scripts via Forge:

```bash
forge script script/DeployCapyfiProtocolAll.s.sol:DeployCapyfiProtocolAll 
```

Environment-specific data (e.g., RPC URLs, private keys) is stored in a `.env` file. Adjust these settings for test, staging, or production networks as needed.

---

Below is an example of how you might format the LAchain production deployment addresses in markdown using tables:

---
### 8. LAchain Production Deployment Addresses

#### Core 

| Component    | Address                                         |
|--------------|-------------------------------------------------|
| **Unitroller**   | `0x123Abe3A273FDBCeC7fc0EBedc05AaeF4eE63060`   |
| **Comptroller**  | `0xB45435f4d5Fa43C8Fd59199beA39D5A023D0d20c`   |
| **Oracle**       | `0x4E07BDEec540D3a2318A91fAEe130E692506a360`   |
| **Multisig**      | `0x8D3bdc2E35097B46Cd5Cc13808e47d79AF5FbB3C`   |

#### Interest Rate Models

| Model                       | Address                                         |
|-----------------------------|-------------------------------------------------|
| **iRM_UXD_Updateable**        | `0x5164Ebab89dE284b1b8f8839C6240B7f76d5B2D6`   |
| **iRM_WETH_Updateable**       | `0x64bC091f97764f30c86A153254c8bfE0106a1746`   |
| **iRM_LAC_Updateable**        | `0x53898cb3f79790a6F077e2D3f877011b1aeB553c`   |
| **iRM_WBTC_Updateable**       | `0xb92fBb1FAa5ff3213Afb02B881eF30Ca4c2109fC`   |
| **iRM_USDT_Updateable**       | `0x021097EB068De295CDB6829960bb92643FB23653`   |
| **iRM_USDC_Updateable**       | `0xD6f850Cf3688f2423bd004cd06c998db2CE49423`   |

#### cTokens

| cToken  | Address                                         |
|---------|-------------------------------------------------|
| **cUXD**    | `0x8A3e793Ea2120A615dA2119b03CA015ceE59DB5c`   |
| **cWETH**   | `0xe06651160F514b8a6bA65f83f07dEca2889b3C46`   |
| **cLAC**    | `0x465ebFCeB3953e2922B686F2B4006173664D16cE`   |
| **cWBTC**   | `0x694C3940B4680504a82d6c30E64377B0D2e9d251`   |
| **cUSDT**   | `0x87153302A2b8B2dCf29642D149F5C88C73ee4bf6`   |
| **cUSDC**   | `0x08dfCC0eE2659d131bb82e4f15e15513F643063E`   |

#### Underlying Tokens

| Token          | Address                                         |
|----------------|-------------------------------------------------|
| **uxd**            | `0xDe09E74d4888Bc4e65F589e8c13Bce9F71DdF4c7`   |
| **weth**           | `0x42C8C9C0f0A98720dACdaeaC0C319cb272b00d7E`   |
| **wbtc**           | `0xf54B8cb8eeEe3823A55dDDF5540ceADdf9724626`   |
| **usdt**           | `0x7dC8b9e3B083C26C68f0B124cA923AaEc7FBee39`   |
| **usdc**           | `0x51115241c7b8361EeE88D8610f71d0A92cee5323`   |

#### Other 

| Contract          | Address                                         |
|----------------|-------------------------------------------------|
| **CompoundLens**    | `0xCec7aa3C3f724f03E42AE095C5A294c7194c23e2`   |
| **Maximillion**     | `0x548a18e267E9e74Eb5F95b86a950484D3DA8febb`   |

---

## 9. Conclusion

**Key Points**:

1. We forked the final commit of **Compound V2** into **`v1.0`**.  
2. **`v-current-deployment`** adds critical changes for our environment.  
3. **`v-whitelist`** introduces whitelist-specific modifications.  
4. All changes can be audited by simply diffing these tags.  
5. The **`main` branch** now contains the latest version with all modifications integrated.

```