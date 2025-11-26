// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import { Test } from "forge-std/Test.sol";
import { YDToken } from "../src/YDToken.sol";
import { YDFaucet } from "../src/YDFaucet.sol";

contract YDFaucetTest is Test {
  YDToken public token;
  YDFaucet public faucet;
  address public owner;
  address public alice;
  address public bob;
  address public charlie;

  function setUp() public {
    owner = address(this);
    alice = address(0x1);
    bob = address(0x2);
    charlie = address(0x3);

    // 部署 YDToken
    token = new YDToken();
    
    // 部署 YDFaucet
    faucet = new YDFaucet(address(token));

    // 给 faucet 转一些代币用于放水
    uint256 faucetBalance = 10_000;
    bool success = token.transfer(address(faucet), faucetBalance);
    require(success, "Transfer failed");
  }

  // 测试初始状态
  function testInitialState() public view {
    assertEq(address(faucet.token()), address(token));
    assertEq(faucet.amountPerClaim(), 1000);
    assertEq(faucet.hasClaimed(alice), false);
    assertEq(faucet.hasClaimed(bob), false);
  }

  // 测试成功领取
  function testClaim() public {
    uint256 aliceBalanceBefore = token.balanceOf(alice);
    uint256 faucetBalanceBefore = token.balanceOf(address(faucet));

    vm.prank(alice);
    faucet.claim();

    assertEq(token.balanceOf(alice), aliceBalanceBefore + faucet.amountPerClaim());
    assertEq(token.balanceOf(address(faucet)), faucetBalanceBefore - faucet.amountPerClaim());
    assertEq(faucet.hasClaimed(alice), true);
  }

  // 测试领取事件
  function testClaimEmitsEvent() public {
    vm.expectEmit(true, false, false, true);
    emit YDFaucet.Claimed(true, alice, 1000);

    vm.prank(alice);
    faucet.claim();
  }

  // 测试不能重复领取
  function testCannotClaimTwice() public {
    vm.prank(alice);
    faucet.claim();

    vm.prank(alice);
    vm.expectRevert("Already claimed");
    faucet.claim();
  }

  // 测试多个用户都可以领取
  function testMultipleUsersCanClaim() public {
    uint256 faucetBalanceBefore = token.balanceOf(address(faucet));

    vm.prank(alice);
    faucet.claim();
    assertEq(faucet.hasClaimed(alice), true);
    assertEq(token.balanceOf(alice), 1000);

    vm.prank(bob);
    faucet.claim();
    assertEq(faucet.hasClaimed(bob), true);
    assertEq(token.balanceOf(bob), 1000);

    vm.prank(charlie);
    faucet.claim();
    assertEq(faucet.hasClaimed(charlie), true);
    assertEq(token.balanceOf(charlie), 1000);

    // 检查 faucet 余额减少了 3000
    assertEq(token.balanceOf(address(faucet)), faucetBalanceBefore - 3000);
  }

  // 测试余额不足时不能领取 - 通过多次领取耗尽余额
  function testInsufficientBalance() public {
    // 先让多个用户领取，耗尽 faucet 的余额
    // faucet 初始有 10_000，amountPerClaim 是 1000，所以可以领取 10 次
    for (uint256 i = 0; i < 10; i++) {
      // casting to 'uint160' is safe because we're only adding small values (0-9) to 0x100
      // forge-lint: disable-next-line(unsafe-typecast)
      address user = address(uint160(0x100 + i));
      vm.prank(user);
      faucet.claim();
    }

    // 现在 faucet 应该没有余额了（10_000 - 10 * 1000 = 0）
    assertEq(token.balanceOf(address(faucet)), 0);

    // 第 11 个用户尝试领取应该失败
    address user11 = address(0x200);
    vm.prank(user11);
    vm.expectRevert("Insufficient balance");
    faucet.claim();
  }

  // 测试余额不足的具体场景 - 创建一个余额不足的 faucet
  function testInsufficientBalanceSpecific() public {
    // 创建一个新的 faucet，只给它很少的代币
    YDFaucet newFaucet = new YDFaucet(address(token));
    uint256 insufficientAmount = faucet.amountPerClaim() - 1; // 999，小于 1000
    bool success = token.transfer(address(newFaucet), insufficientAmount);
    require(success, "Transfer failed");

    // 尝试领取应该失败
    vm.prank(alice);
    vm.expectRevert("Insufficient balance");
    newFaucet.claim();
  }

  // 测试 hasClaimed 映射正确更新
  function testHasClaimedMapping() public {
    assertEq(faucet.hasClaimed(alice), false);
    assertEq(faucet.hasClaimed(bob), false);

    vm.prank(alice);
    faucet.claim();

    assertEq(faucet.hasClaimed(alice), true);
    assertEq(faucet.hasClaimed(bob), false);

    vm.prank(bob);
    faucet.claim();

    assertEq(faucet.hasClaimed(alice), true);
    assertEq(faucet.hasClaimed(bob), true);
  }

  // 测试 amountPerClaim 的值
  function testAmountPerClaim() public view {
    assertEq(faucet.amountPerClaim(), 1000);
  }

  // 测试 token 地址正确设置
  function testTokenAddress() public view {
    assertEq(address(faucet.token()), address(token));
  }
}

