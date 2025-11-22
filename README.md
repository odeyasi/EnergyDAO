# EnergyDAO

A decentralized autonomous organization (DAO) for governing energy transition initiatives on the Stacks blockchain. EnergyDAO enables community-driven decision-making on green energy adoption and emission reduction targets, with transparent escrow-locked funding mechanisms to ensure accountability and proper resource allocation.

## Overview

EnergyDAO is a Clarity smart contract that provides a governance framework for energy transition projects. Community members with voting power can propose, vote on, and fund initiatives aimed at reducing carbon emissions and promoting renewable energy adoption. All proposal funding is held in escrow until proposals are approved and verified, ensuring that resources are allocated transparently and efficiently.

## Features

- **Decentralized Governance**: Community-driven proposal creation and voting mechanism
- **Weighted Voting System**: Configurable voting power based on stake or participation
- **Escrow-Locked Funding**: Secure fund management with release only for approved proposals
- **Emission Tracking**: Track and verify CO2 reduction targets and achievements
- **Quorum Requirements**: 20% quorum threshold ensures meaningful participation
- **Time-Bound Voting**: 10-day voting periods for structured decision-making
- **Transparent Results**: Public read-only functions for complete transparency
- **Global Target Tracking**: Cumulative emission reduction goal management

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Epoch**: Latest
- **Voting Period**: 1440 blocks (~10 days, assuming 10-minute blocks)
- **Quorum Requirement**: 20% of total voting power
- **Currency**: STX (micro-STX for funding amounts)

## Project Structure

```
EnergyDAO/
├── EnergyDAO_contract/
│   ├── contracts/
│   │   └── EnergyDAO.clar          # Main smart contract
│   ├── settings/
│   │   ├── Devnet.toml             # Development network settings
│   │   ├── Testnet.toml            # Testnet configuration
│   │   └── Mainnet.toml            # Mainnet configuration
│   ├── Clarinet.toml               # Project configuration
│   └── package.json                # Node.js dependencies
└── README.md                       # This file
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- [Node.js](https://nodejs.org/) (v14 or higher) - For development dependencies
- [Stacks Wallet](https://www.hiro.so/wallet) - For interacting with deployed contracts

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd EnergyDAO
```

2. Navigate to the contract directory:
```bash
cd EnergyDAO_contract
```

3. Install dependencies (if applicable):
```bash
npm install
```

4. Verify the contract compiles:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### For Contract Owners

#### Register Voters
The contract owner must register voters and assign voting power before they can participate:

```clarity
(contract-call? .EnergyDAO register-voter 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 u100)
```

#### Verify Emission Reductions
After a proposal is executed, the owner can verify achieved emission reductions:

```clarity
(contract-call? .EnergyDAO verify-emission-reduction u0 u5000)
```

#### Set Global Emission Target
Update the global emission reduction target:

```clarity
(contract-call? .EnergyDAO set-global-emission-target u100000)
```

### For Community Members

#### Create a Proposal
Any registered voter can create a proposal:

```clarity
(contract-call? .EnergyDAO create-proposal
  "Solar Panel Installation"
  "Install solar panels on 50 community buildings to reduce grid dependency and carbon emissions by 5000 tons annually"
  u5000  ;; emission reduction target in tons
  u1000000000  ;; funding amount in micro-STX (1000 STX)
)
```

#### Fund a Proposal
Community members can contribute to proposal funding via escrow:

```clarity
(contract-call? .EnergyDAO fund-proposal u0 u100000000)  ;; Fund proposal 0 with 100 STX
```

#### Vote on a Proposal
Cast a vote (yes or no) on an active proposal:

```clarity
;; Vote yes
(contract-call? .EnergyDAO vote u0 true)

;; Vote no
(contract-call? .EnergyDAO vote u0 false)
```

#### Execute a Proposal
After the voting period ends, finalize the proposal:

```clarity
(contract-call? .EnergyDAO execute-proposal u0)
```

#### Release Funds
If the proposal is approved, the proposer can release funds to the implementation recipient:

```clarity
(contract-call? .EnergyDAO release-funds u0 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Query Functions

#### Get Proposal Details
```clarity
(contract-call? .EnergyDAO get-proposal u0)
```

#### Check Voting Power
```clarity
(contract-call? .EnergyDAO get-voting-power 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Get Proposal Results
```clarity
(contract-call? .EnergyDAO get-proposal-results u0)
```

#### Check if Proposal is Active
```clarity
(contract-call? .EnergyDAO is-proposal-active u0)
```

#### Get Escrow Amount
```clarity
(contract-call? .EnergyDAO get-escrow u0)
```

#### Get Emission Data
```clarity
(contract-call? .EnergyDAO get-emission-data u0)
```

#### Get Global Statistics
```clarity
(contract-call? .EnergyDAO get-global-emission-target)
(contract-call? .EnergyDAO get-total-voting-power)
(contract-call? .EnergyDAO get-proposal-count)
```

## Contract Functions Documentation

### Public Functions

#### `register-voter`
**Access**: Owner only
**Parameters**:
- `voter` (principal): Address to register
- `power` (uint): Voting power to assign

Registers a new voter or updates existing voting power. Automatically updates total voting power.

#### `create-proposal`
**Access**: Registered voters only
**Parameters**:
- `title` (string-ascii 100): Proposal title
- `description` (string-utf8 500): Detailed description
- `emission-target` (uint): Target CO2 reduction in tons
- `funding-amount` (uint): Required funding in micro-STX

Creates a new proposal and initializes emission tracking. Returns proposal ID.

#### `fund-proposal`
**Access**: Anyone
**Parameters**:
- `proposal-id` (uint): Target proposal
- `amount` (uint): STX amount in micro-STX

Transfers STX to contract escrow for the specified proposal.

#### `vote`
**Access**: Registered voters only
**Parameters**:
- `proposal-id` (uint): Target proposal
- `vote-yes` (bool): true for yes, false for no

Casts a weighted vote on an active proposal. Each voter can only vote once per proposal.

#### `execute-proposal`
**Access**: Anyone (after voting period)
**Parameters**:
- `proposal-id` (uint): Proposal to execute

Finalizes voting and determines approval based on quorum and majority. Updates global emission targets if approved.

#### `release-funds`
**Access**: Proposer only
**Parameters**:
- `proposal-id` (uint): Source proposal
- `recipient` (principal): Fund recipient address

Releases escrowed funds for approved proposals to the specified recipient.

#### `verify-emission-reduction`
**Access**: Owner only
**Parameters**:
- `proposal-id` (uint): Target proposal
- `achieved-amount` (uint): Verified reduction amount in tons

Records verified emission reduction achievements for tracking and accountability.

#### `set-global-emission-target`
**Access**: Owner only
**Parameters**:
- `target` (uint): New global target in tons

Manually sets the global emission reduction target.

### Read-Only Functions

- `get-proposal (proposal-id uint)`: Returns full proposal details
- `get-vote (proposal-id uint) (voter principal)`: Returns vote record
- `get-voting-power (voter principal)`: Returns voter's power
- `get-escrow (proposal-id uint)`: Returns escrowed amount
- `get-emission-data (proposal-id uint)`: Returns emission tracking data
- `get-global-emission-target ()`: Returns global CO2 reduction target
- `get-total-voting-power ()`: Returns sum of all voting power
- `get-proposal-count ()`: Returns total number of proposals
- `is-proposal-active (proposal-id uint)`: Checks if voting is ongoing
- `get-proposal-results (proposal-id uint)`: Returns vote tallies and status

## Error Codes

- `u100`: Owner-only function called by non-owner
- `u101`: Proposal or data not found
- `u102`: Voter has already voted on this proposal
- `u103`: Voting period has ended
- `u104`: Voting period has not ended yet
- `u105`: Insufficient funds in escrow
- `u106`: Proposal was not approved
- `u107`: Proposal already executed or funds already released
- `u108`: Unauthorized action (e.g., no voting power)

## Deployment Guide

### Development Network (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
::deploy_contract EnergyDAO ./contracts/EnergyDAO.clar
```

### Testnet Deployment

1. Configure your Testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and configure `settings/Mainnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the generated deployment plan carefully

4. Deploy to Mainnet:
```bash
clarinet deployments apply --mainnet
```

**WARNING**: Mainnet deployment is irreversible. Ensure thorough testing on Devnet and Testnet first.

## Security Considerations

### Audit Status
This contract has not undergone a professional security audit. Use at your own risk.

### Security Features

1. **Access Control**: Owner-only functions for voter registration and emission verification
2. **Vote Prevention**: Users cannot vote multiple times on the same proposal
3. **Escrow Protection**: Funds are locked and only released for approved proposals
4. **Authorization Checks**: Only proposers can release funds for their proposals
5. **Execution Guards**: Proposals cannot be executed before voting ends or executed twice
6. **State Validation**: Comprehensive checks prevent invalid state transitions

### Known Limitations

1. **No Proposal Cancellation**: Once created, proposals cannot be cancelled or modified
2. **No Fund Refund Mechanism**: Escrowed funds cannot be returned if proposal fails
3. **Owner Centralization**: Contract owner has significant control over voter registration and verification
4. **No Dispute Resolution**: No on-chain mechanism for handling disputes about emission verification
5. **Fixed Voting Parameters**: Quorum and voting period are hardcoded constants

### Best Practices

- Only fund proposals you trust and understand
- Verify proposal details before voting
- Monitor escrow amounts and fund releases
- Keep track of emission reduction claims and verifications
- Maintain backup of all transaction records
- Test thoroughly on Devnet/Testnet before Mainnet use

## Governance Model

### Proposal Lifecycle

1. **Creation**: Registered voter creates proposal with emission target and funding requirement
2. **Funding**: Community members contribute STX to proposal escrow
3. **Voting**: Registered voters cast weighted votes during 10-day period
4. **Execution**: After voting ends, anyone can execute to finalize results
5. **Approval Check**: Quorum (20%) and majority determine approval
6. **Fund Release**: Proposer releases funds to implementation team
7. **Verification**: Owner verifies achieved emission reductions

### Voting Power Distribution

Voting power is assigned by the contract owner and can be based on:
- Token holdings or stake amount
- Historical participation
- Expertise or credentials
- Community reputation
- Equal distribution (one person, one vote)

The implementation of voting power assignment is off-chain and at the discretion of the DAO administrators.

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with detailed description

## License

This project's license is not specified. Please contact the project maintainers for licensing information.

## Support

For questions, issues, or contributions:
- Open an issue in the repository
- Review existing proposals and documentation
- Join the community discussion channels

## Disclaimer

This smart contract handles financial transactions and governance decisions. Users should:
- Understand the risks involved in blockchain transactions
- Verify all contract interactions before signing
- Never share private keys or seed phrases
- Conduct independent security reviews
- Consult with legal and financial advisors as needed

The developers are not responsible for any losses incurred through the use of this contract.
