# AgeingPopulation Smart Contract

A synthetic assets smart contract providing exposure to the senior care and elderly services industry on the Stacks blockchain.

## Description

AgeingPopulation is a Clarity smart contract that enables users to mint and trade synthetic tokens backed by STX collateral. These tokens provide exposure to elderly care sector metrics without directly holding underlying assets. The contract implements a collateralized debt position (CDP) system with oracle-based pricing and robust risk management features.

## Features

- **Synthetic Token Minting**: Create synthetic assets backed by STX collateral with a minimum 150% collateralization ratio
- **Burning and Redemption**: Burn synthetic tokens to withdraw collateral
- **Oracle Price Integration**: Real-time price updates from authorized oracles
- **Fee Management**: Built-in fee collection system (0.1% base fee)
- **Access Control**: Owner-controlled authorization for oracles and administrative functions
- **Risk Management**: Collateral ratio monitoring and position health checks
- **Emergency Controls**: Contract pause functionality for security

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Token Standard**: SIP-010 Fungible Token
- **Minimum Collateral Ratio**: 150%
- **Base Fee**: 0.1% (10 basis points)
- **Price Precision**: Micro-units (1.0000 = 10000)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks development tool
- [Node.js](https://nodejs.org/) (v16 or higher)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AgeingPopulation
```

2. Install dependencies:
```bash
cd AgeingPopulation_contract
npm install
```

3. Initialize Clarinet project:
```bash
clarinet integrate
```

## Usage Examples

### Deploying the Contract

```bash
clarinet deploy --devnet
```

### Initializing the Contract

```clarity
(contract-call? .AgeingPopulation initialize)
```

### Minting Synthetic Tokens

```clarity
;; Mint 1000 tokens with 150,000 STX collateral (150% ratio at price 1.0)
(contract-call? .AgeingPopulation mint-tokens u150000000000 u1000000000)
```

### Burning Tokens

```clarity
;; Burn 500 tokens to retrieve collateral
(contract-call? .AgeingPopulation burn-tokens u500000000)
```

### Checking Position Health

```clarity
;; Check if a user's position meets minimum collateral requirements
(contract-call? .AgeingPopulation is-position-healthy 'SP1ABC...)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

- **`initialize()`**: Initialize contract (owner only, called once)
- **`add-oracle(oracle)`**: Add authorized oracle (owner only)
- **`remove-oracle(oracle)`**: Remove oracle authorization (owner only)
- **`set-paused(paused)`**: Pause/unpause contract (owner only)
- **`set-fee-collector(new-collector)`**: Update fee collector address (owner only)

#### Core Functions

- **`mint-tokens(collateral-amount, tokens-to-mint)`**: Mint synthetic tokens with STX collateral
  - Parameters: `collateral-amount` (uint), `tokens-to-mint` (uint)
  - Returns: Number of tokens minted
  - Requires: Sufficient collateral (≥150% ratio)

- **`burn-tokens(tokens-to-burn)`**: Burn tokens to withdraw collateral
  - Parameters: `tokens-to-burn` (uint)
  - Returns: Amount of collateral returned
  - Requires: Sufficient token balance and debt

- **`update-price(new-price)`**: Update oracle price (authorized oracles only)
  - Parameters: `new-price` (uint)
  - Returns: Success confirmation

### Read-Only Functions

#### User Information
- **`get-user-collateral(user)`**: Get user's collateral balance
- **`get-user-debt(user)`**: Get user's debt balance
- **`get-balance(user)`**: Get user's token balance
- **`get-collateral-ratio(user)`**: Calculate user's collateral ratio
- **`is-position-healthy(user)`**: Check if position meets minimum requirements

#### Contract State
- **`get-price()`**: Get current oracle price
- **`get-total-supply()`**: Get total token supply
- **`get-contract-info()`**: Get comprehensive contract status
- **`is-oracle-authorized(oracle)`**: Check oracle authorization status

## Deployment Guide

### Development Deployment

1. Start local devnet:
```bash
clarinet devnet start
```

2. Deploy contracts:
```bash
clarinet deploy --devnet
```

3. Initialize the contract:
```bash
clarinet console
>> (contract-call? .AgeingPopulation initialize)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Security Notes

### Risk Factors

- **Oracle Risk**: Price feeds depend on authorized oracles; compromised oracles could affect system stability
- **Liquidation Risk**: Positions below 150% collateral ratio may become undercollateralized
- **Smart Contract Risk**: Contract bugs could result in loss of funds

### Security Features

- **Access Control**: Critical functions restricted to contract owner
- **Collateral Requirements**: Minimum 150% collateralization ratio enforced
- **Emergency Pause**: Contract can be paused to halt operations if needed
- **Input Validation**: All user inputs validated for security and correctness

### Best Practices

- **Monitor Collateral Ratios**: Regularly check position health to avoid liquidation risk
- **Oracle Verification**: Verify oracle price feeds before large transactions
- **Gradual Exposure**: Start with small positions to understand system behavior
- **Stay Informed**: Monitor contract announcements for important updates

### Audit Status

This contract has not undergone a professional security audit. Use at your own risk and consider having the code audited before deploying significant value.

## Error Codes

- `u401`: Not authorized
- `u402`: Insufficient balance
- `u403`: Invalid amount
- `u404`: Invalid price
- `u405`: Contract paused

## Contributing

Please ensure all contributions include:
- Comprehensive tests
- Documentation updates
- Security consideration analysis

## License

[Add appropriate license information]

## Contact

[Add contact information for project maintainers]