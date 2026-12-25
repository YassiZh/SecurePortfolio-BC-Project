// Keccak-256 of the EXACT bytes of the encrypted file.
const fs = require("fs");
const { keccak256 } = require("ethers");

const bytes = fs.readFileSync(process.argv[2] || "./candidate-dossier.enc");
console.log("Portfolio hash:", keccak256(bytes));
