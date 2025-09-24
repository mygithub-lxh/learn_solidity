const { deployments, ethers } = require("hardhat");
const fs = require("fs");
const path = require("path");

module.exports = async ({ getNamedAccounts, deployments,ethers}) => {
  const { save } = deployments;
  const { deployer } = await getNamedAccounts();

  console.log("部署用户地址：", deployer);

  // 获取NFTAuctionFactory合约的工厂合约
  

  

  const aggreagatorV3 = await ethers.getContractFactory("AggreagatorV3")
  const priceFeedEthDeploy = await aggreagatorV3.deploy(ethers.parseEther("100"))
  const priceFeedEth = await priceFeedEthDeploy.waitForDeployment()
  const priceFeedEthAddress = await priceFeedEth.getAddress()
  await save("priceFeedEth", {
    abi: aggreagatorV3.interface.format("json"),
    address: priceFeedEthAddress,
  });
  console.log("ethFeed: ", priceFeedEthAddress)
  const priceFeedUSDCDeploy = await aggreagatorV3.deploy(ethers.parseEther("1"))
  const priceFeedUSDC = await priceFeedUSDCDeploy.waitForDeployment()
  const priceFeedUSDCAddress = await priceFeedUSDC.getAddress()
  console.log("usdcFeed: ", await priceFeedUSDCAddress)
  await save("priceFeedUSDC", {
    abi: aggreagatorV3.interface.format("json"),
    address: priceFeedUSDCAddress,
  });


};

module.exports.tags = ["deployTestBase"];
