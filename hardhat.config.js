require("@matterlabs/hardhat-zksync");
require("dotenv").config();

module.exports = {
  zksolc: { version: "latest", settings: {} },
  defaultNetwork: "zkSyncSepolia",
  networks: {
    hardhat: { zksync: true },
    zkSyncSepolia: {
      url: "https://sepolia.era.zksync.dev",
      ethNetwork: "sepolia",
      zksync: true,
      chainId: 300,
      accounts: process.env.PRIVATE_KEY ? [process.env.PRIVATE_KEY] : [],
    },
  },
  solidity: { version: "0.8.20" },
};
