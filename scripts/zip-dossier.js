// Step 1: zip Candidate_Dossier/ -> candidate-dossier.zip
const AdmZip = require("adm-zip");
const zip = new AdmZip();
zip.addLocalFolder("./Candidate_Dossier");
zip.writeZip("./candidate-dossier.zip");
console.log("Created candidate-dossier.zip");
