// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import { YDToken } from "./YDToken.sol";

contract YDFaucet {
  YDToken public token;
  uint256 public amountPerClaim = 1000;
  mapping(address => bool) public hasClaimed;

  event Claimed(bool success, address indexed user, uint256 amount);

  // 传入 YDToken 部署地址
  constructor(address _token)  {
    token = YDToken(_token);
  }

  function claim() external {
    // 同一个账户不能重复领取
    require(!hasClaimed[msg.sender], "Already claimed");
    hasClaimed[msg.sender] = true;
    // 要有余额才能放水
    require(token.balanceOf(address(this)) >= amountPerClaim, "Insufficient balance");
    bool success = token.transfer(msg.sender, amountPerClaim);
    emit Claimed(success, msg.sender, amountPerClaim);
  }
}
