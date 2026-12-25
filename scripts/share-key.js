// Safe key transfer: wrap the AES key with a passphrase (scrypt + AES-256-GCM).
//   node share-key.js wrap   "passphrase"   -> key.shared.json   (send file by email)
//   node share-key.js unwrap "passphrase"   -> prints key hex     (passphrase sent through ANOTHER channel)
const crypto = require("crypto");
const fs = require("fs");
const [mode, pass] = process.argv.slice(2);
if (!mode || !pass) { console.log('Usage: node share-key.js wrap|unwrap "passphrase"'); process.exit(1); }

if (mode === "wrap") {
  const key = fs.readFileSync("./candidate-key.hex", "utf8").trim();
  const salt = crypto.randomBytes(16), iv = crypto.randomBytes(12);
  const kek = crypto.scryptSync(pass, salt, 32);
  const c = crypto.createCipheriv("aes-256-gcm", kek, iv);
  const ct = Buffer.concat([c.update(key, "utf8"), c.final()]);
  fs.writeFileSync("./key.shared.json", JSON.stringify({
    salt: salt.toString("hex"), iv: iv.toString("hex"), tag: c.getAuthTag().toString("hex"), ct: ct.toString("hex"),
  }));
  console.log("Wrote key.shared.json");
} else {
  const j = JSON.parse(fs.readFileSync("./key.shared.json", "utf8"));
  const kek = crypto.scryptSync(pass, Buffer.from(j.salt, "hex"), 32);
  const d = crypto.createDecipheriv("aes-256-gcm", kek, Buffer.from(j.iv, "hex"));
  d.setAuthTag(Buffer.from(j.tag, "hex"));
  console.log(Buffer.concat([d.update(Buffer.from(j.ct, "hex")), d.final()]).toString("utf8"));
}
