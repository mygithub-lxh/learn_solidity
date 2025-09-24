// SPDX-License-Identifier: MIT
pragma solidity ^0.8.23;

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import "@openzeppelin/contracts/utils/Strings.sol";


/**
 * @title NFTAuction
 * @dev 支持 ETH / 多 ERC20 出价的 NFT 拍卖逻辑合约
 *      配合 BeaconProxy + NFTAuctionFactory 使用
 */
contract NFTAuction is Initializable {
    using SafeERC20 for IERC20;
    using Strings for uint256;
    // 拍卖信息
    struct Auction {
        address seller;
        uint256 tokenId;
        address nftContract;
        uint256 startTime;
        uint256 endTime;
        uint256 startPrice;      // 起拍价（原始币种单位）
        uint256 currentPrice;    // 当前最高出价（原始币种单位）
        address currentBidder;   // 当前最高出价者
        bool isSold;
        address bidToken;        // 出价币种，0x0 = ETH
    }

    Auction public auction;

    // Chainlink 数据源: token address -> Aggregator
    mapping(address => AggregatorV3Interface) public priceFeeds;

    // 事件
    event BidPlaced(address indexed bidder, uint256 amount, address bidToken);
    event AuctionClosed(address winner, uint256 amount, address bidToken);
    event PriceFeedSet(address token, address feed);

    // ============================
    // ======== 初始化 ============
    // ============================
    function initialize(
        uint256 _tokenId,
        address _nftContract,
        address _seller,
        uint256 _startTime,
        uint256 _endTime,
        uint256 _startPrice,
        address _bidToken
    ) public  initializer  {
        require(_seller != address(0), "seller zero");
        require(_nftContract != address(0), "nft zero");
        require(_endTime > _startTime, "invalid time");
        require(_startPrice > 0, "invalid startPrice");

        auction = Auction({
            seller: _seller,
            tokenId: _tokenId,
            nftContract: _nftContract,
            startTime: _startTime,
            endTime: _endTime,
            startPrice: _startPrice,
            currentPrice: 0,
            currentBidder: address(0),
            isSold: false,
            bidToken: _bidToken
        });
    }

    // ============================
    // ======== Chainlink =========
    // ============================
    function setPriceFeed(address token, address feed) external {
        priceFeeds[token] = AggregatorV3Interface(feed);
        emit PriceFeedSet(token, feed);
    }

    function getUSDValue(address token, uint256 amount) public view returns (uint256) {
        if (token == address(0)) {
            // ETH, 使用 WETH 地址代替，或者直接给 ETH/USD feed
            token = address(0);
        }
        AggregatorV3Interface feed = priceFeeds[token];
        require(address(feed) != address(0), "price feed missing");

        (, int256 price,,,) = feed.latestRoundData();
        require(price > 0, "invalid price");

        uint8 decimals = feed.decimals();
        // 统一转换为 18 位精度
        return (amount * uint256(price)) / (10 ** decimals);
    }

    // ============================
    // ======== 出价逻辑 ==========
    // ============================
    function bid(uint256 amount, address token) external payable {
        require(block.timestamp >= auction.startTime, "not started");
        require(block.timestamp < auction.endTime, "ended");
        require(!auction.isSold, "auction sold");

        uint256 usdAmount;
        if (token == address(0)) {
            amount= msg.value;
            usdAmount = getUSDValue(address(0), msg.value);
        } else {
            IERC20(token).safeTransferFrom(msg.sender, address(this), amount);
            usdAmount = getUSDValue(token,  amount);
        }
        
        uint256 currentUsd;
        if (auction.currentPrice == 0) {
            currentUsd = getUSDValue(auction.bidToken, auction.startPrice);
        } else {
            currentUsd = getUSDValue(auction.bidToken, auction.currentPrice);
        }

        require(usdAmount > currentUsd, string.concat(usdAmount.toString(),"usdAmount too low: ",currentUsd.toString()));

        // 退回上一个出价者
        if (auction.currentBidder != address(0)) {
            if (auction.bidToken == address(0)) {
                payable(auction.currentBidder).transfer(auction.currentPrice);
            } else {
                IERC20(auction.bidToken).safeTransfer(auction.currentBidder, auction.currentPrice);
            }
        }

        // 更新最高出价
        auction.currentPrice = amount;
        auction.bidToken = token;
        auction.currentBidder = msg.sender;

        emit BidPlaced(msg.sender, amount, token);
    }

    // ============================
    // ======== 结束拍卖 ==========
    // ============================
    function closeAuction() external {
        require(block.timestamp >= auction.endTime, "auction not ended");
        require(!auction.isSold, "already closed");

        if (auction.currentBidder != address(0)) {
            // 转 NFT 给最高出价者
            IERC721(auction.nftContract).transferFrom(address(this), auction.currentBidder, auction.tokenId);

            // 转资金给卖家
            if (auction.bidToken == address(0)) {
                payable(auction.seller).transfer(auction.currentPrice);
            } else {
                IERC20(auction.bidToken).safeTransfer(auction.seller, auction.currentPrice);
            }

            auction.isSold = true;
            emit AuctionClosed(auction.currentBidder, auction.currentPrice, auction.bidToken);
        } else {
            // 无人出价，退回 NFT 给卖家
            IERC721(auction.nftContract).transferFrom(address(this), auction.seller, auction.tokenId);
            auction.isSold = true;
        }
    }

    // ============================
    // ======== 接收 NFT ==========
    // ============================
    function onERC721Received(
        address,
        address,
        uint256,
        bytes calldata
    ) external pure returns (bytes4) {
        return this.onERC721Received.selector;
    }
}
