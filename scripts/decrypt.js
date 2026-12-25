// Decrypt candidate-dossier.enc with candidate-key.hex (or: node decrypt.js <file> <keyHex>)
const crypto = require("crypto");
const fs = require("fs");

const file = fs.readFileSync(process.argv[2] || "./candidate-dossier.enc");
const keyHex = process.argv[3] || fs.readFileSync("./candidate-key.hex", "utf8").trim();
const key = Buffer.from(keyHex, "hex");

const iv = file.subarray(0, 12);
const authTag = file.subarray(12, 28);
const encrypted = file.subarray(28);

try {
  const decipher = crypto.createDecipheriv("aes-256-gcm", key, iv);
  decipher.setAuthTag(authTag);
  const out = Buffer.concat([decipher.update(encrypted), decipher.final()]);
  fs.writeFileSync("./candidate-dossier-decrypted.zip", out);
  console.log("Decrypted -> candidate-dossier-decrypted.zip");
} catch (e) {
  console.error("Decryption failed: wrong key or modified file (GCM auth tag mismatch).");
  process.exit(1);
}
