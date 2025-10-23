# ProductDAO

A decentralized feature prioritization protocol that empowers token holders to propose and vote on product features. Built on the Stacks blockchain using Clarity smart contracts.

## Overview

ProductDAO is a governance protocol that enables communities to democratically decide which product features should be prioritized for development. Token holders can propose new features and vote on proposals using their governance tokens, with voting power proportional to token holdings.

## Features

- **Governance Token System**: Native fungible token for voting and governance rights
- **Feature Proposal Mechanism**: Token holders can submit feature requests with titles and descriptions
- **Weighted Voting**: Voting power based on token balance ensures proportional representation
- **Vote Tracking**: Prevents double voting and maintains transparent vote records
- **Status Management**: Track features through their lifecycle (active, closed, implemented)
- **Token Distribution**: Flexible token minting and transfer capabilities
- **Minimum Proposal Threshold**: Requires 100 tokens to propose features, preventing spam
- **Administrative Controls**: Owner can manage feature statuses and mint tokens

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Epoch**: Latest

### Contract Architecture

#### Token Economics
- **Initial Supply**: 1,000,000 governance tokens
- **Minimum Proposal Requirement**: 100 tokens
- **Token Type**: Fungible token (governance-token)
- **Voting Weight**: 1 token = 1 vote

#### Data Structures

**Features Map**
```clarity
{
  feature-id: uint,
  title: string-ascii (max 100 chars),
  description: string-ascii (max 500 chars),
  proposer: principal,
  votes: uint,
  status: string-ascii (max 20 chars),
  created-at: uint
}
```

**Feature Votes Map**
```clarity
{
  feature-id: uint,
  voter: principal,
  vote-weight: uint
}
```

#### Error Codes
- `u100` - Owner-only operation
- `u101` - Insufficient token balance
- `u102` - Feature not found
- `u103` - Already voted on this feature
- `u104` - Feature already exists
- `u105` - Invalid feature data
- `u106` - Voting closed
- `u107` - Unauthorized operation

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (v14 or higher)
- A Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ProductDAO
```

2. Navigate to the contract directory:
```bash
cd ProductDAO_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Initialize the Contract

```clarity
(contract-call? .ProductDAO initialize)
```

### Mint Governance Tokens (Owner Only)

```clarity
(contract-call? .ProductDAO mint u1000 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Transfer Tokens

```clarity
(contract-call? .ProductDAO transfer
  u100
  tx-sender
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  none)
```

### Propose a Feature

```clarity
(contract-call? .ProductDAO propose-feature
  "Dark Mode Support"
  "Add dark mode theme to improve user experience and reduce eye strain")
```

### Vote on a Feature

```clarity
(contract-call? .ProductDAO vote-on-feature u0)
```

### Check Token Balance

```clarity
(contract-call? .ProductDAO get-balance 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Get Feature Details

```clarity
(contract-call? .ProductDAO get-feature u0)
```

### Check Voting Power

```clarity
(contract-call? .ProductDAO get-voting-power 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Update Feature Status (Owner Only)

```clarity
(contract-call? .ProductDAO update-feature-status u0 "implemented")
```

## Contract Functions Documentation

### Read-Only Functions

#### `get-balance`
Returns the governance token balance for a given account.
- **Parameters**: `account` (principal)
- **Returns**: `(ok uint)` - Token balance

#### `get-total-supply`
Returns the total supply of governance tokens.
- **Returns**: `(ok uint)` - Total token supply

#### `get-feature`
Retrieves complete information about a specific feature.
- **Parameters**: `feature-id` (uint)
- **Returns**: `(ok (optional feature-data))` - Feature details or none

#### `get-total-features`
Returns the total number of features proposed.
- **Returns**: `(ok uint)` - Total feature count

#### `get-user-vote`
Gets voting information for a specific user on a feature.
- **Parameters**: `feature-id` (uint), `voter` (principal)
- **Returns**: `(ok (optional vote-data))` - Vote details or none

#### `has-voted`
Checks if a user has already voted on a feature.
- **Parameters**: `feature-id` (uint), `voter` (principal)
- **Returns**: `(ok bool)` - true if voted, false otherwise

#### `get-voting-power`
Returns the current voting power (token balance) of a user.
- **Parameters**: `user` (principal)
- **Returns**: `(ok uint)` - Voting power

### Public Functions

#### `initialize`
Initializes the contract and mints initial token supply to the contract owner.
- **Authorization**: Contract owner only
- **Returns**: `(ok true)` on success, error code on failure

#### `transfer`
Transfers governance tokens from sender to recipient.
- **Parameters**:
  - `amount` (uint) - Number of tokens to transfer
  - `sender` (principal) - Token sender
  - `recipient` (principal) - Token recipient
  - `memo` (optional buff 34) - Optional transfer memo
- **Authorization**: Must be called by sender
- **Returns**: `(ok true)` on success, error code on failure

#### `mint`
Mints new governance tokens to a recipient.
- **Parameters**:
  - `amount` (uint) - Number of tokens to mint
  - `recipient` (principal) - Token recipient
- **Authorization**: Contract owner only
- **Returns**: `(ok true)` on success, error code on failure

#### `propose-feature`
Submits a new feature proposal for community voting.
- **Parameters**:
  - `title` (string-ascii 100) - Feature title
  - `description` (string-ascii 500) - Feature description
- **Requirements**:
  - Proposer must hold at least 100 governance tokens
  - Title must be non-empty
- **Returns**: `(ok feature-id)` on success, error code on failure

#### `vote-on-feature`
Casts a vote on an active feature proposal.
- **Parameters**: `feature-id` (uint) - ID of feature to vote on
- **Requirements**:
  - Voter must hold at least 1 governance token
  - Feature must have "active" status
  - Voter must not have previously voted on this feature
- **Returns**: `(ok true)` on success, error code on failure

#### `update-feature-status`
Updates the status of a feature proposal.
- **Parameters**:
  - `feature-id` (uint) - Feature to update
  - `new-status` (string-ascii 20) - New status value
- **Authorization**: Contract owner only
- **Returns**: `(ok true)` on success, error code on failure

#### `close-voting`
Closes voting on a feature proposal.
- **Parameters**: `feature-id` (uint) - Feature to close
- **Authorization**: Contract owner only
- **Returns**: `(ok true)` on success, error code on failure

#### `mark-implemented`
Marks a feature as implemented.
- **Parameters**: `feature-id` (uint) - Feature to mark
- **Authorization**: Contract owner only
- **Returns**: `(ok true)` on success, error code on failure

## Deployment Guide

### Using Clarinet

#### 1. Deploy to Devnet

```bash
clarinet integrate
```

This starts a local devnet environment where you can test the contract.

#### 2. Deploy to Testnet

Update `settings/Testnet.toml` with your testnet configuration:

```toml
[network]
name = "testnet"
deployment_fee_rate = 10
```

Deploy:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

#### 3. Deploy to Mainnet

Update `settings/Mainnet.toml` with your mainnet configuration:

```toml
[network]
name = "mainnet"
deployment_fee_rate = 10
```

Deploy:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

### Post-Deployment Steps

1. **Initialize the Contract**
   ```clarity
   (contract-call? .ProductDAO initialize)
   ```

2. **Distribute Initial Tokens**
   Mint and distribute governance tokens to initial community members.

3. **Verify Deployment**
   Use a Stacks explorer to verify the contract deployment and test basic functions.

## Development Workflow

### Testing

Run the test suite:
```bash
clarinet test
```

### Console Testing

Start an interactive REPL:
```bash
clarinet console
```

Test contract functions interactively:
```clarity
(contract-call? .ProductDAO initialize)
(contract-call? .ProductDAO propose-feature "Test Feature" "This is a test")
(contract-call? .ProductDAO vote-on-feature u0)
```

### Code Analysis

Run static analysis:
```bash
clarinet check
```

## Security Considerations

### Access Controls
- **Owner Privileges**: Only the contract owner can initialize the contract, mint tokens, and update feature statuses
- **Authorization Checks**: Transfer function verifies that tx-sender matches the specified sender
- **Proposal Threshold**: 100-token minimum prevents spam proposals

### Voting Security
- **Double Voting Prevention**: Contract tracks all votes and prevents users from voting multiple times on the same feature
- **Vote Weight Snapshot**: Voting power is based on balance at the time of voting
- **Status Validation**: Only features with "active" status accept new votes

### Known Limitations
- **No Vote Delegation**: Users cannot delegate their voting power to others
- **No Vote Withdrawal**: Once cast, votes cannot be changed or withdrawn
- **Static Voting Power**: Vote weight is determined at voting time; subsequent token transfers do not affect existing votes
- **No Proposal Editing**: Feature proposals cannot be modified after submission
- **No Time-Based Voting Periods**: Voting remains open until manually closed by owner

### Best Practices
1. **Initialize Once**: Call the initialize function immediately after deployment
2. **Secure Owner Key**: The contract owner key should be secured with multi-sig or hardware wallet
3. **Token Distribution**: Distribute initial tokens carefully to establish fair governance
4. **Regular Status Updates**: Review and update feature statuses to maintain clean governance state
5. **Monitor Proposals**: Regularly review new proposals for quality and appropriateness
6. **Community Guidelines**: Establish off-chain guidelines for proposal standards

## License

This project is released under the MIT License.

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## Support

For questions, issues, or feature requests, please open an issue on the project repository.

## Acknowledgments

Built with Clarinet and deployed on the Stacks blockchain.
