// SPDX-License-Identifier: MIT
pragma solidity ^0.8.23;

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts/proxy/beacon/BeaconProxy.sol";
import "@openzeppelin/contracts/proxy/beacon/UpgradeableBeacon.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import "./NFTAuction.sol";

/**
 * @title NFTAuctionFactory
 * @dev 使用 UpgradeableBeacon + BeaconProxy 创建可升级 NFT 拍卖
 */
contract NFTAuctionFactory is Initializable, OwnableUpgradeable, UUPSUpgradeable {

    uint256 public auctionid;
    /// @notice 信标合约，控制所有拍卖逻辑升级
    UpgradeableBeacon public beacon;

    /// @notice 记录 tokenId -> 拍卖代理合约地址
    mapping(uint256 => address) public auctions;

    /// @notice 保存所有拍卖合约地址
    address[] public auctionAddresses;

    /// @notice 拍卖创建事件
    event AuctionCreated(uint256 indexed tokenId, address auctionAddress);

    /// @notice 信标升级事件
    event BeaconUpgraded(address newImplementation);

    /**
     * @dev 部署工厂时创建 UpgradeableBeacon
     * @param implementation 初始 NFTAuction 逻辑合约地址
     */
    function initialize(address implementation) public initializer {
        __Ownable_init(msg.sender);  // 初始化拥有者
        beacon = new UpgradeableBeacon(implementation, msg.sender);  // 传入逻辑合约地址和工厂拥有者
    }

    // 如果工厂合约后续也升级需要实现 _authorizeUpgrade
    function _authorizeUpgrade(address) internal view override onlyOwner {}

    /**
     * @dev 创建新的 NFT 拍卖
     */
    function createAuction(
        uint256 _tokenId,
        address _nftContract,
        address _seller,
        uint256 _startTime,
        uint256 _endTime,
        uint256 _startPrice,
        address _nftType
    ) external {
        // 1. 构造初始化数据
        bytes memory data = abi.encodeWithSelector(
            NFTAuction.initialize.selector,
            _tokenId,
            _nftContract,
            _seller,
            _startTime,
            _endTime,
            _startPrice,
            _nftType
        );

        // 2. 部署 BeaconProxy
        BeaconProxy proxy = new BeaconProxy(address(beacon), data);
        address proxyAddress = address(proxy);

        // 3. 将 NFT 转到拍卖代理合约
        IERC721(_nftContract).transferFrom(_seller, proxyAddress, _tokenId);

        // 4. 记录映射和数组
        auctions[auctionid] = proxyAddress;
        auctionAddresses.push(proxyAddress);
        auctionid++;
        emit AuctionCreated(auctionid, proxyAddress);
    }
    /**
     * @dev 获取单个 tokenId 对应的拍卖合约
     */
    function getAuctionAddress(uint256 _tokenId) external view returns (address) {
        return auctions[_tokenId];
    }

    /**
     * @dev 获取所有拍卖合约
     */
    function getAllAuctions() external view returns (address[] memory) {
        return auctionAddresses;
    }

    /**
     * @dev 升级所有拍卖逻辑到新合约
     */
    function upgradeAuctionLogic(address newImplementation) external onlyOwner {
        beacon.upgradeTo(newImplementation);
        emit BeaconUpgraded(newImplementation);
    }
}
