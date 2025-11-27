// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import { Test } from "forge-std/Test.sol";
import { YDToken } from "../src/YDToken.sol";
import { YDEthSwap } from "../src/YDEthSwap.sol";

// Helper contract to test reentrancy
contract ReentrancyAttacker {
  YDEthSwap public swap;
  YDToken public token;
  bool public attacking;

  constructor(address _swap, address _token) {
    swap = YDEthSwap(payable(_swap));
    token = YDToken(_token);
  }

  function attack() external {
    attacking = true;
    uint256 amount = 1000;
    swap.swapYDForEth(amount);
  }

  receive() external payable {
    if (attacking) {
      attacking = false;
      // Try to reenter
      swap.swapYDForEth(1000);
    }
  }
}

contract YDEthSwapTest is Test {
  YDToken public token;
  YDEthSwap public swap;
  address public owner;
  address public alice;
  address public bob;

  uint256 public constant INITIAL_RATE = 1000; // 1 ETH = 1000 YD

  function setUp() public {
    owner = address(this);
    alice = address(0x1);
    bob = address(0x2);

    // 部署 YDToken
    token = new YDToken();
    
    // 部署 YDEthSwap
    swap = new YDEthSwap(address(token), INITIAL_RATE);
  }

  // ========== Constructor Tests ==========

  function testConstructor() public view {
    assertEq(address(swap.YD_TOKEN()), address(token));
    assertEq(swap.YDPerEth(), INITIAL_RATE);
    assertEq(swap.isActive(), true);
    assertEq(swap.owner(), owner);
  }

  function testConstructorRevertsOnZeroToken() public {
    vm.expectRevert("invalid token");
    new YDEthSwap(address(0), INITIAL_RATE);
  }

  function testConstructorRevertsOnZeroRate() public {
    vm.expectRevert("invalid rate");
    new YDEthSwap(address(token), 0);
  }

  // ========== setRate Tests ==========

  function testSetRate() public {
    uint256 newRate = 2000;
    uint256 oldRate = swap.YDPerEth();

    vm.expectEmit(true, false, false, true);
    emit YDEthSwap.RateUpdated(oldRate, newRate);

    swap.setRate(newRate);
    assertEq(swap.YDPerEth(), newRate);
  }

  function testSetRateOnlyOwner() public {
    vm.prank(alice);
    vm.expectRevert();
    swap.setRate(2000);
  }

  function testSetRateRevertsOnZero() public {
    vm.expectRevert("invalid rate");
    swap.setRate(0);
  }

  // ========== pause/unpause Tests ==========

  function testPause() public {
    vm.expectEmit(false, false, false, true);
    emit YDEthSwap.Paused();

    swap.pause();
    assertEq(swap.isActive(), false);
  }

  function testUnpause() public {
    swap.pause();
    
    vm.expectEmit(false, false, false, true);
    emit YDEthSwap.Unpaused();

    swap.unpause();
    assertEq(swap.isActive(), true);
  }

  function testPauseOnlyOwner() public {
    vm.prank(alice);
    vm.expectRevert();
    swap.pause();
  }

  function testUnpauseOnlyOwner() public {
    swap.pause();
    
    vm.prank(alice);
    vm.expectRevert();
    swap.unpause();
  }

  // ========== depositETH Tests ==========

  function testDepositETH() public {
    uint256 amount = 1 ether;
    
    vm.expectEmit(true, false, false, true);
    emit YDEthSwap.EthDeposited(owner, amount);

    swap.depositETH{value: amount}();
    assertEq(address(swap).balance, amount);
  }

  function testDepositETHOnlyOwner() public {
    vm.prank(alice);
    vm.expectRevert();
    swap.depositETH{value: 1 ether}();
  }

  function testDepositETHRevertsOnZero() public {
    vm.expectRevert("no eth");
    swap.depositETH();
  }

  function testReceive() public {
    uint256 amount = 1 ether;
    
    vm.expectEmit(true, false, false, true);
    emit YDEthSwap.EthDeposited(alice, amount);

    vm.prank(alice);
    (bool success,) = address(swap).call{value: amount}("");
    assertTrue(success);
    assertEq(address(swap).balance, amount);
  }

  // ========== withdrawETH Tests ==========

  function testWithdrawETH() public {
    uint256 depositAmount = 5 ether;
    uint256 withdrawAmount = 2 ether;
    
    swap.depositETH{value: depositAmount}();
    
    uint256 ownerBalanceBefore = owner.balance;
    
    vm.expectEmit(true, false, false, true);
    emit YDEthSwap.EthWithdrawn(owner, withdrawAmount);

    swap.withdrawETH(withdrawAmount);
    
    assertEq(address(swap).balance, depositAmount - withdrawAmount);
    assertEq(owner.balance, ownerBalanceBefore + withdrawAmount);
  }

  function testWithdrawETHOnlyOwner() public {
    swap.depositETH{value: 1 ether}();
    
    vm.prank(alice);
    vm.expectRevert();
    swap.withdrawETH(0.5 ether);
  }

  function testWithdrawETHRevertsOnZero() public {
    vm.expectRevert("zero amount");
    swap.withdrawETH(0);
  }

  function testWithdrawETHRevertsOnInsufficientBalance() public {
    swap.depositETH{value: 1 ether}();
    
    vm.expectRevert("insufficient balance");
    swap.withdrawETH(2 ether);
  }

  // ========== getEthAmountOut Tests ==========

  function testGetEthAmountOut() public view {
    uint256 ydAmount = 1000;
    uint256 expectedEth = (ydAmount * 1 ether) / INITIAL_RATE;
    
    assertEq(swap.getEthAmountOut(ydAmount), expectedEth);
    assertEq(swap.getEthAmountOut(ydAmount), 1 ether);
  }

  function testGetEthAmountOutWithDifferentRate() public {
    swap.setRate(2000); // 1 ETH = 2000 YD
    
    uint256 ydAmount = 2000;
    uint256 expectedEth = (ydAmount * 1 ether) / 2000;
    
    assertEq(swap.getEthAmountOut(ydAmount), expectedEth);
    assertEq(swap.getEthAmountOut(ydAmount), 1 ether);
  }

  function testGetEthAmountOutRevertsOnZero() public {
    vm.expectRevert("zero amount");
    swap.getEthAmountOut(0);
  }

  function testGetEthAmountOutRoundsDown() public view {
    uint256 ydAmount = 500; // Should give 0.5 ETH
    uint256 expectedEth = (500 * 1 ether) / INITIAL_RATE;
    
    assertEq(swap.getEthAmountOut(ydAmount), expectedEth);
    assertEq(swap.getEthAmountOut(ydAmount), 0.5 ether);
  }

  // ========== swapYDForEth Tests ==========

  function testSwapYDForEth() public {
    // Setup: Give alice tokens and approve swap contract
    uint256 aliceTokens = 2000;
    token.transfer(alice, aliceTokens);
    
    vm.prank(alice);
    bool approveSuccess = token.approve(address(swap), aliceTokens);
    require(approveSuccess, "Approve failed");

    // Deposit ETH to swap contract
    uint256 swapEthBalance = 2 ether;
    swap.depositETH{value: swapEthBalance}();

    // Alice swaps 1000 YD for 1 ETH
    uint256 swapAmount = 1000;
    uint256 expectedEthOut = swap.getEthAmountOut(swapAmount);
    
    uint256 aliceEthBefore = alice.balance;
    uint256 aliceTokenBefore = token.balanceOf(alice);
    uint256 swapEthBefore = address(swap).balance;
    uint256 swapTokenBefore = token.balanceOf(address(swap));

    vm.expectEmit(true, false, false, true);
    emit YDEthSwap.Swapped(alice, swapAmount, expectedEthOut);

    vm.prank(alice);
    swap.swapYDForEth(swapAmount);

    // Check balances
    assertEq(token.balanceOf(alice), aliceTokenBefore - swapAmount);
    assertEq(token.balanceOf(address(swap)), swapTokenBefore + swapAmount);
    assertEq(alice.balance, aliceEthBefore + expectedEthOut);
    assertEq(address(swap).balance, swapEthBefore - expectedEthOut);
  }

  function testSwapYDForEthRevertsWhenPaused() public {
    swap.pause();
    
    vm.prank(alice);
    vm.expectRevert("swap paused");
    swap.swapYDForEth(1000);
  }

  function testSwapYDForEthRevertsOnZeroAmount() public {
    vm.prank(alice);
    vm.expectRevert("zero amount");
    swap.swapYDForEth(0);
  }

  function testSwapYDForEthRevertsOnInsufficientEthBalance() public {
    uint256 aliceTokens = 1000;
    token.transfer(alice, aliceTokens);
    
    vm.prank(alice);
    token.approve(address(swap), aliceTokens);

    // Don't deposit enough ETH
    swap.depositETH{value: 0.5 ether}();

    vm.prank(alice);
    vm.expectRevert("insufficient balance");
    swap.swapYDForEth(1000);
  }

  function testSwapYDForEthRevertsOnInsufficientTokenBalance() public {
    uint256 aliceTokens = 500; // Less than swap amount
    token.transfer(alice, aliceTokens);
    
    vm.prank(alice);
    token.approve(address(swap), aliceTokens);

    swap.depositETH{value: 1 ether}();

    vm.prank(alice);
    vm.expectRevert("YD transfer failed");
    swap.swapYDForEth(1000);
  }

  function testSwapYDForEthRevertsOnInsufficientAllowance() public {
    uint256 aliceTokens = 2000;
    token.transfer(alice, aliceTokens);
    
    // Don't approve enough
    vm.prank(alice);
    token.approve(address(swap), 500);

    swap.depositETH{value: 1 ether}();

    vm.prank(alice);
    vm.expectRevert("YD transfer failed");
    swap.swapYDForEth(1000);
  }

  function testSwapYDForEthRevertsOnZeroEthOut() public {
    // Set a very high rate so small amount gives zero ETH
    swap.setRate(type(uint256).max);
    
    uint256 aliceTokens = 1000;
    token.transfer(alice, aliceTokens);
    
    vm.prank(alice);
    token.approve(address(swap), aliceTokens);

    swap.depositETH{value: 1 ether}();

    vm.prank(alice);
    vm.expectRevert("too few YD");
    swap.swapYDForEth(1);
  }

  function testSwapYDForEthMultipleSwaps() public {
    // Setup
    uint256 aliceTokens = 5000;
    uint256 bobTokens = 3000;
    token.transfer(alice, aliceTokens);
    token.transfer(bob, bobTokens);
    
    vm.prank(alice);
    token.approve(address(swap), aliceTokens);
    
    vm.prank(bob);
    token.approve(address(swap), bobTokens);

    swap.depositETH{value: 10 ether}();

    // Alice swaps 1000 YD
    vm.prank(alice);
    swap.swapYDForEth(1000);
    assertEq(token.balanceOf(alice), 4000);
    assertEq(alice.balance, 1 ether);

    // Bob swaps 2000 YD
    vm.prank(bob);
    swap.swapYDForEth(2000);
    assertEq(token.balanceOf(bob), 1000);
    assertEq(bob.balance, 2 ether);

    // Check contract balances
    assertEq(token.balanceOf(address(swap)), 3000);
    assertEq(address(swap).balance, 7 ether);
  }

  // ========== Reentrancy Protection Test ==========

  function testReentrancyProtection() public {
    // Deploy attacker contract
    ReentrancyAttacker attacker = new ReentrancyAttacker(address(swap), address(token));
    
    // Give attacker tokens and approve
    uint256 attackerTokens = 2000;
    token.transfer(address(attacker), attackerTokens);
    
    vm.prank(address(attacker));
    token.approve(address(swap), attackerTokens);

    swap.depositETH{value: 5 ether}();

    // Attack should fail due to reentrancy guard
    vm.prank(address(attacker));
    vm.expectRevert();
    attacker.attack();
  }

  // ========== Integration Tests ==========

  function testFullFlow() public {
    // 1. Owner deposits ETH
    swap.depositETH{value: 10 ether}();
    assertEq(address(swap).balance, 10 ether);

    // 2. Owner updates rate
    swap.setRate(2000);
    assertEq(swap.YDPerEth(), 2000);

    // 3. Users get tokens and approve
    uint256 aliceTokens = 4000;
    token.transfer(alice, aliceTokens);
    vm.prank(alice);
    token.approve(address(swap), aliceTokens);

    // 4. Alice swaps
    vm.prank(alice);
    swap.swapYDForEth(2000);
    assertEq(alice.balance, 1 ether);
    assertEq(token.balanceOf(alice), 2000);

    // 5. Owner pauses
    swap.pause();
    assertEq(swap.isActive(), false);

    // 6. Bob tries to swap but fails
    token.transfer(bob, 2000);
    vm.prank(bob);
    token.approve(address(swap), 2000);
    
    vm.prank(bob);
    vm.expectRevert("swap paused");
    swap.swapYDForEth(2000);

    // 7. Owner unpauses
    swap.unpause();
    assertEq(swap.isActive(), true);

    // 8. Bob can now swap
    vm.prank(bob);
    swap.swapYDForEth(2000);
    assertEq(bob.balance, 1 ether);

    // 9. Owner withdraws ETH
    uint256 withdrawAmount = 5 ether;
    uint256 ownerBalanceBefore = owner.balance;
    swap.withdrawETH(withdrawAmount);
    assertEq(owner.balance, ownerBalanceBefore + withdrawAmount);
    assertEq(address(swap).balance, 10 ether - 2 ether - withdrawAmount);
  }
}

