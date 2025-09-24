// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
contract Reverse{
    //反转一个字符串。输入 "abcde"，输出 "edcba"
    function  reverse(string memory input) public pure  returns (string memory){
        bytes memory arr=bytes(input);
        uint256  len=arr.length;
        for (uint256 i=0;i<len/2;i++){
            bytes1 temp=arr[i];
            arr[i]=arr[len-1-i];
            arr[len-1-i]=temp;
        }
        return string(arr);
    }
}