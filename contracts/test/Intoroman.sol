// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
contract IntToRoman{
    function toRoman(uint num) public pure returns (string memory){
        require(num>0&&num<=3999,"out of 0...3999");
        uint16[13] memory values = [
            uint16(1000), 900, 500, 400, 100, 90,
            50, 40, 10, 9, 5, 4, 1
        ];
        string[13] memory symbols = [
            "M", "CM", "D", "CD", "C", "XC",
            "L", "XL", "X", "IX", "V", "IV", "I"
        ];
        string memory res = "";
        for (uint256 i = 0; i < values.length; i++) {
            while (num >= values[i]) {
                num -= values[i];
                // 0.8.12+ 可用 string.concat；也可用 string(abi.encodePacked(res, symbols[i]))
                res = string.concat(res, symbols[i]);
            }
            if (num == 0) break;
        }
        return res;
    }
}