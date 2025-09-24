// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;


import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title 一个最小可用的 ERC721 NFT 合约（带 tokenURI 直链）
 * @dev 使用 ERC721URIStorage 存每个 token 的专属 URI
 */
contract MyImageTextNFT is ERC721URIStorage, Ownable {
    uint256 private _nextTokenId;

    // OZ v5 的 Ownable 需要在构造函数里显式指定 initialOwner
    constructor(string memory name_, string memory symbol_)
        ERC721(name_, symbol_)
        Ownable(msg.sender)
    {}

    /**
     * @notice 铸造一个 NFT，并设置其 metadata URI（如 ipfs://.../1.json）
     * @param to 接收者地址
     * @param uri 元数据链接（推荐 ipfs://CID/xxx.json）
     * @return tokenId 新铸出的 Token ID
     */
    function mintNFT(address to, string calldata uri) external returns (uint256) {
        uint256 tokenId = ++_nextTokenId;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri); // 来自 ERC721URIStorage
        return tokenId;
    }

    // 由于使用了 ERC721URIStorage，需要标准地合并覆盖 tokenURI
    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }
}