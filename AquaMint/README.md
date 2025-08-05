# AquaMint 🌊

A water-themed NFT collection smart contract built on the Stacks blockchain using Clarity. AquaMint allows users to mint unique digital collectibles inspired by various forms of water, from serene lakes to powerful waterfalls.

## 📖 Overview

AquaMint is a comprehensive NFT smart contract that combines:
- **Water-themed collectibles** with 8 unique aqua types
- **Dynamic rarity system** with 4 rarity tiers
- **Built-in marketplace** for seamless trading
- **Admin controls** for collection management
- **Metadata generation** with unique attributes

## 🌟 Features

### Core NFT Functionality
- ✅ ERC-721 compatible NFT standard
- ✅ Secure minting with STX payment
- ✅ Transfer and ownership management
- ✅ Token URI and metadata support

### Water Theme System
- 🌊 **8 Aqua Types**: Ocean, River, Lake, Waterfall, Spring, Glacier, Rain, Mist
- 💎 **4 Rarity Levels**: Common (60%), Rare (20%), Epic (10%), Legendary (5%)
- 🎨 **Dynamic Metadata**: Auto-generated names, descriptions, and attributes

### Built-in Marketplace
- 💰 List NFTs for sale in STX
- 🛒 Direct purchase functionality
- 📊 Price discovery and trading
- 🔒 Secure escrow system

### Admin Controls
- ⚙️ Adjustable mint price
- 🎯 Configurable max supply
- 🔄 Toggle minting on/off
- 💸 Fund withdrawal system

## 🚀 Quick Start

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Stacks and Clarity
- STX tokens for testing

### Installation

1. **Clone or download the contract**
```bash
# Create a new Clarinet project
clarinet new aquamint-project
cd aquamint-project

# Add the contract file
cp aquamint.clar contracts/
```

2. **Update Clarinet.toml**
```toml
[contracts.aquamint]
path = "contracts/aquamint.clar"
```

3. **Check the contract**
```bash
clarinet check
```

4. **Deploy locally**
```bash
clarinet console
```

## 🎮 Usage Guide

### For Users

#### Minting an AquaMint NFT
```clarity
;; Mint an NFT to your address (costs 1 STX)
(contract-call? .aquamint mint tx-sender)
```

#### Checking Your Collection
```clarity
;; Get your token count
(contract-call? .aquamint get-user-token-count tx-sender)

;; Get metadata for token #1
(contract-call? .aquamint get-token-metadata u1)
```

#### Trading NFTs
```clarity
;; List token #1 for 5 STX
(contract-call? .aquamint list-in-ustx u1 u5000000 tx-sender)

;; Buy a listed token
(contract-call? .aquamint buy-in-ustx u1 'SP1234...SELLER)

;; Remove listing
(contract-call? .aquamint unlist-in-ustx u1)
```

### For Developers

#### Key Functions

**Read-Only Functions:**
- `get-last-token-id()` - Returns the last minted token ID
- `get-token-metadata(token-id)` - Returns full metadata for a token
- `get-owner(token-id)` - Returns the owner of a token
- `get-mint-price()` - Returns current mint price
- `get-market-listing(token-id)` - Returns marketplace listing details

**Public Functions:**
- `mint(recipient)` - Mint a new NFT
- `transfer(token-id, sender, recipient)` - Transfer an NFT
- `list-in-ustx(token-id, price, commission)` - List NFT for sale
- `buy-in-ustx(token-id, commission)` - Purchase a listed NFT

## 🏗️ Contract Architecture

### Data Structures

#### NFT Definition
```clarity
(define-non-fungible-token aqua-nft uint)
```

#### Core Data Variables
- `last-token-id` - Tracks the latest minted token
- `max-supply` - Maximum number of tokens (default: 10,000)
- `mint-price` - Cost to mint in microSTX (default: 1 STX)
- `minting-enabled` - Toggle for minting functionality

#### Metadata Structure
```clarity
{
    name: (string-utf8 64),           ;; "AquaMint #123"
    description: (string-utf8 256),   ;; Descriptive text
    image: (string-utf8 256),         ;; Image URL
    aqua-type: (string-ascii 32),     ;; Water type
    rarity: (string-ascii 16),        ;; Rarity tier
    minted-at: uint                   ;; Block height
}
```

### Rarity Distribution

| Rarity | Percentage | Description |
|--------|------------|-------------|
| Common | 60% | Standard water collectibles |
| Rare | 20% | Uncommon water formations |
| Epic | 10% | Extraordinary aquatic scenes |
| Legendary | 5% | Ultra-rare mythical waters |

### Aqua Types

1. **Ocean** 🌊 - Vast saltwater bodies
2. **River** 🏞️ - Flowing freshwater streams
3. **Lake** 🏔️ - Peaceful enclosed waters
4. **Waterfall** 💧 - Cascading water features
5. **Spring** ⛲ - Natural water sources
6. **Glacier** 🏔️ - Frozen water formations
7. **Rain** ☔ - Atmospheric water
8. **Mist** 🌫️ - Ethereal water vapor

## 🔧 Admin Functions

### Contract Management
```clarity
;; Set new mint price (owner only)
(contract-call? .aquamint set-mint-price u2000000) ;; 2 STX

;; Update max supply (owner only)
(contract-call? .aquamint set-max-supply u5000)

;; Toggle minting on/off (owner only)
(contract-call? .aquamint toggle-minting)

;; Withdraw contract funds (owner only)
(contract-call? .aquamint withdraw-funds)
```

## 🧪 Testing

### Unit Tests
Create test files in the `tests/` directory:

```typescript
// tests/aquamint_test.ts
import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v1.0.0/index.ts';

Clarinet.test({
    name: "Can mint an AquaMint NFT",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get('deployer')!;
        const user = accounts.get('wallet_1')!;
        
        let block = chain.mineBlock([
            Tx.contractCall('aquamint', 'mint', [types.principal(user.address)], user.address)
        ]);
        
        block.receipts[0].result.expectOk().expectUint(1);
    }
});
```

### Test Scenarios
- ✅ Successful minting
- ✅ Ownership verification
- ✅ Transfer functionality
- ✅ Marketplace operations
- ✅ Admin controls
- ✅ Error handling

## 🔒 Security Features

### Access Control
- **Owner-only functions** protected by address verification
- **Token ownership** validation for transfers and listings
- **Balance checks** before operations

### Error Handling
- Comprehensive error codes for all failure scenarios
- Input validation and sanitization
- Safe mathematical operations

### Error Codes
```clarity
u100 - Owner only operation
u101 - Not token owner
u102 - Listing not found
u103 - Wrong commission
u104 - NFT mint failed
u105 - NFT not found
u106 - Sender equals recipient
u107 - Invalid token ID
u108 - Max supply reached
u109 - Insufficient funds
```

## 🌐 Deployment

### Testnet Deployment
```bash
# Deploy to testnet
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment
```bash
# Deploy to mainnet (ensure thorough testing first)
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## 📊 Economics

### Mint Pricing
- **Default Price**: 1 STX per mint
- **Revenue Model**: All mint fees go to contract owner
- **Supply Cap**: 10,000 tokens (adjustable)

### Marketplace
- **Trading**: Direct STX payments
- **Fees**: No platform fees (customizable)
- **Liquidity**: Instant settlement

## 🛣️ Roadmap

### Phase 1 - Core Features ✅
- [x] Basic NFT functionality
- [x] Water-themed metadata
- [x] Built-in marketplace
- [x] Admin controls

### Phase 2 - Enhanced Features
- [ ] Breeding/combination mechanics
- [ ] Staking rewards
- [ ] Governance tokens
- [ ] Cross-chain bridges

### Phase 3 - Community Features
- [ ] DAO governance
- [ ] Community treasury
- [ ] Creator royalties
- [ ] Environmental partnerships

## 🤝 Contributing

We welcome contributions! Please follow these steps:

1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests
4. Update documentation
5. Submit a pull request

### Development Guidelines
- Follow Clarity best practices
- Add tests for all new features
- Update README for any changes
- Use descriptive commit messages