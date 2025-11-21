# SatoshiDuel

A Bitcoin-native PvP fighting platform built on the Stacks ecosystem that brings competitive combat mechanics and real economic rewards to blockchain gaming.

## Overview

SatoshiDuel is a Web3 esports protocol that enables fighters to compete in head-to-head matches, earn skill points, climb tier rankings, and claim Bitcoin-backed rewards. The platform leverages Stacks' settlement on Bitcoin to provide true Bitcoin-native asset ownership and transparent, immutable match mechanics.

## Features

- **Fighter Ranking System**: Track tier levels, skill progression, and match victories
- **Match Management**: Create, join, and compete in matches with configurable prize pools
- **Skill-Based Progression**: Earn skill points through victories to increase your fighter tier
- **Reward Distribution**: Win matches and claim STX prizes
- **Transparent Mechanics**: All game logic is on-chain and verifiable
- **Bitcoin Settlement**: All rewards ultimately settle on Bitcoin through Stacks

## How It Works

1. **Register as Fighter**: New players call `initialize-fighter` to create their combat profile
2. **Create Matches**: Tournament masters create matches with prize pools and intensity levels
3. **Join Match**: Fighters enter matches to compete against opponents
4. **Claim Victory**: Submit combat proof to win the match and earn rewards
5. **Withdraw Earnings**: Claim accumulated STX earnings to their wallet

## Smart Contract Architecture

### Data Maps

- **fighters**: Stores fighter stats (tier, skill-points, earnings, matches-won)
- **matches**: Contains match metadata (name, prize-amount, intensity-level, is-open)
- **fighter-match-history**: Tracks individual match participation and victories per fighter

### Key Functions

#### Public Functions

- `initialize-fighter`: Register as a new fighter
- `create-match(name, prize-amount, intensity-level)`: Create a new match (master only)
- `join-match(match-id)`: Enter a match competition
- `claim-victory(match-id, combat-score)`: Win a match and claim reward
- `withdraw-earnings()`: Withdraw accumulated match earnings

#### Read-Only Functions

- `get-fighter-profile(fighter)`: View a fighter's statistics and history
- `get-match-info(match-id)`: Get match details and prize information
- `get-fighter-match-history(fighter, match-id)`: Check match participation record
- `get-total-payouts-distributed()`: View total prize payouts awarded

## Getting Started

### Prerequisites

- Stacks wallet (Hiro Wallet recommended)
- STX testnet tokens for transactions
- Clarity contract deployment tool (Clarinet)

### Deployment

```bash
# Install Clarinet
npm install -g clarinet

# Create a new project
clarinet create satoshiduel

# Deploy to testnet
clarinet deploy --testnet
```

### Usage Example

```clarity
;; Register as a fighter
(contract-call? .satoshiduel initialize-fighter)

;; Join a match (assuming match-id 0 exists)
(contract-call? .satoshiduel join-match u0)

;; Claim victory in the match
(contract-call? .satoshiduel claim-victory u0 u88)

;; Check your fighter profile
(contract-call? .satoshiduel get-fighter-profile tx-sender)
```

## Roadmap

- Phase 1: Core match and reward system (Current)
- Phase 2: Tournament brackets and seasonal competitions
- Phase 3: NFT-based fighter characters and equipment
- Phase 4: Team-based multiplayer matches
- Phase 5: Decentralized governance for match creation

## Technical Stack

- **Smart Contracts**: Clarity (Stacks)
- **Settlement Layer**: Bitcoin
- **Blockchain Platform**: Stacks 2.0

## Security Considerations

- Master-only functions are protected with authorization checks
- Match validation prevents invalid reward claims
- Victory verification prevents duplicate payouts
- Error codes provide clear feedback for all interactions
- All state changes are atomic and verifiable on-chain

## Contributing

We welcome contributions! Please open an issue or submit a pull request with improvements.
