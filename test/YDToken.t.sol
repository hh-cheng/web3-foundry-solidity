// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import { Test } from "forge-std/Test.sol";
import { YDToken } from "../src/YDToken.sol";

contract YDTokenTest is Test {
  YDToken public token;

  function setUp() public {
    token = new YDToken();
  }

  // 检查初始供应是否正确、且都在部署者手里
  function testInitialSupplyToDeployer() public view {
    uint256 expected = 1_000_000;

    assertEq(token.decimals(), 0);
    assertEq(token.totalSupply(), expected);
    assertEq(token.balanceOf(address(this)), expected);
  }

  // 测试转账
  function testTransfer() public {
    address alice = address(0x1);

    uint256 amount = 100;
    bool success = token.transfer(alice, amount);

    assertTrue(success);
    assertEq(token.balanceOf(alice), amount);
  }
}
