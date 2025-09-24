// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Voting {
    // 候选人管理（可遍历 + 去重）
    uint[] private candidateIds;
    mapping(uint => bool) private candidateExists;

    // 轮次
    uint public currentRound;

    // 每个候选人一个“带 epoch 的计数器”
    struct Counter {
        uint epoch; // 该计数器最后一次生效的轮次
        uint value; // 在该 epoch 下的票数
    }
    mapping(uint => Counter) private counters; // candidateId => Counter

    // 防重复投票（按地址每轮仅一次）
    mapping(address => uint) private lastVotedRound;

    function addCandidate(uint id) external {
        require(!candidateExists[id], "candidate exists");
        candidateExists[id] = true;
        candidateIds.push(id);
    }

    function vote(uint candidateId) external {
        require(candidateExists[candidateId], "invalid candidate");
        require(lastVotedRound[msg.sender] != currentRound, "already voted this round");
        lastVotedRound[msg.sender] = currentRound;

        Counter storage c = counters[candidateId];
        if (c.epoch != currentRound) {
            // 第一次在本轮写入：相当于“懒清零”
            c.epoch = currentRound;
            c.value = 1;
        } else {
            c.value += 1;
        }
    }

    function getVotes(uint candidateId) external view returns (uint) {
        Counter storage c = counters[candidateId];
        return (c.epoch == currentRound) ? c.value : 0;
    }

    function resetVotes() external {
        // “清空”仅需切换轮次；旧数据自动失效（逻辑上为 0）
        currentRound += 1;
        // 不需要遍历清零，不新增存储槽位（除非本轮第一次给某候选人投票）
    }

    // 遍历辅助
    function candidateCount() external view returns (uint) {
        return candidateIds.length;
    }
    function candidateAt(uint index) external view returns (uint) {
        return candidateIds[index];
    }
}
