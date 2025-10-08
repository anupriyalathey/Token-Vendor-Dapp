// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading

import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";

contract Vendor is Ownable {
    event BuyTokens(address buyer, uint256 amountOfETH, uint256 amountOfTokens);
    event withdrawn(address taker, uint amountTaken);
    event TokenBuyBack(address buyer, uint amountOfTokens, uint amountOfETH);


    YourToken public yourToken;
    uint256 public constant tokensPerEth = 100;


    constructor(address tokenAddress) Ownable(msg.sender) {
        yourToken = YourToken(tokenAddress);
    }

    // ToDo: create a payable buyTokens() function:
    function buyTokens() public payable {
        require(msg.value>0, "ERC20InsufficientBalance");
        uint256 tokenAmount = msg.value * tokensPerEth;
        yourToken.transfer(msg.sender, tokenAmount);
        emit BuyTokens(msg.sender, msg.value, tokenAmount);
    }

    // ToDo: create a withdraw() function that lets the owner withdraw ETH
    function withdraw() onlyOwner public payable {
        uint amount = address(this).balance;
        require(amount > 0, "No ether in balance");
        address _owner = owner();
        (bool sent, ) = _owner.call{value: amount}("");
        require(sent, "Failed to withdraw");
        emit withdrawn(_owner, amount);
    }

    // ToDo: create a sellTokens(uint256 _amount) function:
    function sellTokens(uint256 _amount) public payable {
        address sendTo = address(this);
        uint256 tokenAmount = _amount / tokensPerEth; 
        require(yourToken.balanceOf(msg.sender) >= _amount, "Insufficient tokens");
        require(yourToken.transferFrom(msg.sender, sendTo, _amount));
        (bool success, ) = payable(msg.sender).call{value: tokenAmount}("");
        require(success, "Failed");
        emit TokenBuyBack(msg.sender, _amount, msg.value);
    }
}
