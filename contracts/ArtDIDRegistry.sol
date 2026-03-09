// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract ArtDIDRegistry{

    struct ArtworkRecord {
        string[] cid;
        uint256 created_at;
        uint256 updated_at;
        address[] owner;
    }

    // DID identifier -> Artwork CID
    mapping(bytes32 => ArtworkRecord) public didRecords;

    //for tracking record changes 
     event RecordSet(
        bytes32 indexed did, 
        string cid, 
        address indexed owner, 
        uint256 created_at
    );

    event RecordUpdated(
        bytes32 indexed did,
        string oldCid,
        string newCid,
        address indexed updater,
        uint256 updated_at
    );

    event OwnershipTransferred(
        bytes32 indexed did,
        address indexed previousOwner,
        address indexed newOwner,
        uint256 timestamp
    );

    
    function setRecord(string memory cid) public returns (bytes32) {
        require(bytes(cid).length > 0, "CID cannot be empty");
        bytes32 did = generateDID(cid);
        require(didRecords[did].cid.length == 0, "Artwork already registered");

        string[] memory cidArray = new string[](1);
        cidArray[0] = cid;

        address[] memory ownerArray = new address[](1);
        ownerArray[0] = msg.sender;
        
        didRecords[did] = ArtworkRecord({
            cid: cidArray,
            created_at: block.timestamp,
            updated_at: block.timestamp,
            owner: ownerArray
        });
        
        emit RecordSet(did, cid, msg.sender, block.timestamp);
        return did;
    }

    function updateRecord(bytes32 did, string memory newCid) public {
        require(isOwner(did, msg.sender), "Only current owner can update");
        require(bytes(newCid).length > 0, "New CID cannot be empty");
        uint256 CIDarraySize = didRecords[did].cid.length;
        require(CIDarraySize > 0, "Record not found");

        string memory latestCID = didRecords[did].cid[CIDarraySize - 1];
        
        require(generateDID(latestCID) != generateDID(newCid), 
            "New CID must be different from current CID");
        
        didRecords[did].cid.push(newCid);
        didRecords[did].updated_at = block.timestamp;
        
        emit RecordUpdated(did, latestCID, newCid, msg.sender, block.timestamp);
    }

    function transferOwnership(bytes32 did, address newOwner) public {
        require(didRecords[did].cid.length > 0, "Record not found");
        require(isOwner(did, msg.sender), "Only current owner can transfer ownership");
        require(newOwner != address(0), "New owner cannot be zero address");
        
        address previousOwner = msg.sender;
        didRecords[did].owner.push(newOwner);
        emit OwnershipTransferred(did, previousOwner, newOwner, block.timestamp);
    }

    function generateDID(string memory cid) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(cid));
    } 

    function getLatestRecord(bytes32 did) public view returns (
        string memory latestCid,
        uint256 created_at,
        uint256 updated_at,
        address[] memory owners
    ) {
        ArtworkRecord memory record = didRecords[did];
        require(record.cid.length > 0, "Record not found");
        
        latestCid = record.cid[record.cid.length - 1];
        return (latestCid, record.created_at, record.updated_at, record.owner);
    }
    
    function getFullRecord(bytes32 did) public view returns (ArtworkRecord memory) {
        return didRecords[did];
    }

    function hasRecord(bytes32 did) public view returns (bool){
        return didRecords[did].cid.length > 0;
    }

    function isOwner(bytes32 did, address addr) public view returns (bool){
        address[] memory owners = didRecords[did].owner;
        if (owners.length == 0) {
            return false;
        }
        return owners[owners.length - 1] == addr;
    }
    
    function getCurrentOwner(bytes32 did) public view returns (address) {
        address[] memory owners = didRecords[did].owner;
        require(owners.length > 0, "Record has no owners");
        return owners[owners.length - 1];
    }
}