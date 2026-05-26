// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// AtomBounty — USDC bounty board
contract AtomBounty {
    address public owner;
    struct BountyItem {
        string title; string description;
        address poster; uint256 reward;
        address claimant; bool approved; bool cancelled;
    }
    BountyItem[] public bounties;
    event Posted(uint256 indexed id, address poster, uint256 reward);
    event Submitted(uint256 indexed id, address claimant);
    event Approved(uint256 indexed id, address winner, uint256 reward);
    event Cancelled(uint256 indexed id);
    constructor() { owner = msg.sender; }
    function post(string calldata title, string calldata desc) external payable returns (uint256) {
        require(msg.value > 0, "No reward");
        bounties.push(BountyItem(title, desc, msg.sender, msg.value, address(0), false, false));
        emit Posted(bounties.length - 1, msg.sender, msg.value);
        return bounties.length - 1;
    }
    function submit(uint256 id) external {
        BountyItem storage b = bounties[id];
        require(!b.approved && !b.cancelled, "Not open");
        require(b.claimant == address(0), "Already claimed");
        b.claimant = msg.sender;
        emit Submitted(id, msg.sender);
    }
    function approve(uint256 id) external {
        BountyItem storage b = bounties[id];
        require(msg.sender == b.poster || msg.sender == owner, "Unauthorized");
        require(b.claimant != address(0), "No claimant");
        require(!b.approved, "Already approved");
        b.approved = true;
        payable(b.claimant).transfer(b.reward);
        emit Approved(id, b.claimant, b.reward);
    }
    function cancel(uint256 id) external {
        BountyItem storage b = bounties[id];
        require(msg.sender == b.poster, "Not poster");
        require(!b.approved, "Already approved");
        b.cancelled = true;
        payable(b.poster).transfer(b.reward);
        emit Cancelled(id);
    }
    function bountyCount() external view returns (uint256) { return bounties.length; }
}