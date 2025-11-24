# paperProof

A blockchain-based academic paper registration system for intellectual property protection on the Stacks blockchain. paperProof provides immutable timestamping for academic papers, establishing verifiable proof of authorship and publication date to mitigate plagiarism and enforce prior art claims.

## Overview

paperProof allows researchers and academics to register cryptographic hashes of their papers on the Stacks blockchain, creating a permanent, tamper-proof record of intellectual property. By leveraging blockchain technology, paperProof ensures that paper registrations cannot be altered or backdated, providing credible evidence for authorship disputes and prior art claims.

## Features

- **Immutable Registration**: Register paper hashes on-chain with blockchain-anchored timestamps
- **Plagiarism Prevention**: Establish verifiable proof of publication date to protect against plagiarism
- **Prior Art Claims**: Enable researchers to prove their work predates similar publications
- **Author Verification**: Cryptographically link papers to author principals on the Stacks blockchain
- **Multi-Paper Support**: Authors can register unlimited papers with indexed tracking
- **Priority Comparison**: Built-in function to determine which of two papers was registered first
- **Decentralized Storage**: No central authority controls paper registrations
- **SHA-256 Hashing**: Industry-standard cryptographic hashing for content integrity

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 3
- **Hash Algorithm**: SHA-256 (32-byte buffer)
- **Title Length**: Maximum 256 ASCII characters
- **Contract Version**: 1.0.0

### Data Structures

The contract maintains three primary data maps:

1. **papers**: Maps paper hashes to registration details (author, title, timestamp, block height)
2. **author-papers**: Maps author principals and indices to paper hashes for enumeration
3. **author-paper-count**: Tracks the total number of papers registered per author

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment and interaction

### Setup

1. Clone the repository:
```bash
git clone https://github.com/yourusername/paperProof.git
cd paperProof
```

2. Navigate to the contract directory:
```bash
cd paperProof_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run Clarinet console for local testing:
```bash
clarinet console
```

## Usage Examples

### Registering a Paper

To register a paper, you need to:
1. Generate a SHA-256 hash of your paper content
2. Call the `register-paper` function with the hash and title

```clarity
;; Example: Register a paper
(contract-call? .paperProof register-paper
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
  "Quantum Computing Applications in Cryptography")
```

#### Generating Paper Hash (Off-chain)

```bash
# Generate SHA-256 hash of a paper file
sha256sum paper.pdf
```

```javascript
// JavaScript example
const crypto = require('crypto');
const fs = require('fs');

const fileBuffer = fs.readFileSync('paper.pdf');
const hash = crypto.createHash('sha256').update(fileBuffer).digest('hex');
console.log('Paper hash:', hash);
```

### Verifying a Paper

Check if a paper is registered and retrieve its details:

```clarity
;; Verify paper registration
(contract-call? .paperProof verify-paper
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)

;; Check if paper is registered (read-only)
(contract-call? .paperProof is-paper-registered
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
```

### Retrieving Author Information

```clarity
;; Get paper author
(contract-call? .paperProof get-paper-author
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)

;; Get total papers by author
(contract-call? .paperProof get-author-paper-count
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Get specific paper by author and index
(contract-call? .paperProof get-author-paper-by-index
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 u0)
```

### Comparing Registration Priority

Determine which paper was registered first:

```clarity
;; Compare two papers
(contract-call? .paperProof compare-registration-priority
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
  0xabcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890)
;; Returns: (some true) if first hash registered before second
;;          (some false) if second hash registered before first
;;          none if either hash not found
```

## Contract Functions Documentation

### Public Functions

#### register-paper

Registers a new academic paper on the blockchain.

**Parameters:**
- `paper-hash` (buff 32): SHA-256 hash of the paper content
- `title` (string-ascii 256): Title of the paper

**Returns:**
- `(ok uint)`: Paper index in author's collection on success
- `(err u100)`: Paper hash already registered
- `(err u103)`: Invalid hash provided

**Example:**
```clarity
(register-paper 0x<hash> "Paper Title")
```

#### verify-paper

Verifies if a paper is registered and returns its details.

**Parameters:**
- `paper-hash` (buff 32): SHA-256 hash to verify

**Returns:**
- `(ok (optional {...}))`: Paper details if found, none otherwise

### Read-Only Functions

#### get-paper-details

Retrieves complete details of a registered paper.

**Parameters:**
- `paper-hash` (buff 32): SHA-256 hash of the paper

**Returns:**
- `(optional {...})`: Tuple containing author, title, timestamp, and block-height

#### is-paper-registered

Checks if a paper hash is registered in the system.

**Parameters:**
- `paper-hash` (buff 32): SHA-256 hash to check

**Returns:**
- `bool`: true if registered, false otherwise

#### get-paper-author

Returns the principal address of the paper's author.

**Parameters:**
- `paper-hash` (buff 32): SHA-256 hash of the paper

**Returns:**
- `(optional principal)`: Author's address if found

#### get-paper-timestamp

Returns the block height when the paper was registered.

**Parameters:**
- `paper-hash` (buff 32): SHA-256 hash of the paper

**Returns:**
- `(optional uint)`: Registration block height

#### get-total-papers

Returns the total number of papers registered in the system.

**Returns:**
- `uint`: Total paper count

#### get-author-paper-count

Returns the number of papers registered by a specific author.

**Parameters:**
- `author` (principal): Author's principal address

**Returns:**
- `uint`: Number of papers registered by this author

#### get-author-paper-by-index

Retrieves a specific paper hash from an author's collection.

**Parameters:**
- `author` (principal): Author's principal address
- `paper-index` (uint): Index in author's paper list (0-based)

**Returns:**
- `(optional (buff 32))`: Paper hash if found

#### compare-registration-priority

Compares registration timestamps of two papers.

**Parameters:**
- `hash1` (buff 32): First paper hash
- `hash2` (buff 32): Second paper hash

**Returns:**
- `(some true)`: hash1 registered before hash2
- `(some false)`: hash2 registered before hash1
- `none`: One or both hashes not found

#### get-contract-info

Returns contract metadata and statistics.

**Returns:**
- Tuple containing contract owner and total papers count

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`:
```toml
[network]
name = "testnet"
node_rpc_address = "https://api.testnet.hiro.so"
```

2. Check the contract:
```bash
clarinet check
```

3. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Review and configure mainnet settings in `settings/Mainnet.toml`

2. Thoroughly test all contract functions on testnet

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify deployment:
```bash
clarinet contracts check-deployed --mainnet
```

### Post-Deployment

After deployment, note the contract address for integration:
```
<deployer-address>.paperProof
```

## Security Notes

### Hash Integrity

- Papers are identified by SHA-256 hashes. Ensure the entire paper content is hashed, not just metadata.
- Even minor changes to paper content will produce a completely different hash.
- Store the original paper securely off-chain; the blockchain only stores the hash.

### Registration Immutability

- Paper registrations cannot be modified or deleted once created.
- The contract does not include an update or delete function by design.
- Verify paper details carefully before registration.

### Author Principal Binding

- Papers are permanently bound to the transaction sender's principal address.
- Ensure you're using the correct wallet/account when registering papers.
- There is no mechanism to transfer paper ownership.

### Duplicate Prevention

- The contract prevents duplicate hash registration (error u100).
- Multiple papers with identical content cannot be registered separately.
- Each unique paper hash can only be registered once, regardless of author.

### Access Control

- No privileged functions exist; the contract-owner constant is informational only.
- All users have equal ability to register papers.
- No censorship or administrative override capabilities.

### Best Practices

1. **Hash Verification**: Always verify your hash matches the paper content before registration.
2. **Backup**: Maintain secure off-chain backups of both papers and their hashes.
3. **Title Accuracy**: Use descriptive titles; they're stored immutably with the registration.
4. **Timestamp Trust**: Registration timestamp is set to the Stacks block height, which cannot be manipulated.
5. **Gas Costs**: Consider transaction fees when registering papers on mainnet.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-already-registered | Paper hash already exists in the registry |
| u101 | err-not-found | Paper hash not found (currently unused) |
| u102 | err-unauthorized | Unauthorized access attempt (currently unused) |
| u103 | err-invalid-hash | Invalid or empty hash provided |

## Integration Examples

### Web Application Integration

```javascript
// Using @stacks/transactions
import { makeContractCall, bufferCV, stringAsciiCV } from '@stacks/transactions';
import { StacksTestnet } from '@stacks/network';

async function registerPaper(paperHash, title, senderKey) {
  const network = new StacksTestnet();

  const txOptions = {
    contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
    contractName: 'paperProof',
    functionName: 'register-paper',
    functionArgs: [
      bufferCV(Buffer.from(paperHash, 'hex')),
      stringAsciiCV(title)
    ],
    senderKey: senderKey,
    network: network,
  };

  const transaction = await makeContractCall(txOptions);
  return transaction;
}
```

### Command Line Interface

```bash
# Using Clarinet for local testing
clarinet console

# In the console:
(contract-call? .paperProof register-paper
  0x<your-hash>
  "Your Paper Title")
```

## Use Cases

1. **Academic Publishing**: Register preprints before journal submission to establish priority.
2. **Patent Prior Art**: Create verifiable evidence of invention dates for patent applications.
3. **Thesis Protection**: Graduate students can register dissertations before formal defense.
4. **Research Collaboration**: Multi-author papers can be registered by any collaborator.
5. **Conference Submissions**: Establish submission dates for conference papers.
6. **Code Research**: Register research code and algorithms before publication.

## Limitations

- Only stores paper hashes, not actual paper content
- Requires off-chain hash generation and paper storage
- No built-in access control for viewing registrations (all public)
- Cannot update or delete registrations after creation
- Title limited to 256 ASCII characters
- No support for co-author registration (single principal per registration)

## Future Enhancements

Potential improvements for future versions:

- Multi-author support with co-author signatures
- Paper metadata fields (abstract, keywords, DOI)
- Registration fees to prevent spam
- IPFS integration for decentralized paper storage
- Citation tracking between registered papers
- Author reputation/citation count system

## Contributing

Contributions are welcome! Please ensure all changes:

1. Pass Clarinet check and test suites
2. Maintain backward compatibility
3. Include appropriate documentation
4. Follow Clarity best practices

## License

This project is released under the MIT License. See LICENSE file for details.

## Support

For questions, issues, or feature requests, please open an issue on GitHub or contact the maintainers.

## Acknowledgments

Built with Clarity on the Stacks blockchain, leveraging Bitcoin's security for academic integrity.
