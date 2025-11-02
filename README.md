# 🔐 Decentralized Identity Verification Platform

A robust smart contract for managing decentralized identity verification on the Stacks blockchain. This platform enables trustless identity verification through approved verifiers with reputation tracking and credential management.

## 🌟 Features

- **Identity Registration**: Users can register their identity on-chain with a unique name
- **Verifier Management**: Contract owner can approve/remove trusted verifiers
- **Credential Types**: Support for multiple credential types with customizable durations
- **Verification System**: Approved verifiers can verify identities with specific credentials
- **Reputation Tracking**: Verifiers earn reputation scores based on verification activity
- **Revocation Support**: Ability to revoke verifications and identities
- **Expiry Management**: Time-based verification expiry using block heights

## 📋 Contract Overview

The contract consists of 222 lines and implements a complete identity verification ecosystem with the following components:

- **4 Data Maps**: identities, verifiers, verifications, credential-types
- **3 Data Variables**: total-identities, total-verifiers, total-verifications
- **7 Public Functions**: For registration, verification, and management
- **10 Read-Only Functions**: For querying data and checking statuses

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
clarinet new decentralized-identity-verification
cd decentralized-identity-verification
```

### Verify Contract

```bash
clarinet check
```

## 📖 Usage

### 1️⃣ Register an Identity

Users can register their identity with a name:

```clarity
(contract-call? .Decentralized-Identity-Verification-Platform register-identity "John Doe")
```

### 2️⃣ Add a Verifier (Owner Only)

The contract owner can approve verifiers:

```clarity
(contract-call? .Decentralized-Identity-Verification-Platform add-verifier 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### 3️⃣ Create Credential Type (Owner Only)

Define verification credential types with duration:

```clarity
(contract-call? .Decentralized-Identity-Verification-Platform add-credential-type "KYC-Level-1" u5000 u1)
```

### 4️⃣ Verify an Identity

Approved verifiers can verify identities:

```clarity
(contract-call? .Decentralized-Identity-Verification-Platform verify-identity 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM "KYC-Level-1")
```

### 5️⃣ Check Verification Status

Query if a verification is valid:

```clarity
(contract-call? .Decentralized-Identity-Verification-Platform is-verification-valid 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

### 6️⃣ Get Identity Information

Retrieve identity details:

```clarity
(contract-call? .Decentralized-Identity-Verification-Platform get-identity 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### 7️⃣ Check Verifier Reputation

View verifier reputation score:

```clarity
(contract-call? .Decentralized-Identity-Verification-Platform get-verifier-reputation 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

## 🔧 Public Functions

| Function | Description | Access |
|----------|-------------|--------|
| `register-identity` | Register a new identity with a name | Anyone |
| `add-verifier` | Approve a new verifier | Owner only |
| `remove-verifier` | Revoke verifier approval | Owner only |
| `add-credential-type` | Create a new credential type | Owner only |
| `verify-identity` | Verify an identity with credentials | Approved verifiers |
| `revoke-verification` | Revoke a verification | Owner/Verifier |
| `revoke-identity` | Revoke an entire identity | Owner only |

## 📊 Read-Only Functions

| Function | Returns | Description |
|----------|---------|-------------|
| `get-identity` | Identity details | Get identity information |
| `get-verifier` | Verifier details | Get verifier information |
| `get-verification` | Verification details | Get verification record |
| `get-credential-type` | Credential type details | Get credential configuration |
| `is-verification-valid` | bool | Check if verification is valid |
| `get-total-identities` | uint | Total registered identities |
| `get-total-verifiers` | uint | Total approved verifiers |
| `get-total-verifications` | uint | Total verifications performed |
| `is-identity-verified` | bool | Check if identity is verified |
| `get-verifier-reputation` | uint | Get verifier reputation score |

## 🔒 Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Caller is not contract owner |
| u101 | err-not-found | Resource not found |
| u102 | err-already-exists | Resource already exists |
| u103 | err-unauthorized | Caller not authorized |
| u104 | err-expired | Verification expired |
| u105 | err-invalid-verifier | Verifier not approved |
| u106 | err-not-verified | Identity not verified |
| u107 | err-already-revoked | Already revoked |

## 🏗️ Architecture

### Data Structures

**Identities**
- name: string-ascii (100)
- created-at: uint (block height)
- verified: bool
- verification-count: uint
- revoked: bool

**Verifiers**
- approved: bool
- verifications-performed: uint
- reputation-score: uint (starts at 100, +10 per verification)
- added-at: uint (block height)

**Verifications**
- verified-at: uint (block height)
- expiry: uint (block height)
- credential-type: string-ascii (50)
- revoked: bool

**Credential Types**
- active: bool
- verification-duration: uint (blocks)
- required-verifications: uint

## 🧪 Testing

Run tests with Clarinet:

```bash
clarinet test
```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is open source and available under the MIT License.

## ⚠️ Disclaimer

This smart contract is provided as-is for educational and development purposes. Always audit smart contracts before deploying to mainnet.

## 🔗 Resources

- [Clarity Language Reference](https://docs.stacks.co/clarity/overview)
- [Stacks Blockchain Documentation](https://docs.stacks.co/)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/overview)

---

Built with ❤️ using Clarity and Stacks
