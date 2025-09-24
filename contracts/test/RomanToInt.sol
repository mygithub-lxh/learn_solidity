// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract RomanToInt {
    function fromRoman(string memory s) external pure returns (uint256) {
        bytes memory b = bytes(s);
        uint256 n = b.length;
        require(n > 0, "empty");

        uint256 total = 0;

        // 连续重复计数（用于限制 I/X/C/M 最多3次，V/L/D不可重复）
        uint8 repeatCount = 1;

        for (uint256 i = 0; i < n; i++) {
            uint16 curr = _val(b[i]);
            // 重复计数与非法重复
            if (i > 0) {
                uint16 prev = _val(b[i - 1]);
                if (curr == prev) {
                    // V/L/D 不能重复
                    require(curr != 5 && curr != 50 && curr != 500, "V/L/D cannot repeat");
                    repeatCount++;
                    require(repeatCount <= 3, "repeat > 3");
                } else {
                    repeatCount = 1;
                }
            }

            // 处理减法对
            if (i + 1 < n) {
                uint16 next = _val(b[i + 1]);
                if (next > curr) {
                    // 减法对前不能已有重复（如 IIX、XXL 非法）
                    require(repeatCount == 1, "invalid: repeat before subtract");

                    // 仅允许 I(1)->V(5)/X(10), X(10)->L(50)/C(100), C(100)->D(500)/M(1000)
                    bool ok =
                        (curr == 1   && (next == 5   || next == 10))  ||
                        (curr == 10  && (next == 50  || next == 100)) ||
                        (curr == 100 && (next == 500 || next == 1000));
                    require(ok, "invalid subtract pair");

                    total += (next - curr);
                    i++;            // 跳过 next（已合并成一对）
                    repeatCount = 1; // 重置重复计数
                    continue;
                }
            }

            // 普通累加
            total += curr;
        }

        // 传统罗马数字上限常取 3999（MMMCMXCIX）
        require(total >= 1 && total <= 3999, "out of range (1..3999)");
        return total;
    }

    // 单字符取值：I V X L C D M
    function _val(bytes1 c) internal pure returns (uint16) {
        if (c == "I") return 1;
        if (c == "V") return 5;
        if (c == "X") return 10;
        if (c == "L") return 50;
        if (c == "C") return 100;
        if (c == "D") return 500;
        if (c == "M") return 1000;
        revert("invalid char");
    }
}