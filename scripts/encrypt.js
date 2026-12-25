// Step 2: AES-256-GCM encryption. File layout: IV(12) | AuthTag(16) | ciphertext
const crypto = require("crypto");
const fs = require("fs");

const data = fs.readFileSync("./candidate-dossier.zip");
const key = crypto.randomBytes(32); // 256-bit key
const iv = crypto.randomBytes(12);  // 96-bit IV (recommended for GCM)

const cipher = crypto.createCipheriv("aes-256-gcm", key, iv);
const encrypted = Buffer.concat([cipher.update(data), cipher.final()]);
const authTag = cipher.getAuthTag();

fs.writeFileSync("./candidate-dossier.enc", Buffer.concat([iv, authTag, encrypted]));
fs.writeFileSync("./candidate-key.hex", key.toString("hex"));

console.log("Encrypted -> candidate-dossier.enc");
console.log("Key       -> candidate-key.hex (KEEP SECRET, never on blockchain / IPFS / GitHub)");
console.log("IV:", iv.toString("hex"));
console.log("AuthTag:", authTag.toString("hex"));
