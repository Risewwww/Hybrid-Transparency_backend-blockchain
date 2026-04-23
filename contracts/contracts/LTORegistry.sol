// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@zk-kit/imt.sol/LeanIMT.sol";

contract LTORegistry {
    using LeanIMT for LeanIMTData; 
    LeanIMTData internal tree;
    address public admin;

    // 1. UPDATED EVENTS: Now including the "executor" address
    event LicenseIssued(address indexed executor, uint256 indexed leafCommitment, uint256 timestamp);
    event LicenseRevoked(address indexed executor, uint256 indexed index, uint256 timestamp);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only LTO Admin allowed");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    function issueLicense(uint256 leafCommitment) public onlyAdmin {
        tree.insert(leafCommitment);
        
        // 2. UPDATED EMIT: Broadcast the msg.sender
        emit LicenseIssued(msg.sender, leafCommitment, block.timestamp);
    }

    function revokeLicense(uint256 index, uint256[] calldata siblings) public onlyAdmin {
        tree.update(index, 0, siblings); 
        
        // 3. UPDATED EMIT: Broadcast the msg.sender
        emit LicenseRevoked(msg.sender, index, block.timestamp);
    }

    function getRoot() public view returns (uint256) {
        return tree.root();
    }
}