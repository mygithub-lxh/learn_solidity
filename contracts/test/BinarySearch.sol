// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
contract BinarySearch{
    function search(uint[] memory arr,uint num) public pure returns(int){
        uint left=0;
        uint right=arr.length;
        while(left<right){
            uint mid =(left +right)/2;
            if(num==arr[mid]){
                return int(mid);
            }else if(num<arr[mid]){
                right=mid;
            }else{
                left=mid+1;
            }
        }
        return -1;
    }
}