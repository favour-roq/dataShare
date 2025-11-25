# dataShare

A Clarity smart contract for managing ownership tokens for scientific datasets on the Stacks blockchain, enabling researchers to mint data derivatives and govern collaboration access rights on-chain.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions Documentation](#contract-functions-documentation)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [Development](#development)
- [License](#license)

## Overview

The dataShare smart contract provides a decentralized solution for managing scientific dataset ownership and collaboration. By leveraging blockchain technology, researchers can:

- Establish verifiable ownership of datasets through NFTs
- Create and track derivative datasets with clear lineage
- Manage fine-grained access permissions for collaborators
- Utilize on-chain governance for collaborative research decisions

This contract implements the SIP-009 NFT standard and provides specialized functionality for academic and research data management.

## Features

### Dataset Ownership NFTs

- **SIP-009 Compliant**: Full implementation of the Stacks NFT standard
- **Unique Token IDs**: Each dataset receives a unique, immutable token identifier
- **Comprehensive Metadata**: Stores dataset name, description, IPFS/data hash, creator information, and timestamps
- **Transferable Ownership**: Dataset NFTs can be transferred between principals while maintaining complete provenance

### Derivative Dataset Management

- **Parent-Child Relationship Tracking**: Maintains clear lineage between original datasets and derivatives
- **Permission-Based Minting**: Only authorized researchers with derive access can create derivative datasets
- **Derivative Lists**: Automatically tracks up to 100 derivatives per parent dataset
- **Immutable Lineage**: Complete dataset genealogy recorded permanently on-chain

### Access Rights Management

- **Granular Permissions**: Separate controls for read access and derivative creation rights
- **Owner-Controlled Authorization**: Dataset creators maintain full control over access grants
- **Timestamped Grants**: All access permissions include block height timestamps for auditing
- **Revocable Access**: Dataset owners can revoke previously granted permissions

### On-Chain Governance

- **Collaboration Proposals**: Submit formal proposals for dataset access requests
- **Voting Mechanism**: Dataset stakeholders can vote on collaboration proposals
- **Automated Execution**: Approved proposals automatically grant specified access rights
- **Transparent Process**: All governance actions and voting records are permanently stored on-chain

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks
- **Language**: Clarity
- **Standard**: SIP-009 (NFT)

### Contract Version
- **Version**: 1.0.0
- **Contract Name**: dataShare

### Data Structures

#### Dataset Metadata
```clarity
{
    creator: principal,
    name: (string-ascii 64),
    description: (string-utf8 256),
    data-hash: (buff 32),
    created-at: uint,
    is-derivative: bool,
    parent-id: (optional uint)
}
```

#### Access Rights
```clarity
{
    can-read: bool,
    can-derive: bool,
    granted-by: principal,
    granted-at: uint
}
```

#### Collaboration Proposal
```clarity
{
    dataset-id: uint,
    proposer: principal,
    researcher: principal,
    access-level: (string-ascii 20),
    status: (string-ascii 20),
    votes-for: uint,
    votes-against: uint
}
```

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-token-owner | Caller is not the token owner |
| u102 | err-token-not-found | Specified token does not exist |
| u103 | err-not-authorized | Caller lacks required authorization |
| u104 | err-already-exists | Resource already exists |
| u105 | err-invalid-parent | Invalid parent dataset specified |
| u106 | err-access-denied | Access permission denied |

### Constraints

- Maximum dataset name length: 64 ASCII characters
- Maximum dataset description length: 256 UTF-8 characters
- Data hash size: 32 bytes (256 bits)
- Maximum derivatives per dataset: 100
- Access level string length: 20 ASCII characters
- Proposal status string length: 20 ASCII characters

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (v2.0.0 or higher)
- [Node.js](https://nodejs.org/) (v18.0.0 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup Steps

1. Clone the repository:
```bash
git clone <repository-url>
cd dataShare
```

2. Install Clarinet (if not already installed):
```bash
# macOS/Linux
curl -L https://github.com/hirosystems/clarinet/releases/latest/download/clarinet-linux-x64.tar.gz | tar xz
sudo mv clarinet /usr/local/bin/

# Or via Homebrew (macOS)
brew install clarinet
```

3. Install Node.js dependencies:
```bash
cd dataShare_contract
npm install
```

4. Verify installation:
```bash
clarinet --version
npm test
```

## Usage Examples

### Minting a New Dataset

Create an original dataset NFT with metadata:

```clarity
;; Mint a new dataset
(contract-call? .dataShare mint-dataset
    "Genomic Study 2024"
    u"Complete genomic sequence data from longitudinal study"
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)
;; Returns: (ok u1) - token-id of the new dataset
```

### Creating a Derivative Dataset

Mint a derivative from an existing dataset (requires derive permission):

```clarity
;; Create a derivative dataset from parent token-id 1
(contract-call? .dataShare mint-derivative
    u1  ;; parent-id
    "Filtered Genomic Data"
    u"Subset of original data with quality filters applied"
    0xabcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890
)
;; Returns: (ok u2) - token-id of the derivative dataset
```

### Granting Access Rights

Dataset owners can grant read or derive permissions:

```clarity
;; Grant read and derive access to a collaborator
(contract-call? .dataShare grant-access
    u1  ;; dataset-id
    'ST1RESEARCHER123...  ;; researcher principal
    true  ;; can-read
    true  ;; can-derive
)
;; Returns: (ok true)
```

### Revoking Access

Remove previously granted permissions:

```clarity
;; Revoke all access rights
(contract-call? .dataShare revoke-access
    u1  ;; dataset-id
    'ST1RESEARCHER123...  ;; researcher principal
)
;; Returns: (ok true)
```

### Creating a Collaboration Proposal

Submit a proposal for dataset access:

```clarity
;; Create a proposal for full access
(contract-call? .dataShare create-collaboration-proposal
    u1  ;; dataset-id
    'ST1RESEARCHER456...  ;; researcher principal
    "full"  ;; access-level: "full" or "read-only"
)
;; Returns: (ok u1) - proposal-id
```

### Voting on Proposals

Dataset owners can vote on pending proposals:

```clarity
;; Vote in favor of a proposal
(contract-call? .dataShare vote-on-proposal
    u1  ;; proposal-id
    true  ;; vote-for (true = yes, false = no)
)
;; Returns: (ok true)
```

### Executing Approved Proposals

Execute a proposal that has more votes for than against:

```clarity
;; Execute approved proposal
(contract-call? .dataShare execute-proposal
    u1  ;; proposal-id
)
;; Returns: (ok true)
```

### Querying Dataset Information

Retrieve dataset metadata:

```clarity
;; Get dataset information
(contract-call? .dataShare get-dataset-info u1)
;; Returns: (some {creator: ..., name: ..., description: ..., ...})

;; Check if user has derive access
(contract-call? .dataShare has-derive-access u1 'ST1RESEARCHER123...)
;; Returns: true or false

;; Get all derivatives of a dataset
(contract-call? .dataShare get-derivatives u1)
;; Returns: (list u2 u3 u4) - list of derivative token-ids
```

## Contract Functions Documentation

### Public Functions

#### mint-dataset
```clarity
(define-public (mint-dataset
    (name (string-ascii 64))
    (description (string-utf8 256))
    (data-hash (buff 32)))
    (response uint uint))
```
Creates a new original dataset NFT.

**Parameters:**
- `name`: Dataset name (max 64 ASCII characters)
- `description`: Dataset description (max 256 UTF-8 characters)
- `data-hash`: 32-byte hash of dataset (e.g., IPFS CID)

**Returns:** `(ok token-id)` on success, error code on failure

**Authorization:** Any principal can call

---

#### mint-derivative
```clarity
(define-public (mint-derivative
    (parent-id uint)
    (name (string-ascii 64))
    (description (string-utf8 256))
    (data-hash (buff 32)))
    (response uint uint))
```
Creates a derivative dataset from an existing parent dataset.

**Parameters:**
- `parent-id`: Token ID of the parent dataset
- `name`: Derivative dataset name
- `description`: Derivative dataset description
- `data-hash`: 32-byte hash of derivative data

**Returns:** `(ok token-id)` on success

**Authorization:** Requires derive permission on parent dataset

**Errors:**
- `err-invalid-parent`: Parent dataset does not exist
- `err-access-denied`: Caller lacks derive permission

---

#### transfer
```clarity
(define-public (transfer
    (token-id uint)
    (sender principal)
    (recipient principal))
    (response bool uint))
```
Transfers dataset ownership from sender to recipient (SIP-009 compliant).

**Parameters:**
- `token-id`: Dataset token ID
- `sender`: Current owner principal
- `recipient`: New owner principal

**Returns:** `(ok true)` on success

**Authorization:** Must be called by the sender

**Errors:**
- `err-not-token-owner`: Sender is not the token owner
- `err-not-authorized`: Caller is not the sender

---

#### grant-access
```clarity
(define-public (grant-access
    (dataset-id uint)
    (researcher principal)
    (can-read bool)
    (can-derive bool))
    (response bool uint))
```
Grants access rights to a researcher for a specific dataset.

**Parameters:**
- `dataset-id`: Target dataset token ID
- `researcher`: Principal to grant access to
- `can-read`: Whether researcher can read the dataset
- `can-derive`: Whether researcher can create derivatives

**Returns:** `(ok true)` on success

**Authorization:** Must be called by dataset creator/owner

**Errors:**
- `err-token-not-found`: Dataset does not exist
- `err-not-token-owner`: Caller is not the dataset owner

---

#### revoke-access
```clarity
(define-public (revoke-access
    (dataset-id uint)
    (researcher principal))
    (response bool uint))
```
Revokes all access rights from a researcher.

**Parameters:**
- `dataset-id`: Target dataset token ID
- `researcher`: Principal to revoke access from

**Returns:** `(ok true)` on success

**Authorization:** Must be called by dataset creator/owner

---

#### create-collaboration-proposal
```clarity
(define-public (create-collaboration-proposal
    (dataset-id uint)
    (researcher principal)
    (access-level (string-ascii 20)))
    (response uint uint))
```
Creates a governance proposal for granting dataset access.

**Parameters:**
- `dataset-id`: Target dataset token ID
- `researcher`: Principal requesting access
- `access-level`: Access type ("full" or "read-only")

**Returns:** `(ok proposal-id)` on success

**Authorization:** Any principal can create proposals

**Errors:**
- `err-token-not-found`: Dataset does not exist

---

#### vote-on-proposal
```clarity
(define-public (vote-on-proposal
    (proposal-id uint)
    (vote-for bool))
    (response bool uint))
```
Casts a vote on a pending collaboration proposal.

**Parameters:**
- `proposal-id`: Proposal to vote on
- `vote-for`: true for approval, false for rejection

**Returns:** `(ok true)` on success

**Authorization:** Dataset owner only (current implementation)

**Errors:**
- `err-token-not-found`: Proposal does not exist
- `err-not-authorized`: Caller is not authorized to vote
- `err-already-exists`: Caller has already voted

---

#### execute-proposal
```clarity
(define-public (execute-proposal
    (proposal-id uint))
    (response bool uint))
```
Executes an approved proposal and grants the specified access rights.

**Parameters:**
- `proposal-id`: Proposal to execute

**Returns:** `(ok true)` on success

**Authorization:** Any principal can execute approved proposals

**Errors:**
- `err-token-not-found`: Proposal does not exist
- `err-not-authorized`: Proposal is not pending or lacks votes

---

### Read-Only Functions

#### get-dataset-info
```clarity
(define-read-only (get-dataset-info (token-id uint))
    (optional {dataset-metadata}))
```
Retrieves complete metadata for a dataset.

**Returns:** Dataset metadata or `none` if not found

---

#### get-derivatives
```clarity
(define-read-only (get-derivatives (parent-id uint))
    (list 100 uint))
```
Returns list of all derivative token IDs for a parent dataset.

**Returns:** List of derivative token IDs (empty list if none)

---

#### has-read-access
```clarity
(define-read-only (has-read-access
    (dataset-id uint)
    (researcher principal))
    bool)
```
Checks if a researcher has read access to a dataset.

**Returns:** `true` if access granted or researcher is creator, `false` otherwise

---

#### has-derive-access
```clarity
(define-read-only (has-derive-access
    (dataset-id uint)
    (researcher principal))
    bool)
```
Checks if a researcher has permission to create derivatives.

**Returns:** `true` if access granted or researcher is creator, `false` otherwise

---

#### get-access-rights
```clarity
(define-read-only (get-access-rights
    (dataset-id uint)
    (researcher principal))
    (optional {access-rights}))
```
Retrieves all access rights for a researcher on a dataset.

**Returns:** Access rights metadata or `none` if no rights granted

---

#### get-proposal
```clarity
(define-read-only (get-proposal (proposal-id uint))
    (optional {proposal-metadata}))
```
Retrieves collaboration proposal details.

**Returns:** Proposal metadata or `none` if not found

---

#### get-total-datasets
```clarity
(define-read-only (get-total-datasets)
    (response uint uint))
```
Returns the total number of datasets created.

**Returns:** `(ok total-count)`

---

#### get-last-token-id
```clarity
(define-read-only (get-last-token-id)
    (response uint uint))
```
Returns the most recently minted token ID (SIP-009).

**Returns:** `(ok last-token-id)`

---

#### get-token-uri
```clarity
(define-read-only (get-token-uri (token-id uint))
    (response (optional (string-ascii 256)) uint))
```
Returns the metadata URI for a token (SIP-009).

**Returns:** `(ok (some "ipfs://dataset/{token-id}"))`

---

#### get-owner
```clarity
(define-read-only (get-owner (token-id uint))
    (response (optional principal) uint))
```
Returns the owner principal of a dataset token (SIP-009).

**Returns:** `(ok (some owner-principal))` or `(ok none)` if not found

---

## Deployment Guide

### Local Development Deployment

1. Initialize Clarinet project:
```bash
cd dataShare_contract
clarinet integrate
```

2. Run tests:
```bash
npm test
```

3. Start local development environment:
```bash
clarinet console
```

4. Deploy contract in console:
```clarity
::deploy_contract dataShare ./contracts/dataShare.clar
```

### Testnet Deployment

1. Configure Clarinet.toml with testnet settings:
```toml
[network]
name = "testnet"
```

2. Create deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

4. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Audit contract code thoroughly
2. Complete comprehensive testing on testnet
3. Configure mainnet deployment:
```toml
[network]
name = "mainnet"
```

4. Generate mainnet deployment plan:
```bash
clarinet deployments generate --mainnet
```

5. Review and apply deployment:
```bash
clarinet deployments apply --mainnet
```

### Post-Deployment Verification

1. Verify contract deployment:
```bash
clarinet deployments check --mainnet
```

2. Test basic functions:
```clarity
;; Check contract is deployed
(contract-call? .dataShare get-total-datasets)
```

3. Monitor contract on [Stacks Explorer](https://explorer.stacks.co/)

## Security Notes

### Access Control

- **Owner Restrictions**: Only dataset creators can grant or revoke access rights
- **Permission Checks**: All derivative minting operations verify caller permissions
- **Transfer Authorization**: Token transfers require explicit sender authorization

### Known Limitations

1. **Derivative Limit**: Maximum of 100 derivatives per parent dataset due to list constraints
2. **Vote Centralization**: Current voting mechanism only allows dataset owners to vote; future versions should implement multi-stakeholder voting
3. **Proposal Execution**: Any principal can execute approved proposals; consider adding time locks or additional authorization
4. **Access Level Validation**: Access level strings are not validated; implement enum-like validation in future versions

### Best Practices

1. **Data Hash Verification**: Always verify data-hash matches actual dataset content before minting
2. **IPFS Integration**: Store actual dataset files on IPFS or similar decentralized storage; only store hashes on-chain
3. **Access Auditing**: Regularly review granted access rights using `get-access-rights`
4. **Proposal Review**: Carefully review all proposals before voting to prevent unauthorized access
5. **Metadata Accuracy**: Ensure dataset names and descriptions are accurate and meaningful

### Potential Vulnerabilities

1. **String Validation**: Access level and status strings are not strictly validated; malicious or incorrect values could cause confusion
2. **Vote Manipulation**: Single-voter model (owner only) could be exploited; implement multi-sig or DAO governance for production
3. **Denial of Service**: Creating maximum derivatives (100) could prevent legitimate derivatives; consider implementing quotas or removal mechanisms
4. **Front-Running**: On-chain votes and proposals are visible before execution; consider commit-reveal schemes for sensitive governance

### Recommended Security Measures

1. **Code Audits**: Conduct professional security audits before mainnet deployment
2. **Access Monitoring**: Implement off-chain monitoring for unusual access patterns
3. **Upgrade Path**: Consider implementing contract upgrade mechanisms for security patches
4. **Documentation**: Maintain clear documentation of all access grants and governance decisions
5. **Testing**: Comprehensive test coverage including edge cases and attack scenarios

### Emergency Procedures

1. **Access Revocation**: Dataset owners can immediately revoke access using `revoke-access`
2. **Transfer Control**: Owners can transfer datasets to secure addresses if compromise suspected
3. **Proposal Management**: Monitor pending proposals and vote promptly to prevent unauthorized access

## Development

### Running Tests

```bash
cd dataShare_contract
npm test
```

### Test Coverage

```bash
npm run test:report
```

### Watch Mode

```bash
npm run test:watch
```

### Project Structure

```
dataShare/
├── dataShare_contract/
│   ├── contracts/
│   │   └── dataShare.clar          # Main smart contract
│   ├── tests/
│   │   └── dataShare.test.ts       # Test files
│   ├── package.json                # Node dependencies
│   ├── tsconfig.json               # TypeScript configuration
│   └── Clarinet.toml               # Clarinet configuration
└── README.md                       # This file
```

### Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with clear description

### Testing Framework

- **Clarinet SDK**: v3.6.0 or higher
- **Vitest**: v3.2.4 or higher
- **Environment**: vitest-environment-clarinet v2.3.0

## License

ISC

## Contact

For questions, issues, or contributions, please open an issue in the repository.

## Acknowledgments

Built using the Stacks blockchain and Clarity smart contract language. Implements the SIP-009 NFT standard for dataset ownership tokens.
