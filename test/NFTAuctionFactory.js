const { expect } = require("chai");
const { ethers, deployments } = require("hardhat");

describe("NFTAuctionFactory",function () {

    it("alltest",async function () {
        [signer, buyer] = await ethers.getSigners();

        
        await deployments.fixture(["deployNFTAuctionFactory"]);

        const NFTAuctionFactoryAddress = await deployments.get("NFTAuctionFactoryProxy");
        NFTAuctionFactory = await ethers.getContractAt("NFTAuctionFactory",NFTAuctionFactoryAddress.address);
        await deployments.fixture(["deployTestBase"]);

        const myNFTFactory = await ethers.getContractFactory("MyNFT");
        const myNFT = await myNFTFactory.deploy();
        await myNFT.waitForDeployment();
        const MyNFTAddress = await myNFT.getAddress()
        console.log("1::",1);
        const priceFeedEthAddress=await deployments.get("priceFeedEth");
        priceFeedEth = await ethers.getContractAt("AggreagatorV3",priceFeedEthAddress.address);

        const priceFeedUSDCAddress=await deployments.get("priceFeedUSDC");
        priceFeedUSDC = await ethers.getContractAt("AggreagatorV3",priceFeedUSDCAddress.address);
console.log("1::",2);
        const myERC20Factory = await ethers.getContractFactory("MyERC20");
        const myERC20 = await myERC20Factory.deploy();
        await myERC20.waitForDeployment();
        const myERC20Address = await myERC20.getAddress()

        let tx = await myERC20.connect(signer).transfer(buyer, 1000000000000001)
        await tx.wait()
        
        await  myNFT.mint(signer,1);
        await myNFT.connect(signer).setApprovalForAll(NFTAuctionFactoryAddress.address, true);
        await NFTAuctionFactory.connect(signer).createAuction(1,MyNFTAddress,signer,Math.floor(Date.now() / 1000),(Math.floor(Date.now() / 1000))+15,1,ethers.ZeroAddress);
        

        
        

        const auctionAddress =await NFTAuctionFactory.getAuctionAddress(0);
        const auction = await ethers.getContractAt("NFTAuction",auctionAddress);
        const token2Usd = [{
            token: ethers.ZeroAddress,
            priceFeed: priceFeedEthAddress.address
        }, {
            token: myERC20Address,
            priceFeed: priceFeedUSDCAddress.address
        }]

        for (let i = 0; i < token2Usd.length; i++) {
            const { token, priceFeed } = token2Usd[i];
            await auction.setPriceFeed(token, priceFeed);   
        }
        
        tx = await auction.connect(buyer).bid(200, ethers.ZeroAddress,{ value: ethers.parseEther("0.000001")});
        console.log("2::", 3);
        
        
        tx = await myERC20.connect(buyer).approve(auctionAddress, ethers.MaxUint256)
        console.log("2::", 4);
        await tx.wait()
        tx = await auction.connect(buyer).bid( 1000000000000001, myERC20Address);
        console.log("2::", 5);
        await tx.wait()
        await new Promise((resolve) => setTimeout(resolve, 10 * 1000));
        await auction.connect(signer).closeAuction();
        const owner = await myNFT.ownerOf(1);
        console.log("owner::", owner);
        // expect(owner).to.equal(buyer.address);
    });
});
