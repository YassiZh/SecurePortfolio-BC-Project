// npx hardhat deploy-zksync --script deploy.js
const { Wallet } = require("zksync-ethers");
const { Deployer } = require("@matterlabs/hardhat-zksync");

module.exports = async function (hre) {
  const wallet = new Wallet(process.env.PRIVATE_KEY);
  const deployer = new Deployer(hre, wallet);
  const artifact = await deployer.loadArtifact("SecurePortfolio");
  const contract = await deployer.deploy(artifact, []);
  await contract.waitForDeployment();
  console.log("SecurePortfolio deployed at:", await contract.getAddress());
  console.log("Deployment tx:", contract.deploymentTransaction().hash);
};
