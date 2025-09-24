// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// 一个最小可用的 ERC20 实现，支持授权和增发
contract SimpleERC20 {
    // ======== 元数据（代币基本信息） ========
    string public name;              // 代币名称，例如 "MyToken"
    string public symbol;            // 代币符号，例如 "MTK"
    uint8 public immutable decimals = 18; // 代币小数位数，ERC20 通常是 18

    // ======== 供应量与账户余额 ========
    uint256 public totalSupply;      // 当前总供应量
    mapping(address => uint256) private _balances; // 账户地址 => 余额

    // ======== 授权额度 ========
    // _allowances[owner][spender] = 可用额度
    mapping(address => mapping(address => uint256)) private _allowances;

    // ======== 合约所有者（拥有 mint 权限） ========
    address public owner;

    // ======== 事件定义 ========
    // Transfer: 转账事件（包括 mint 和 burn）
    event Transfer(address indexed from, address indexed to, uint256 value);
    // Approval: 授权事件
    event Approval(address indexed owner, address indexed spender, uint256 value);

    // ======== 修饰符 ========
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner"); // 只有 owner 可以继续执行
        _;
    }

    // ======== 构造函数 ========
    constructor(string memory _name, string memory _symbol, uint256 _initialSupply) {
        name = _name;                // 初始化代币名
        symbol = _symbol;            // 初始化代币符号
        owner = msg.sender;          // 部署者为 owner
        if (_initialSupply > 0) {
            _mint(msg.sender, _initialSupply); // 如果初始供应量大于 0，给部署者铸币
        }
    }

    // ======== 查询余额 ========
    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }

    // ======== 查询授权额度 ========
    // 返回 owner 授权给 spender 的剩余额度
    function allowance(address tokenOwner, address spender) public view returns (uint256) {
        return _allowances[tokenOwner][spender];
    }

    // ======== 普通转账 ========
    function transfer(address to, uint256 amount) public returns (bool) {
        _transfer(msg.sender, to, amount); // 从调用者转给 to
        return true;
    }

    // ======== 授权 ========
    // 允许 spender 在未来调用 transferFrom 从调用者账户代扣 amount 数量的代币
    function approve(address spender, uint256 amount) public returns (bool) {
        _approve(msg.sender, spender, amount); // 内部设置授权额度
        return true;
    }

    // ======== 代扣转账 ========
    // spender 调用该函数，从 from 扣款转给 to，需在授权额度内
    function transferFrom(address from, address to, uint256 amount) public returns (bool) {
        uint256 currentAllowance = _allowances[from][msg.sender]; // 查询 from 授权给当前调用者的额度
        require(currentAllowance >= amount, "ERC20: insufficient allowance"); // 授权不足报错
        _transfer(from, to, amount); // 扣款转账
        // 扣减剩余额度（防止重复扣款）
        unchecked {
            _approve(from, msg.sender, currentAllowance - amount);
        }
        return true;
    }

    // ======== 增发代币（仅 owner） ========
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }

    // ======== 内部转账逻辑 ========
    function _transfer(address from, address to, uint256 amount) internal {
        require(from != address(0), "ERC20: transfer from zero"); // 禁止从 0 地址转账
        require(to != address(0), "ERC20: transfer to zero");     // 禁止转给 0 地址
        uint256 bal = _balances[from];
        require(bal >= amount, "ERC20: transfer amount exceeds balance"); // 余额不足
        unchecked {
            _balances[from] = bal - amount; // 扣除发送方余额
        }
        _balances[to] += amount; // 增加接收方余额
        emit Transfer(from, to, amount); // 触发转账事件
    }

    // ======== 内部铸币逻辑 ========
    function _mint(address to, uint256 amount) internal {
        require(to != address(0), "ERC20: mint to zero"); // 禁止铸币给 0 地址
        totalSupply += amount;           // 增加总供应量
        _balances[to] += amount;         // 增加接收方余额
        emit Transfer(address(0), to, amount); // 触发从 0 地址转出的 Transfer 事件（代表 mint）
    }

    // ======== 内部授权逻辑 ========
    function _approve(address tokenOwner, address spender, uint256 amount) internal {
        require(tokenOwner != address(0), "ERC20: approve from zero"); // 禁止 0 地址授权
        require(spender != address(0), "ERC20: approve to zero");     // 禁止授权给 0 地址
        _allowances[tokenOwner][spender] = amount;                    // 设置授权额度
        emit Approval(tokenOwner, spender, amount);                   // 触发授权事件
    }

    // ======== 可选：增加授权额度 ========
    function increaseAllowance(address spender, uint256 added) external returns (bool) {
        _approve(msg.sender, spender, _allowances[msg.sender][spender] + added);
        return true;
    }

    // ======== 可选：减少授权额度 ========
    function decreaseAllowance(address spender, uint256 subtracted) external returns (bool) {
        uint256 current = _allowances[msg.sender][spender];
        require(current >= subtracted, "ERC20: decreased below zero");
        unchecked {
            _approve(msg.sender, spender, current - subtracted);
        }
        return true;
    }
}
