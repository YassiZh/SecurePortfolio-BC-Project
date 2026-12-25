# SecurePortfolio — Blockchain-Based Secure Candidate Portfolio

**SecurePortfolio** est une application décentralisée (DApp) destinée à la gestion, au stockage et au partage sécurisé des dossiers de candidature. Le projet exploite la technologie Blockchain, le chiffrement cryptographique et le stockage décentralisé IPFS afin de garantir la confidentialité, l'intégrité et le contrôle d'accès aux documents.

Développé dans le cadre de l'atelier Blockchain à l'**ENIAD**.

\<p align="center">
&#x20; \<strong>Solidity · Hardhat · zkSync Era · Ethers.js · IPFS · Pinata · AES-256-GCM\</strong>
\</p>

---

## Table of Contents

- [Project Overview](#project-overview)
- [Key Features](#key-features)
- [Architecture and Workflow](#architecture-and-workflow)
- [Technology Stack](#technology-stack)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Installation and Configuration](#installation-and-configuration)
- [Smart Contract Deployment](#smart-contract-deployment)
- [Document Security Workflow](#document-security-workflow)
- [Frontend](#frontend)
- [Testing and Verification](#testing-and-verification)
- [Security Considerations](#security-considerations)
- [Future Improvements](#future-improvements)
- [Author](#author)

---

## Project Overview

Traditional candidate portfolio management systems often rely on centralized storage and limited access-control mechanisms.

SecurePortfolio proposes a decentralized approach in which candidates retain control over their documents and decide which recruiters can access their portfolios.

The platform combines:

- **Blockchain:** Records portfolio metadata and manages recruiter permissions.
- **AES-256-GCM:** Encrypts candidate documents before external storage.
- **IPFS / Pinata:** Provides decentralized storage for encrypted archives.
- **Keccak-256:** Ensures document integrity through cryptographic hashing.
- **Smart Contracts:** Manage portfolio registration, authorization, revocation, and verification.

**Core principle:** Documents remain encrypted outside the blockchain. The blockchain stores metadata and access-control information, not the candidate's private AES key.

## Key Features

### Candidate Management

- Organize candidate information and supporting documents.
- Package portfolio documents into a ZIP archive.
- Encrypt the archive before uploading it.
- Register the portfolio on the blockchain.
- Authorize or revoke recruiter access.

### Recruiter Access Control

- Request access to a candidate's portfolio.
- Verify whether authorization has been granted.
- Retrieve portfolio metadata and encrypted content information.
- Verify document integrity before decryption.

### Cryptographic Security

- AES-256-GCM authenticated encryption.
- Keccak-256 integrity verification.
- Secure AES key sharing through a wrapping mechanism.
- Separate-channel transmission of the shared secret.

### Blockchain Integration

- Decentralized portfolio registration.
- Smart-contract-based authorization.
- Access revocation.
- Portfolio version and metadata management.

## Architecture and Workflow

The platform follows this security workflow:

```mermaid
flowchart TD
    A["Candidate Documents (PDF + JSON)"] --> B["ZIP Packaging"]
    B --> C["AES-256-GCM Encryption"]
    C --> D["Encrypted Archive"]
    D --> E["IPFS / Pinata"]
    D --> F["Keccak-256 Hash"]
    E --> G["IPFS CID"]
    F --> H["Smart Contract"]
    G --> H
    H --> I["Recruiter Authorization"]
    I --> J["Access Verification"]
    J --> K["Integrity Verification"]
    K --> L["AES Decryption"]
    L --> M["Original Documents"]
```

### Data Storage Model

| Component  | Stored information                                  |
| ---------- | --------------------------------------------------- |
| Blockchain | IPFS CID, document hash, versions and permissions   |
| IPFS       | Encrypted candidate dossier                         |
| Candidate  | Private AES key and original documents              |
| Recruiter  | Shared decryption key after authorized transmission |

**Important:** Blockchain data is public. The smart contract does not make IPFS content private by itself. Confidentiality depends on encryption and secure key management.

## Technology Stack

| Technology         | Purpose                       |
| ------------------ | ----------------------------- |
| Solidity 0.8.x     | Smart contract development    |
| Hardhat            | Compilation and deployment    |
| zkSync Era Sepolia | Blockchain test network       |
| Ethers.js          | Blockchain interaction        |
| IPFS               | Decentralized file storage    |
| Pinata             | IPFS upload and management    |
| AES-256-GCM        | Document encryption           |
| Keccak-256         | Integrity verification        |
| HTML / JavaScript  | Frontend interface            |
| Node.js            | Backend scripts and utilities |

## Project Structure

```text
SecurePortfolio-BC-Project/
│
├── Candidate_Dossier/
│   ├── 01_Personal_Documents/
│   ├── 02_Academic_Documents/
│   ├── 03_Internships/
│   ├── 04_Motivation/
│   ├── 05_Projects/
│   └── candidate-portfolio.json
│
├── contracts/
│   └── SecurePortfolio.sol
│
├── deploy/
│   └── deploy.js
│
├── frontend/
│   └── index.html
│
├── scripts/
│   ├── encrypt.js
│   ├── decrypt.js
│   ├── hash-file.js
│   ├── share-key.js
│   ├── upload-pinata.js
│   └── zip-dossier.js
│
├── .env.example
├── .gitignore
├── hardhat.config.js
├── package.json
└── README.md
```

## Prerequisites

Make sure you have:

- Node.js and npm installed.
- A Web3 wallet such as MetaMask.
- A test wallet funded with zkSync Era Sepolia testnet ETH.
- A Pinata account and API JWT.
- Git installed.

## Installation and Configuration

**1. Clone the repository**

```bash
git clone git@github.com:YassiZh/SecurePortfolio-BC-Project.git
cd SecurePortfolio-BC-Project
```

**2. Install dependencies**

```bash
npm install
```

**3. Configure environment variables**

```bash
cp .env.example .env
```

Configure your `.env` file:

```env
PRIVATE_KEY=your_test_wallet_private_key
PINATA_JWT=your_pinata_jwt
PINATA_GATEWAY=https://ipfs.io/ipfs
```

Never commit your `.env` file or expose your wallet private key.

## Smart Contract Deployment

The smart contract is designed for the **zkSync Era Sepolia testnet (Chain ID: 300)**.

### Option 1 — Remix IDE

1. Open the contract in Remix.
2. Compile `contracts/SecurePortfolio.sol` using the Solidity version specified in the contract.
3. Configure the zkSync environment.
4. Connect your test wallet.
5. Deploy the contract.
6. Save the deployed contract address.

### Option 2 — Hardhat

Compile the smart contract:

```bash
npm run compile
```

Deploy it:

```bash
npm run deploy
```

Save the deployed contract address and transaction hash for frontend configuration.

## Document Security Workflow

### 1. Prepare the candidate dossier

Add the required PDF documents and update:

```text
Candidate_Dossier/candidate-portfolio.json
```

### 2. Package the documents

```bash
npm run zip
```

Generates the candidate dossier archive.

### 3. Encrypt the archive

```bash
npm run encrypt
```

The encryption process generates:

- An encrypted dossier archive.
- A private AES encryption key.

### 4. Upload to IPFS

```bash
npm run upload
```

The upload process returns the IPFS Content Identifier (CID).

### 5. Calculate the integrity hash

```bash
npm run hash
```

Generates the Keccak-256 hash used for integrity verification.

### 6. Register the portfolio

Using the candidate wallet, register the CID and hash through the smart contract:

```solidity
createPortfolio(CID, hash);
```

### 7. Share the decryption key

The key-sharing utility provides a wrapping and unwrapping mechanism:

```bash
node scripts/share-key.js wrap "your-secret-phrase"
```

On the recipient side:

```bash
node scripts/share-key.js unwrap "your-secret-phrase"
```

The secret phrase must be transmitted through a separate secure communication channel.

### 8. Decrypt the dossier

After obtaining the decryption key:

```bash
node scripts/decrypt.js candidate-dossier.enc YOUR_AES_KEY
```

The original documents can then be recovered.

## Frontend

The frontend provides three main user spaces:

| Space        | Description                                         |
| ------------ | --------------------------------------------------- |
| Candidate    | Manage portfolio information and access permissions |
| Recruiter    | Access authorized portfolio information             |
| Verification | Check portfolio integrity and validity              |

To launch the interface locally:

```bash
npx serve frontend
```

Before using the application:

- Configure the deployed smart contract address in the frontend.
- Configure the appropriate blockchain network.
- Provide the Pinata JWT through the interface when required.

The frontend can be deployed using services such as Vercel or Netlify.

## Testing and Verification

Use multiple test wallets to verify the access-control mechanisms.

| Test                                     | Expected result               |
| ---------------------------------------- | ----------------------------- |
| Candidate authorizes recruiter           | Authorization granted         |
| Authorized recruiter retrieves portfolio | Portfolio metadata accessible |
| Unauthorized account retrieves portfolio | Access denied                 |
| Candidate revokes recruiter access       | Authorization revoked         |
| Original document hash is verified       | Integrity valid               |
| Encrypted file is modified               | Integrity verification fails  |

Relevant smart-contract functions include:

```solidity
authorizeRecruiter(recruiter);
isRecruiterAuthorized(candidate, recruiter);
getPortfolio(candidate);
revokeRecruiter(recruiter);
isPortfolioHashValid(candidate, hash);
```

Refer to the contract implementation for the exact function signatures and parameters.

## Security Considerations

Security is a central part of SecurePortfolio.

- Never upload unencrypted candidate documents to IPFS.
- Never store private AES keys on the blockchain.
- Never commit wallet private keys or Pinata credentials.
- Use test wallets and non-sensitive documents during development.
- Transmit decryption secrets through a separate communication channel.
- Verify file integrity before decrypting documents.
- Remember that blockchain transactions and stored metadata are publicly observable.
- Treat access control in the smart contract separately from confidentiality of the encrypted files.

**Disclaimer:** This project is an academic prototype and has not been presented as a professionally audited security solution.

## Future Improvements

Potential extensions include:

- Stronger key management and recipient-specific encryption.
- More granular document-level permissions.
- Improved recruiter identity verification.
- Portfolio version history and event tracking.
- Automated smart-contract testing.
- Enhanced frontend usability and responsive design.
- Production-ready security review and audit.

## Authors

**Yassine Zirh** — Co-developer
Engineering Student — Networks and Cybersecurity, ENIAD Berkane

- GitHub: [@YassiZh](https://github.com/YassiZh)
- LinkedIn: [Yassine Zirh](https://www.linkedin.com/in/yassine-zirh-438b2726a/)

**Saad Lakzit** — Co-developer

- GitHub: [@saad-lakzit](https://github.com/saad-lakzit)

---

\<p align="center">   Developed collaboratively as part of an academic Blockchain project at ENIAD Berkane. \</p>
