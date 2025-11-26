// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import { Test } from "forge-std/Test.sol";
import { YDToken } from "../src/YDToken.sol";

contract YDTokenTest is Test {
  YDToken public token;
  address public owner;
  address public alice;
  address public bob;

  function setUp() public {
    owner = address(this);
    alice = address(0x1);
    bob = address(0x2);
    token = new YDToken();
  }

  // 检查初始供应是否正确、且都在部署者手里
  function testInitialSupplyToDeployer() public view {
    uint256 expected = 1_000_000;

    assertEq(token.decimals(), 0);
    assertEq(token.totalSupply(), expected);
    assertEq(token.balanceOf(owner), expected);
  }

  // 测试转账
  function testTransfer() public {
    uint256 amount = 100;
    bool success = token.transfer(alice, amount);

    assertTrue(success);
    assertEq(token.balanceOf(alice), amount);
    assertEq(token.balanceOf(owner), 1_000_000 - amount);
  }

  // 测试转账后余额更新
  function testTransferUpdatesBalances() public {
    uint256 amount = 500;
    uint256 initialBalance = token.balanceOf(owner);
    bool success = token.transfer(alice, amount);

    assertTrue(success);
    assertEq(token.balanceOf(owner), initialBalance - amount);
    assertEq(token.balanceOf(alice), amount);
  }

  // 测试 approve 和 transferFrom
  function testApproveAndTransferFrom() public {
    uint256 amount = 200;
    token.approve(alice, amount);
    
    assertEq(token.allowance(owner, alice), amount);
    
    vm.prank(alice);
    bool success = token.transferFrom(owner, bob, amount);

    assertTrue(success);
    assertEq(token.balanceOf(bob), amount);
    assertEq(token.balanceOf(owner), 1_000_000 - amount);
    assertEq(token.allowance(owner, alice), 0);
  }

  // 测试 mint 功能（仅 owner）
  function testMint() public {
    uint256 mintAmount = 500;
    uint256 initialSupply = token.totalSupply();
    uint256 aliceInitialBalance = token.balanceOf(alice);
    
    token.mint(alice, mintAmount);

    assertEq(token.totalSupply(), initialSupply + mintAmount);
    assertEq(token.balanceOf(alice), aliceInitialBalance + mintAmount);
  }

  // 测试非 owner 不能 mint
  function testMintOnlyOwner() public {
    uint256 mintAmount = 500;
    
    vm.prank(alice);
    vm.expectRevert();
    token.mint(bob, mintAmount);
  }

  // 测试 burn 功能（任何人都可以销毁自己的代币）
  function testBurn() public {
    uint256 burnAmount = 100;
    uint256 initialBalance = token.balanceOf(owner);
    uint256 initialSupply = token.totalSupply();
    
    token.burn(burnAmount);
    
    assertEq(token.balanceOf(owner), initialBalance - burnAmount);
    assertEq(token.totalSupply(), initialSupply - burnAmount);
  }

  // 测试用户不能销毁超过自己余额的代币
  function testBurnInsufficientBalance() public {
    uint256 burnAmount = 1_000_001; // 超过总供应量
    
    vm.expectRevert();
    token.burn(burnAmount);
  }

  // 测试 burnFrom 功能（仅 owner）
  function testBurnFrom() public {
    uint256 transferAmount = 300;
    uint256 burnAmount = 100;
    
    // 先给 alice 转一些代币
    bool success = token.transfer(alice, transferAmount);

    assertTrue(success);

    uint256 aliceBalance = token.balanceOf(alice);
    uint256 initialSupply = token.totalSupply();
    
    // owner 可以销毁 alice 的代币
    token.burnFrom(alice, burnAmount);
    
    assertEq(token.balanceOf(alice), aliceBalance - burnAmount);
    assertEq(token.totalSupply(), initialSupply - burnAmount);
  }

  // 测试非 owner 不能使用 burnFrom
  function testBurnFromOnlyOwner() public {
    uint256 transferAmount = 300;
    uint256 burnAmount = 100;
    
    bool success = token.transfer(alice, transferAmount);
    assertTrue(success);
    
    vm.prank(bob);
    vm.expectRevert();
    token.burnFrom(alice, burnAmount);
  }

  // 测试 owner 不能销毁超过账户余额的代币
  function testBurnFromInsufficientBalance() public {
    uint256 transferAmount = 100;
    uint256 burnAmount = 200; // 超过 alice 的余额
    
    bool success = token.transfer(alice, transferAmount);
    assertTrue(success);
    
    vm.expectRevert();
    token.burnFrom(alice, burnAmount);
  }

  // 测试代币名称和符号
  function testTokenNameAndSymbol() public view {
    assertEq(token.name(), "YDToken");
    assertEq(token.symbol(), "YD");
  }

  // 测试 decimals 始终返回 0
  function testDecimals() public view {
    assertEq(token.decimals(), 0);
  }
}
