// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * 作业3：讨饭合约（BeggingContract）
 * 功能：
 * - 任何人可捐赠ETH（donate），记录每个捐赠者的累计金额（mapping）
 * - 合约所有者（部署者）可一次性提走合约内全部资金（withdraw）
 * - 查询任意地址的捐赠金额（getDonation）
 * - 可选：捐赠事件、Top3 排行、时间限制（仅在时间窗内允许捐赠）
 *
 * 说明：
 * - 作业要求使用 address.transfer 进行提款（注意：实际生产推荐 call）
 * - 为了方便统计，支持 receive()：直接转账到合约地址也会被计为捐赠
 */
contract BeggingContract {
    // 合约所有者（部署者）
    address payable public owner;

    // 记录每个地址累计捐赠金额
    mapping(address => uint256) private _donations;

    // 为了实现 Top3，我们记录出现过的捐赠者列表
    address[] private _donors;
    mapping(address => bool) private _seen; // 是否已在 _donors 中

    // 累计收到的总额（可视化用）
    uint256 public totalDonations;

    // —— 可选：时间限制（仅在时间窗内允许捐赠）——
    bool public timeLimitEnabled;     // 是否启用时间限制
    uint256 public startAt;           // 允许捐赠的开始时间戳(秒)
    uint256 public endAt;             // 允许捐赠的结束时间戳(秒)

    // —— 事件 ——（可选挑战）
    event Donation(address indexed donor, uint256 amount);
    event Withdraw(address indexed to, uint256 amount);
    event TimeWindowUpdated(uint256 startAt, uint256 endAt, bool enabled);

    // —— 权限修饰符：仅所有者 ——
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    // —— 时间窗修饰符：若启用必须在窗口内 ——
    modifier withinTimeLimit() {
        if (timeLimitEnabled) {
            require(block.timestamp >= startAt && block.timestamp <= endAt, "Not in time window");
        }
        _;
    }

    constructor() {
        owner = payable(msg.sender);
    }

    // —— 主入口：捐赠函数 ——（作业必需）
    function donate() external payable withinTimeLimit {
        require(msg.value > 0, "No ETH sent");
        _recordDonation();
    }

    // —— 兜底：直接向合约地址转账也算捐赠（方便测试/用户误操作）——
    receive() external payable {
        // 若启用时间限制，纯转账也要受限
        if (timeLimitEnabled) {
            require(block.timestamp >= startAt && block.timestamp <= endAt, "Not in time window");
        }
        require(msg.value > 0, "No ETH sent");
        _recordDonation();
    }

    // fallback 兼容带数据但仍附带ETH的情况
    fallback() external payable {
        if (msg.value > 0) {
            if (timeLimitEnabled) {
                require(block.timestamp >= startAt && block.timestamp <= endAt, "Not in time window");
            }
            _recordDonation();
        }
    }

    // —— 仅所有者可提走全部资金 ——（作业必需；按要求使用 transfer）
    function withdraw() external onlyOwner {
        uint256 bal = address(this).balance;
        require(bal > 0, "No funds");
        owner.transfer(bal); // 作业要求：使用 address.transfer
        emit Withdraw(owner, bal);
    }

    // —— 查询某地址累计捐赠金额 ——（作业必需）
    function getDonation(address addr) external view returns (uint256) {
        return _donations[addr];
    }

    // —— 可选：Top3 排行（按累计金额）—— 只读，前端/链上工具可直接调用
    function top3Donors() external view returns (address[] memory addrs, uint256[] memory amounts) {
        uint256 n = _donors.length;
        addrs = new address[](3);
        amounts = new uint256[](3);

        for (uint256 i = 0; i < n; i++) {
            address a = _donors[i];
            uint256 amt = _donations[a];

            if (amt > amounts[0]) {
                // 下移
                amounts[2] = amounts[1]; addrs[2] = addrs[1];
                amounts[1] = amounts[0]; addrs[1] = addrs[0];
                amounts[0] = amt;        addrs[0] = a;
            } else if (amt > amounts[1]) {
                amounts[2] = amounts[1]; addrs[2] = addrs[1];
                amounts[1] = amt;        addrs[1] = a;
            } else if (amt > amounts[2]) {
                amounts[2] = amt;        addrs[2] = a;
            }
        }
    }

    // —— 可选：设置/关闭时间窗 ——（仅所有者）
    function setTimeWindow(uint256 _startAt, uint256 _endAt, bool enable) external onlyOwner {
        require(_endAt == 0 || _endAt >= _startAt, "end < start");
        startAt = _startAt;
        endAt = _endAt;
        timeLimitEnabled = enable;
        emit TimeWindowUpdated(startAt, endAt, timeLimitEnabled);
    }

    // —— 可选：查看当前是否在时间窗内 ——（便于前端/链上读取）
    function isInTimeWindow() external view returns (bool) {
        if (!timeLimitEnabled) return true;
        return block.timestamp >= startAt && block.timestamp <= endAt;
    }

    // —— 可选：更换所有者 ——（避免写错地址）
    function changeOwner(address payable newOwner) external onlyOwner {
        require(newOwner != address(0), "zero address");
        owner = newOwner;
    }

    // —— 内部：记录捐赠 ——（复用于 donate / receive / fallback）
    function _recordDonation() internal {
        if (!_seen[msg.sender]) {
            _seen[msg.sender] = true;
            _donors.push(msg.sender);
        }
        _donations[msg.sender] += msg.value;
        totalDonations += msg.value;
        emit Donation(msg.sender, msg.value);
    }

    // ——（可选）辅助：捐赠者数量 —— 便于检查/统计
    function donorsCount() external view returns (uint256) {
        return _donors.length;
    }
}
