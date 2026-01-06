
A blockchain-based system for tracking charitable donations with complete transparency and auditability. Every contribution is permanently recorded on-chain, enabling donors to verify their gifts and the public to monitor fund allocation.

## Overview

This smart contract enables charitable organizations to receive, manage, and distribute funds while maintaining full transparency. Donors can track their contributions, charities can demonstrate accountability, and auditors can verify all transactions.

## Core Features

### Donation Management
- Accept donations from any user
- Record donation amounts, timestamps, and donor addresses
- Track cumulative donation totals per donor
- Maintain organization-wide donation statistics

### Fund Allocation
- Charities can allocate funds to specific campaigns or recipients
- Each allocation is recorded with purpose, amount, and timestamp
- Allocation history is publicly viewable

### Withdrawal System
- Only authorized charity administrators can withdraw funds
- Withdrawal requests include amount, recipient, and purpose
- Complete withdrawal history maintained on-chain

### Reporting & Analytics
- Real-time balance tracking
- Donation summaries by donor
- Allocation reports by campaign
- Withdrawal audit trails
- Percentage calculations for fund utilization

### Access Control
- Owner-managed administrator privileges
- Multi-admin support for decentralized governance
- Admin addition and removal functionality

## Contract Functions

### Public Functions

#### `donate`
Record a donation from a user with STX transfer.

#### `allocate-funds`
Allocate funds to a specific campaign or purpose (admin only).

#### `withdraw-funds`
Withdraw funds to a specified recipient address (admin only).

#### `add-administrator`
Grant admin privileges to a new principal (owner only).

#### `remove-administrator`
Revoke admin privileges from a principal (owner only).

### Read-Only Functions

#### `get-balance`
Returns the current contract balance.

#### `get-donor-info`
Retrieves donation information for a specific donor.

#### `get-total-donations`
Returns the total amount donated to the charity.

#### `get-total-allocated`
Returns the total amount allocated across all campaigns.

#### `get-total-withdrawn`
Returns the total amount withdrawn from the contract.

#### `get-allocation-details`
Retrieves information about a specific allocation.

#### `get-withdrawal-details`
Retrieves information about a specific withdrawal.

#### `get-donation-count`
Returns the total number of donations received.

#### `get-allocation-count`
Returns the total number of fund allocations made.

#### `get-withdrawal-count`
Returns the total number of withdrawals processed.

#### `is-administrator`
Checks if a principal has admin privileges.

## Data Structures

### Donors Map
Tracks individual donor information:
- Total amount donated
- Number of donations
- Timestamp of last donation

### Donations Map
Records each individual donation:
- Donor address
- Amount
- Timestamp
- Donation ID

### Allocations Map
Stores fund allocation records:
- Campaign/purpose description
- Amount allocated
- Allocation timestamp
- Administrator who made allocation

### Withdrawals Map
Maintains withdrawal history:
- Recipient address
- Amount withdrawn
- Purpose/reason
- Timestamp
- Administrator who authorized

## Security Features

- Owner-only administrative control
- Role-based access for fund management
- Immutable transaction records
- Balance verification on all operations
- Overflow protection on calculations

## Usage Example

```clarity
;; Donate 1000 STX to the charity
(contract-call? .charity-transparency-portal donate u1000)

;; Admin allocates 500 STX to education campaign
(contract-call? .charity-transparency-portal allocate-funds "Education Program 2025" u500)

;; Admin withdraws 500 STX to recipient
(contract-call? .charity-transparency-portal withdraw-funds 'SP... u500 "Education supplies purchase")

;; Check donor's contribution history
(contract-call? .charity-transparency-portal get-donor-info 'SP...)

;; View current balance
(contract-call? .charity-transparency-portal get-balance)
```

## Installation

```bash
clarinet new charity-transparency-portal
cd charity-transparency-portal
clarinet contract new charity-transparency-portal
clarinet check
```

## Testing

Run the contract validation:
```bash
clarinet check
```

Run test suite:
```bash
npm test
```

## Deployment

1. Verify all contracts pass validation
2. Review Clarinet.toml configuration
3. Deploy to devnet for testing
4. Deploy to testnet for staging
5. Deploy to mainnet for production

## Transparency Benefits

- **Donors**: Track exactly where contributions go
- **Charities**: Prove accountability and build trust
- **Auditors**: Verify all financial activities
- **Public**: Monitor charitable fund utilization
- **Regulators**: Ensure compliance with regulations

## License

MIT
