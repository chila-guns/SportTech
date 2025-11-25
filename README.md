# SportTech

A Clarity smart contract protocol for registering and managing ownership claims on athletic training techniques and sports innovations on the Stacks blockchain.

## Overview

SportTech enables athletes, trainers, and sports innovators to establish verifiable ownership claims over their unique training methodologies, techniques, and sports innovations. Each claim is represented as a unique digital asset with immutable timestamps and ownership tracking.

## Features

- **Claim Registration**: Register ownership of athletic training techniques and sports innovations
- **Duplicate Prevention**: Hash-based system prevents duplicate claims
- **Ownership Transfer**: Transfer claim ownership to other principals
- **Verification System**: Contract owner can verify legitimate claims
- **User Statistics**: Track total claims per user
- **Pause Mechanism**: Contract owner can pause/unpause minting operations
- **Timestamp Recording**: Automatic block height recording for claim provenance
- **Category Organization**: Organize claims by sport or technique category

## Technical Specifications

**Blockchain**: Stacks
**Language**: Clarity v3
**Contract Version**: 1.0.0
**Epoch**: Latest

### Data Structures

**Claims Map**
- Owner principal
- Title (max 100 ASCII characters)
- Description (max 500 UTF-8 characters)
- Category (max 50 ASCII characters)
- Timestamp (block height)
- Verification status

**Storage Maps**
- `claims`: Main claim data storage
- `claim-owners`: Claim ID to owner mapping
- `user-claim-count`: User claim statistics
- `claim-hashes`: Hash-based duplicate prevention

### Error Codes

- `u100`: ERR-NOT-AUTHORIZED - Caller lacks required permissions
- `u101`: ERR-ALREADY-CLAIMED - Claim hash already exists
- `u102`: ERR-NOT-FOUND - Claim ID does not exist
- `u103`: ERR-INVALID-OWNER - Invalid ownership verification
- `u104`: ERR-TRANSFER-FAILED - Transfer operation failed

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or higher
- [Node.js](https://nodejs.org/) v18 or higher
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd SportTech
```

2. Install dependencies:
```bash
cd SportTech_contract
npm install
```

3. Verify installation:
```bash
clarinet --version
```

## Usage Examples

### Minting a Claim

```clarity
(contract-call? .SportTech mint-claim
  "High-Intensity Interval Training v2.0"
  u"A revolutionary HIIT protocol combining aerobic and anaerobic exercises with optimized rest periods for maximum endurance gains."
  "Cardio Training"
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)
```

### Transferring Claim Ownership

```clarity
(contract-call? .SportTech transfer-claim
  u1
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
)
```

### Querying Claim Details

```clarity
(contract-call? .SportTech get-claim u1)
```

### Checking User's Total Claims

```clarity
(contract-call? .SportTech get-user-claim-count 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Contract Functions Documentation

### Public Functions

#### `mint-claim`
Registers a new ownership claim for an athletic training technique or sports innovation.

**Parameters:**
- `title` (string-ascii 100): Claim title
- `description` (string-utf8 500): Detailed description
- `category` (string-ascii 50): Sport or technique category
- `claim-hash` (buff 32): Unique hash to prevent duplicates

**Returns:** `(response uint uint)` - New claim ID on success

**Requirements:**
- Contract must not be paused
- Claim hash must be unique

---

#### `transfer-claim`
Transfers claim ownership to another principal.

**Parameters:**
- `claim-id` (uint): ID of the claim to transfer
- `new-owner` (principal): Address of the new owner

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be current claim owner
- Claim must exist

---

#### `verify-claim`
Marks a claim as verified (contract owner only).

**Parameters:**
- `claim-id` (uint): ID of the claim to verify

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be contract owner
- Claim must exist

---

#### `set-contract-paused`
Pauses or unpauses minting operations (contract owner only).

**Parameters:**
- `paused` (bool): true to pause, false to unpause

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be contract owner

---

### Read-Only Functions

#### `get-claim`
Retrieves complete claim details.

**Parameters:**
- `claim-id` (uint): Claim identifier

**Returns:** `(response (optional {owner, title, description, category, timestamp, verified}) uint)`

---

#### `get-claim-owner`
Returns the owner of a specific claim.

**Parameters:**
- `claim-id` (uint): Claim identifier

**Returns:** `(response (optional {owner: principal}) uint)`

---

#### `get-user-claim-count`
Returns total number of claims owned by a user.

**Parameters:**
- `user` (principal): User address

**Returns:** `(response uint uint)`

---

#### `get-claim-id-nonce`
Returns the current claim ID counter.

**Returns:** `(response uint uint)`

---

#### `is-contract-paused`
Checks if the contract is currently paused.

**Returns:** `(response bool uint)`

---

#### `claim-exists`
Verifies if a claim ID exists.

**Parameters:**
- `claim-id` (uint): Claim identifier

**Returns:** `(response bool uint)`

---

#### `is-claim-owner`
Checks if a user owns a specific claim.

**Parameters:**
- `claim-id` (uint): Claim identifier
- `user` (principal): User address to check

**Returns:** `(response bool uint)`

---

#### `get-contract-owner`
Returns the contract owner's principal.

**Returns:** `(response principal uint)`

---

## Testing

Run the test suite:

```bash
npm test
```

Run tests with coverage and cost analysis:

```bash
npm run test:report
```

Run tests in watch mode:

```bash
npm run test:watch
```

## Deployment Guide

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Review security checklist (see Security Notes section)

3. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

4. Verify contract on Stacks Explorer

### Post-Deployment

- Record contract address for integration
- Test all public functions on deployed contract
- Monitor initial transactions for issues
- Document deployment transaction ID

## Security Notes

### Contract Security

- **Immutable Owner**: Contract owner is set to `tx-sender` at deployment and cannot be changed
- **Duplicate Prevention**: Claims are protected by hash-based uniqueness verification
- **Ownership Verification**: All transfers require caller to be current owner
- **Pause Mechanism**: Emergency pause functionality for unexpected issues
- **No Fund Handling**: Contract does not accept or manage STX/tokens

### Best Practices

1. **Claim Hashing**: Generate secure, unique hashes for each claim using SHA-256 or similar
2. **Data Validation**: Validate input data before calling contract functions
3. **Owner Key Security**: Protect contract owner private keys with hardware wallets
4. **Verification Process**: Establish clear verification criteria before using `verify-claim`
5. **Transfer Confirmation**: Always verify recipient address before transferring claims

### Known Limitations

- Claim data (title, description, category) cannot be modified after creation
- No built-in dispute resolution mechanism
- Verification is centralized to contract owner
- No automatic royalty or licensing features
- Maximum storage limits: title (100 chars), description (500 chars), category (50 chars)

### Audit Status

This contract has not undergone a formal security audit. Use at your own risk in production environments.

## Development

### Project Structure

```
SportTech/
├── SportTech_contract/
│   ├── contracts/
│   │   └── SportTech.clar        # Main contract
│   ├── settings/
│   │   ├── Devnet.toml
│   │   ├── Testnet.toml
│   │   └── Mainnet.toml
│   ├── tests/                     # Test files
│   ├── Clarinet.toml              # Clarinet configuration
│   └── package.json               # Node dependencies
└── README.md
```

### Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

ISC

## Support

For questions, issues, or contributions, please open an issue in the repository.

---

**Disclaimer**: This smart contract is provided as-is. Users should conduct their own security review and testing before deploying to mainnet or using in production environments.
