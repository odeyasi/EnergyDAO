# EnergyDAO Smart Contract

## Overview
A decentralized energy transition governance contract for the Stacks blockchain that enables community voting on green energy adoption and emission reduction targets with escrow-locked implementation funding.

## Key Features

### 1. **Community Voting System**
- Weighted voting power system for democratic decision-making
- Voters must be registered with voting power to participate
- One vote per address per proposal
- Voting period: ~10 days (1440 blocks)
- Quorum requirement: 20% of total voting power

### 2. **Proposal Management**
- Create proposals with:
  - Title and description
  - Emission reduction targets (in tons of CO2)
  - Funding requirements (in micro-STX)
- Track proposal lifecycle: creation → voting → execution
- Automatic approval based on quorum and majority votes

### 3. **Escrow-Locked Funding**
- Community members can fund proposals by depositing STX into escrow
- Funds are locked in the contract until proposal is approved
- Only approved proposals can release funds
- Proposers control fund distribution to implementation recipients
- Protection against unauthorized fund withdrawal

### 4. **Emission Reduction Tracking**
- Each proposal includes emission reduction targets
- Track achieved vs. target emissions
- Owner verification of emission reductions
- Global emission target aggregation across all approved proposals

## Main Functions

### Public Functions
- `register-voter` - Register voters with voting power (owner only)
- `create-proposal` - Create new green energy proposals
- `fund-proposal` - Deposit STX into escrow for a proposal
- `vote` - Cast weighted votes on proposals
- `execute-proposal` - Finalize voting and determine approval
- `release-funds` - Release escrow funds for approved proposals
- `verify-emission-reduction` - Verify achieved emission reductions (owner only)
- `set-global-emission-target` - Set global emission targets (owner only)

### Read-Only Functions
- `get-proposal` - Get proposal details
- `get-vote` - Get vote information for a voter
- `get-voting-power` - Get voting power for an address
- `get-escrow` - Get escrow amount for a proposal
- `get-emission-data` - Get emission reduction tracking data
- `get-global-emission-target` - Get global emission target
- `get-total-voting-power` - Get total voting power in the system
- `get-proposal-count` - Get total number of proposals
- `is-proposal-active` - Check if proposal is in voting period
- `get-proposal-results` - Get voting results for a proposal

## Workflow Example

1. **Setup**: Contract owner registers voters with voting power
2. **Proposal Creation**: Community member creates a proposal for solar panel installation with 1000 tons CO2 reduction target
3. **Funding**: Community members deposit STX into escrow to fund the proposal
4. **Voting**: Registered voters cast their weighted votes during the 10-day period
5. **Execution**: After voting period, anyone can execute the proposal
6. **Approval**: If quorum is met and majority voted yes, proposal is approved
7. **Implementation**: Proposer releases escrow funds to implementation partners
8. **Verification**: Contract owner verifies achieved emission reductions

## Security Features
- Owner-only functions for voter registration and verification
- Proposer-only fund release
- Protection against double voting
- Protection against releasing funds twice
- Checks for proposal approval before fund release
- Voting period enforcement

## Technical Details
- **Blockchain**: Stacks
- **Language**: Clarity 3
- **Token**: STX (for funding)
- **Voting Period**: 1440 blocks (~10 days)
- **Quorum**: 20% of total voting power
