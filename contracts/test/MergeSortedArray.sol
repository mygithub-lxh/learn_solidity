// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MergeSortedArray {
    function merge(uint[] memory arr1, uint[] memory arr2) public pure returns (uint[] memory) {
        uint len1 = arr1.length;
        uint len2 = arr2.length;
        uint[] memory merged = new uint[](len1 + len2);

        uint i = 0; 
        uint j = 0; 
        uint k = 0; 

        // 两个数组都没走完时
        while (i < len1 && j < len2) {
            if (arr1[i] <= arr2[j]) {
                merged[k] = arr1[i];
                i++;
            } else {
                merged[k] = arr2[j];
                j++;
            }
            k++;
        }

        // 如果 arr1 还有剩余
        while (i < len1) {
            merged[k] = arr1[i];
            i++;
            k++;
        }

        // 如果 arr2 还有剩余
        while (j < len2) {
            merged[k] = arr2[j];
            j++;
            k++;
        }

        return merged;
    }
}
