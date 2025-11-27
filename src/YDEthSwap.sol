// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import { Ownable } from "@openzeppelin/contracts/access/Ownable.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import { ReentrancyGuard } from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract YDEthSwap is Ownable, ReentrancyGuard {
  IERC20 public immutable YD_TOKEN;

  // 1 ETH 兑换多少 YDToken
  uint256 public YDPerEth;

  bool public isActive;

  event RateUpdated(uint256 oldRate, uint256 newRate);
  event Swapped(address indexed user, uint256 ydIn, uint256 ethOut);
  event Paused();
  event Unpaused();
  event EthDeposited(address indexed from, uint256 amount);
  event EthWithdrawn(address indexed to, uint256 amount);

  constructor(address _ydToken, uint256 _ydPerEth) Ownable(msg.sender) {
    require(_ydToken != address(0), "invalid token");
    require(_ydPerEth > 0, "invalid rate");

    YD_TOKEN = IERC20(_ydToken);
    YDPerEth = _ydPerEth;
    isActive = true;
  }

  //* 管理员功能
  // 设置新的汇率
  function setRate(uint256 _ydPerEth) external onlyOwner {
    require(_ydPerEth > 0, "invalid rate");
    uint256 old = YDPerEth;
    YDPerEth = _ydPerEth;
    emit RateUpdated(old, _ydPerEth);
  }

  // 暂停兑换
  function pause() external onlyOwner {
    isActive = false;
    emit Paused();
  }

  // 恢复兑换
  function unpause() external onlyOwner {
    isActive = true;
    emit Unpaused();
  }

  // 质押
  function depositETH() external payable onlyOwner {
    require(msg.value > 0, "no eth");
    emit EthDeposited(msg.sender, msg.value);
  }

  // 提现
  function withdrawETH(uint256 amount) external onlyOwner {
    require(amount > 0, "zero amount");
    require(address(this).balance >= amount, "insufficient balance");
    (bool success,) = msg.sender.call{value: amount}("");
    require(success, "failed to withdraw");
    emit EthWithdrawn(msg.sender, amount);
  }

  //* 查询辅助
  // 计算能换多少个 ETH
  function getEthAmountOut(uint256 ydAmount) public view returns (uint256) {
    require(ydAmount > 0, "zero amount");
    return (ydAmount * 1 ether) / YDPerEth;
  }

  //* 用户兑换逻辑
  // 用 YD 换 ETH
  function swapYDForEth(uint256 ydAmount) external nonReentrant {
    require(isActive, "swap paused");
    require(ydAmount > 0, "zero amount");

    uint256 ethOut = getEthAmountOut(ydAmount);
    require(ethOut > 0, "too few YD");
    require(address(this).balance >= ethOut, "insufficient balance");

    // 1.从用户账户扣除 YD
    bool ok = YD_TOKEN.transferFrom(msg.sender, address(this), ydAmount);
    require(ok, "YD transfer failed");

    // 2. 向用户发送 ETH
    (bool success,) = msg.sender.call{value: ethOut}("");
    require(success, "ETH transfer failed");

    emit Swapped(msg.sender, ydAmount, ethOut);
  }

  // 允许合约通过普通转账接收 ETH
  receive() external payable {
    emit EthDeposited(msg.sender, msg.value);
  }
}
