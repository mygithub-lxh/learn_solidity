const { deployments, upgrades, ethers } = require("hardhat");
const fs = require("fs");
const path = require("path");

module.exports = async ({ getNamedAccounts, deployments }) => {
  const { save } = deployments;
  const { deployer } = await getNamedAccounts();

  console.log("部署用户地址：", deployer);

  // 获取NFTAuctionFactory合约的工厂合约
  await deployments.fixture(["deployNFTAuctionFactory"]);
  const NFTAuctionFactoryV2Contracts = await ethers.getContractFactory("NFTAuctionFactoryV2");
  


  const NFTAuctionFactoryProxy = await deployments.get("NFTAuctionFactoryProxy");
  // 部署 NFTAuctionFactory 合约
  const nftAuctionFactoryProxyNew = await upgrades.upgradeProxy(NFTAuctionFactoryProxy.address, NFTAuctionFactoryV2Contracts, { call: "testHello" })
  
  await nftAuctionFactoryProxyNew.waitForDeployment();
  const hello =await nftAuctionFactoryProxyNew.testHello();
  console.log(hello);
  
  // 保存 NFTAuction 合约地址到部署日志中
  // await save("nftAuctionFactoryProxy", {
  //   abi: nftAuctionFactoryProxy.interface.format("json"),
  //   address: nftAuctionFactoryProxy,
  // });

  console.log("升级完成！");
};

module.exports.tags = ["upgradeNftAuctionFactory"];
