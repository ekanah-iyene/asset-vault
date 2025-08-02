# AssetVault 🏢

[![Clarity Version](https://img.shields.io/badge/Clarity-3.1-blue)](https://clarity-lang.org/)
[![Stacks](https://img.shields.io/badge/Stacks-Blockchain-orange)](https://stacks.co/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Tests](https://img.shields.io/badge/Tests-Vitest-brightgreen)](https://vitest.dev/)

> Decentralized Real Estate Investment Protocol - Revolutionary blockchain infrastructure powering fractional ownership of premium real estate assets through semi-fungible tokens, automated yield distribution, and democratic governance mechanisms on Bitcoin's most secure layer-2 network.

## 🌟 Overview

AssetVault transforms traditional real estate investment by enabling seamless tokenization of high-value properties into tradeable digital shares. Property owners can unlock liquidity while investors gain access to previously exclusive markets through fractional ownership. The protocol features automated rental income distribution, transparent governance voting for property decisions, institutional-grade KYC compliance, and real-time asset valuation through decentralized oracle networks.

Built on Stacks blockchain for unparalleled Bitcoin security with smart contract programmability.

## ✨ Key Features

### 🏠 **Fractional Real Estate Ownership**

- **Tokenization**: Convert real-world properties into 100,000 tradeable digital tokens per asset
- **Liquidity**: Enable instant trading of traditionally illiquid real estate investments
- **Accessibility**: Lower barriers to entry for premium real estate markets

### 💰 **Automated Yield Distribution**

- **Rental Income**: Proportional distribution of rental payments to token holders
- **Smart Claims**: Automated dividend calculation and distribution system
- **Transparent Tracking**: Complete audit trail of all income distributions

### 🗳️ **Democratic Governance**

- **Proposal System**: Community-driven decision making for asset management
- **Proportional Voting**: Voting power based on token ownership percentage
- **Transparent Process**: On-chain voting with verifiable results

### 🛡️ **Institutional-Grade Security**

- **KYC Compliance**: Multi-level verification system for regulatory compliance
- **Access Controls**: Role-based permissions and security validations
- **Oracle Integration**: Real-time asset valuation through decentralized price feeds

## 🏗️ Architecture

### Smart Contract Structure

```text
AssetVault Contract
├── Asset Registry          # Core asset metadata and ownership
├── Token Ledger           # Fractional ownership tracking
├── Governance System      # Democratic proposal and voting
├── Dividend Distribution  # Automated yield management
├── KYC Compliance        # Regulatory compliance system
└── Oracle Integration    # Real-time asset valuation
```

### Core Data Structures

- **Assets Map**: Comprehensive asset metadata and state tracking
- **Token Balances**: Fractional ownership ledger
- **Proposals**: Democratic governance infrastructure
- **Dividend Claims**: Yield distribution tracking
- **KYC Status**: Compliance verification registry
- **Price Feeds**: Oracle-based asset valuation

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) >= 2.0.0
- [Node.js](https://nodejs.org/) >= 18.0.0
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/ekanah-iyene/asset-vault.git
   cd asset-vault
   ```

2. **Install dependencies**

   ```bash
   npm install
   ```

3. **Check contract syntax**

   ```bash
   clarinet check
   ```

4. **Run tests**

   ```bash
   npm test
   ```

### Project Structure

```text
asset-vault/
├── contracts/
│   └── asset-vault.clar        # Main smart contract
├── tests/
│   └── asset-vault.test.ts     # Test suite
├── settings/
│   ├── Devnet.toml            # Development network settings
│   ├── Testnet.toml           # Testnet configuration
│   └── Mainnet.toml           # Mainnet configuration
├── Clarinet.toml              # Project configuration
├── package.json               # Node.js dependencies
└── README.md                  # This file
```

## 📋 Usage Examples

### Asset Registration

```clarity
;; Register a new real estate asset
(contract-call? .asset-vault register-asset 
  "https://metadata.example.com/property-123" 
  u50000000000)  ;; 50M microSTX asset value
```

### Token Trading

```clarity
;; Transfer tokens between accounts
(contract-call? .asset-vault transfer-tokens 
  u1        ;; asset-id
  u1000     ;; amount
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)  ;; recipient
```

### Dividend Claims

```clarity
;; Claim proportional dividends
(contract-call? .asset-vault claim-dividends u1)
```

### Governance Participation

```clarity
;; Create a governance proposal
(contract-call? .asset-vault create-proposal 
  u1                                    ;; asset-id
  "Upgrade property HVAC system"        ;; title
  u144                                  ;; duration (24 hours)
  u10000)                              ;; minimum votes required

;; Vote on a proposal
(contract-call? .asset-vault vote 
  u1        ;; proposal-id
  true      ;; vote-for
  u5000)    ;; voting power amount
```

## 🧪 Testing

### Run All Tests

```bash
npm test
```

### Generate Coverage Report

```bash
npm run test:report
```

### Watch Mode (Development)

```bash
npm run test:watch
```

### Contract Validation

```bash
clarinet check
```

## 🔧 Configuration

### Network Deployment

The contract supports deployment across multiple Stacks networks:

- **Devnet**: Local development environment
- **Testnet**: Public testing network
- **Mainnet**: Production Bitcoin layer

Configuration files are located in the `settings/` directory.

### Protocol Parameters

| Parameter | Value | Description |
|-----------|-------|-------------|
| `MAX-ASSET-VALUE` | 1T microSTX | Maximum asset valuation |
| `MIN-ASSET-VALUE` | 1K microSTX | Minimum asset valuation |
| `tokens-per-asset` | 100,000 | Standard fractionalization ratio |
| `MAX-DURATION` | 144 blocks | Maximum proposal duration (~24 hours) |
| `MAX-KYC-LEVEL` | 5 | Maximum verification level |

## 🔒 Security Considerations

### Access Controls

- Contract owner privileges for asset registration
- KYC requirements for sensitive operations
- Voting power validation for governance participation

### Input Validation

- Comprehensive parameter validation for all public functions
- Range checks for asset values and durations
- URI format validation for metadata

### Economic Security

- Proportional voting prevents governance attacks
- Minimum thresholds ensure meaningful participation
- Automated dividend calculations prevent manipulation

## 🤝 Contributing

We welcome contributions to AssetVault! Please follow these guidelines:

1. **Fork the repository**
2. **Create a feature branch**

   ```bash
   git checkout -b feature/amazing-feature
   ```

3. **Write tests** for new functionality
4. **Ensure all tests pass**

   ```bash
   npm test
   ```

5. **Submit a pull request**

### Development Workflow

1. Write Clarity contract code
2. Add comprehensive tests
3. Validate with `clarinet check`
4. Run test suite with `npm test`
5. Update documentation as needed

## 📚 API Reference

### Public Functions

#### Asset Management

- `register-asset(metadata-uri, asset-value)` - Register new real estate asset
- `update-asset-value(asset-id, new-value)` - Update asset valuation

#### Token Operations

- `transfer-tokens(asset-id, amount, recipient)` - Transfer fractional ownership
- `get-balance(owner, asset-id)` - Query token balance

#### Dividend System

- `distribute-dividends(asset-id, amount)` - Add rental income to pool
- `claim-dividends(asset-id)` - Claim proportional share

#### Governance

- `create-proposal(asset-id, title, duration, minimum-votes)` - Create proposal
- `vote(proposal-id, vote-for, amount)` - Participate in governance

### Read-Only Functions

- `get-asset-info(asset-id)` - Retrieve asset details
- `get-proposal(proposal-id)` - Get proposal information
- `get-vote(proposal-id, voter)` - Check voting participation
- `get-price-feed(asset-id)` - Get oracle price data

## 📄 License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Stacks Foundation** for the robust blockchain infrastructure
- **Clarity Language** for secure smart contract development
- **Bitcoin Network** for ultimate security and decentralization
- **Open Source Community** for continuous innovation and collaboration
