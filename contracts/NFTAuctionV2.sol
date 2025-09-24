// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.23;

import "./NFTAuction.sol";

contract NFTAuctionV2 is NFTAuction {
    function testHello() public pure returns (string memory) {
        return "Hello, World!";
    }
}