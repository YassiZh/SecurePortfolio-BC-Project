# SecurePortfolio

Plateforme décentralisée de gestion sécurisée des portfolios de candidature
(ENIAD - Atelier 1 - Technologie Blockchain). Réseau : **zkSync Era Sepolia (chain ID 300)**.

**Flux :** portfolio JSON + PDF → ZIP → chiffrement AES-256-GCM → IPFS (Pinata) → CID + hash Keccak-256 enregistrés dans le smart contract → autorisation / révocation du recruteur → vérification d'intégrité → déchiffrement.

> La clé AES n'est **jamais** stockée sur la blockchain ni sur IPFS. Les données on-chain sont publiques : on n'y met que CID, hash, versions et permissions.

## Structure
```
contracts/SecurePortfolio.sol   smart contract
deploy/deploy.js                déploiement (Hardhat zkSync)
hardhat.config.js               config réseau zkSync Sepolia
scripts/                        zip-dossier, encrypt, decrypt, hash-file, upload-pinata, share-key
frontend/index.html             DApp (3 espaces : candidat, recruteur, vérification)
Candidate_Dossier/              dossier à remplir (JSON + PDF)
```

## Installation
```bash
npm install
cp .env.example .env     # puis remplir PRIVATE_KEY (wallet de TEST) et PINATA_JWT
```

## 1. Smart contract
**Option A - Remix :** coller `SecurePortfolio.sol`, compiler en 0.8.20. Pour zkSync, utiliser le plugin **ZKsync** de Remix (le déploiement classique « Injected Provider » peut échouer sur zkEVM).

**Option B - Hardhat :**
```bash
npm run compile
npm run deploy      # affiche l'adresse du contrat et le hash de la transaction
```
Conserver l'adresse, le hash de déploiement et l'adresse du wallet candidat.

## 2. Chiffrement, IPFS, hash (ligne de commande)
```bash
# placer vos PDF dans Candidate_Dossier/ puis :
npm run zip         # candidate-dossier.zip
npm run encrypt     # candidate-dossier.enc + candidate-key.hex
npm run upload      # affiche le CID (ou upload manuel via l'interface Pinata)
npm run hash        # affiche le hash Keccak-256
```
Ensuite dans Remix (wallet candidat) : `createPortfolio(CID, hash)`.

## 3. Tests (2 ou 3 wallets)
1. Candidat : `authorizeRecruiter(recruteur)` → `isRecruiterAuthorized` = true
2. Recruteur : `getPortfolio(candidat)` → CID, hash, dates, version
3. 3e compte : `getPortfolio` → **Recruiter not authorized**
4. Candidat : `revokeRecruiter(recruteur)` → false ; le recruteur ne peut plus lire
5. Intégrité : `isPortfolioHashValid(candidat, hash)` → true ; modifier 1 octet du .enc → false

## 4. Transmettre la clé au recruteur
```bash
node scripts/share-key.js wrap "phrase-secrète"      # crée key.shared.json (envoi par e-mail)
node scripts/share-key.js unwrap "phrase-secrète"    # côté recruteur : affiche la clé
# la phrase secrète est transmise par un AUTRE canal (appel, SMS…)
node scripts/decrypt.js candidate-dossier.enc <clé_hex>
```

## 5. Frontend
Ouvrir `frontend/index.html`, remplacer `CONTRACT_ADDRESS` par l'adresse déployée, puis servir en local (`npx serve frontend`) ou déployer le dossier `frontend/` sur **Vercel** / **Netlify**. Le JWT Pinata est saisi dans l'interface et n'est jamais enregistré ni commité.

## Sécurité
- `.env`, clés et fichiers chiffrés sont dans `.gitignore`.
- N'utilisez que des wallets et documents **de test**.

Lien GitHub : _à compléter_
