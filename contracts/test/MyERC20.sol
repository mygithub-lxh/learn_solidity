// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.23;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MyERC20 is ERC20{
    constructor() ERC20("MYERC20","M20"){
        _mint(msg.sender, 100 * 10 ** 18);
    }
}
