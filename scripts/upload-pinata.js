// Upload candidate-dossier.enc to IPFS via Pinata (Node 18+). Needs PINATA_JWT in .env
require("dotenv").config();
const fs = require("fs");

(async () => {
  const bytes = fs.readFileSync("./candidate-dossier.enc");
  const form = new FormData();
  form.append("file", new Blob([bytes]), "candidate-dossier.enc");
  form.append("network", "public");

  const res = await fetch("https://uploads.pinata.cloud/v3/files", {
    method: "POST",
    headers: { Authorization: `Bearer ${process.env.PINATA_JWT}` },
    body: form,
  });
  const json = await res.json();
  if (!res.ok) throw new Error(JSON.stringify(json));
  console.log("CID:", json.data.cid);
})().catch((e) => { console.error("Upload failed:", e.message); process.exit(1); });
