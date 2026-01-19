// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract IBT is ERC20, Ownable {
    event TokensBurned(address indexed user, uint256 amount, string suiAddress);

    constructor() ERC20("Inter-Blockchain Token", "IBT") Ownable(msg.sender) {}

    function mint(address to, uint256 amount) public onlyOwner {
        _mint(to, amount);
    }

    function burn(uint256 amount) public {
        _burn(msg.sender, amount);
    }

    function bridgeToSui(uint256 amount, string memory suiAddress) public {
        _burn(msg.sender, amount); // Burn tokens on ETH
        emit TokensBurned(msg.sender, amount, suiAddress); // Emit event for Relayer
    }
}