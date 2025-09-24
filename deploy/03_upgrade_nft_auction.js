const { deployments, upgrades, ethers } = require("hardhat");
const fs = require("fs");
const path = require("path");

module.exports = async ({ getNamedAccounts, deployments }) => {
  const { save } = deployments;
  const { deployer } = await getNamedAccounts();

  console.log("部署用户地址：", deployer);
  await deployments.fixture(["deployNFTAuctionFactory"]);
  const NFTAuctionV2Contracts = await ethers.getContractFactory("NFTAuctionV2");
  const NFTAuctionV2 = await NFTAuctionV2Contracts.deploy();
  await NFTAuctionV2.waitForDeployment();
  const NFTAuctionV2Address = await NFTAuctionV2.getAddress()
  await save("NFTAuctionV2", {
    abi: NFTAuctionV2Contracts.interface.format("json"),
    address: NFTAuctionV2Address,
  });


  const NFTAuctionFactoryProxy = await deployments.get("NFTAuctionFactoryProxy");

  await NFTAuctionFactoryProxy.upgradeAuctionLogic(NFTAuctionV2Address);

  console.log("升级完成！");
};

module.exports.tags = ["upgradeNftAuction"];
