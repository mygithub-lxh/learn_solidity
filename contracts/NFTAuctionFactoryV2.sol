// SPDX-License-Identifier: MIT
pragma solidity ^0.8.23;


import "./NFTAuctionFactory.sol";

/**
 * @title NFTAuctionFactory
 * @dev 使用 UpgradeableBeacon + BeaconProxy 创建可升级 NFT 拍卖
 */
contract NFTAuctionFactoryV2 is NFTAuctionFactory {
    function testHello() public pure returns (string memory) {
        return "Hello, World!";
    }
}
