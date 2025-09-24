require('hardhat-deploy');
require("@nomicfoundation/hardhat-toolbox");
require("@openzeppelin/hardhat-upgrades")
require("dotenv").config();

module.exports = {
  solidity: "0.8.28",
  namedAccounts: {
    deployer: 0,
    user1: 1,
    user2: 2,
  },
  networks: {
    // Ethereum Sepolia (L1)
    sepolia: {
      url: `https://sepolia.infura.io/v3/${process.env.INFURA_API_KEY}`,
      accounts: [process.env.PRIVATE_KEY]
    }
    // Base Sepolia (L2)
    // baseSepolia: {
    //   url: `https://base-sepolia.infura.io/v3/${process.env.INFURA_API_KEY}`,
    //   accounts: [process.env.PRIVATE_KEY]
    // }
  }
};

//https://sepolia.infura.io/v3/d8f5677a0b6f496ca85fad1b756bc32d
//ddbb01144726e2a90f9e097002a12b45f8b1ba6cada3d6a8ccbffa23cfebe0a2
