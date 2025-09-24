const { deployments, ethers , upgrades} = require("hardhat");
const fs = require("fs");
const path = require("path");

module.exports = async ({ getNamedAccounts, deployments }) => {
  const { save } = deployments;
  const { deployer } = await getNamedAccounts();

  console.log("部署用户地址：", deployer);

  // 获取NFTAuctionFactory合约的工厂合约
  const NFTAuctionContracts = await ethers.getContractFactory("NFTAuction");
  const NFTAuction = await NFTAuctionContracts.deploy();
  await NFTAuction.waitForDeployment();
  const NFTAuctionAddress = await NFTAuction.getAddress()
  await save("NFTAuction", {
    abi: NFTAuctionContracts.interface.format("json"),
    address: NFTAuctionAddress,
  });


  const NFTAuctionFactoryContracts = await ethers.getContractFactory("NFTAuctionFactory");

  // 通过代理合约部署
  const NFTAuctionFactoryProxy = await upgrades.deployProxy(NFTAuctionFactoryContracts, [NFTAuctionAddress], {
    initializer: "initialize",
  })
  await NFTAuctionFactoryProxy.waitForDeployment();

  const proxyAddress = await NFTAuctionFactoryProxy.getAddress()
  console.log("代理合约地址：", proxyAddress);
  const implAddress = await upgrades.erc1967.getImplementationAddress(proxyAddress)
  console.log("实现合约地址：", implAddress);


  await save("NFTAuctionFactoryProxy", {
    abi: NFTAuctionFactoryContracts.interface.format("json"),
    address: proxyAddress,
  });


};

module.exports.tags = ["deployNFTAuctionFactory"];
