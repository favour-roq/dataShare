# dataShare Smart Contract

## Overview
A Clarity smart contract for managing ownership tokens for scientific datasets on the Stacks blockchain. This contract enables researchers to mint data derivatives and govern collaboration access rights on-chain.

## Key Features

### 1. Dataset Ownership NFTs
- **SIP-009 Compliant**: Implements the NFT standard with custom trait definition
- **Unique Token IDs**: Each dataset gets a unique NFT token
- **Metadata Storage**: Stores dataset name, description, IPFS hash, creator, and timestamp
- **Transfer Support**: Datasets can be transferred between principals

### 2. Derivative Dataset Management
- **Parent-Child Tracking**: Derivatives are linked to their parent datasets
- **Permission-Based Minting**: Only authorized researchers can create derivatives
- **Derivative Lists**: Track all derivatives created from a parent dataset (max 100)
- **Automatic Lineage**: Maintains complete dataset lineage on-chain

### 3. Access Rights Management
- **Granular Permissions**: Separate read and derive access controls
- **Owner Control**: Dataset creators can grant/revoke access
- **Timestamped Grants**: All access grants are timestamped for auditing
- **Flexible Authorization**: Supports various collaboration models

### 4. Governance System
- **Collaboration Proposals**: Create proposals for dataset access
- **On-chain Voting**: Dataset owners can vote on access proposals
- **Automatic Execution**: Approved proposals automatically grant access
- **Transparent Process**: All governance actions are recorded on-chain

## Public Functions

### Dataset Management
- `mint-dataset(name, description, data-hash)` - Create a new dataset NFT
- `mint-derivative(parent-id, name, description, data-hash)` - Create a derivative dataset
- `transfer(token-id, sender, recipient)` - Transfer dataset ownership

### Access Control
- `grant-access(dataset-id, researcher, can-read, can-derive)` - Grant access rights
- `revoke-access(dataset-id, researcher)` - Revoke access rights

### Governance
- `create-collaboration-proposal(dataset-id, researcher, access-level)` - Create access proposal
- `vote-on-proposal(proposal-id, vote-for)` - Vote on a proposal
- `execute-proposal(proposal-id)` - Execute approved proposal

## Read-Only Functions
- `get-dataset-info(token-id)` - Get dataset metadata
- `get-derivatives(parent-id)` - Get all derivatives of a dataset
- `has-read-access(dataset-id, researcher)` - Check read access
- `has-derive-access(dataset-id, researcher)` - Check derive access
- `get-access-rights(dataset-id, researcher)` - Get all access rights
- `get-proposal(proposal-id)` - Get proposal details
- `get-total-datasets()` - Get total number of datasets

## Error Codes
- `u100`: Owner-only operation
- `u101`: Not token owner
- `u102`: Token not found
- `u103`: Not authorized
- `u104`: Already exists
- `u105`: Invalid parent
- `u106`: Access denied

## Data Structures

### Dataset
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

### Access Rights
```clarity
{
    can-read: bool,
    can-derive: bool,
    granted-by: principal,
    granted-at: uint
}
```

### Collaboration Proposal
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

## Compilation Status
✅ Contract compiles successfully with Clarinet
⚠️ Static analysis warnings present (common for user input validation)

## Next Steps
1. Write unit tests using Clarinet JS SDK
2. Test all functions with various scenarios
3. Deploy to testnet for integration testing
4. Consider additional features like royalty mechanisms or dataset versioning
