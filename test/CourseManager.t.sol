// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import { Test } from "forge-std/Test.sol";
import { CourseManager } from "../src/CourseManager.sol";
import { YDToken } from "../src/YDToken.sol";

contract CourseManagerTest is Test {
  CourseManager public manager;
  YDToken public token;

  address public author = address(0xA11CE);
  address public user = address(0xB0B);

  uint256 public constant PRICE = 10;
  string public constant METADATA = "ipfs://course-1";

  function setUp() public {
    token = new YDToken();
    manager = new CourseManager(address(token));
  }

  // ===== Constructor =====

  function testConstructorRevertsOnZeroToken() public {
    vm.expectRevert("CourseManager: invalid YD Token address");
    new CourseManager(address(0));
  }

  // ===== createCourse =====

  function testCreateCourse() public {
    vm.prank(author);
    vm.expectEmit(true, true, false, true);
    emit CourseManager.CourseCreated(1, author, PRICE, METADATA);

    uint256 courseId = manager.createCourse(PRICE, METADATA);

    CourseManager.Course memory course = manager.getCourse(courseId);
    assertEq(courseId, 1);
    assertEq(course.id, 1);
    assertEq(course.author, author);
    assertEq(course.price, PRICE);
    assertEq(course.metadataUri, METADATA);
    assertTrue(course.active);
    assertEq(manager.nextCourseId(), 2);
  }

  function testCreateCourseRevertsOnZeroPrice() public {
    vm.prank(author);
    vm.expectRevert("CourseManager: price must be greater than 0");
    manager.createCourse(0, METADATA);
  }

  function testCreateCourseRevertsOnEmptyMetadata() public {
    vm.prank(author);
    vm.expectRevert("CourseManager: metadata URI cannot be empty");
    manager.createCourse(PRICE, "");
  }

  // ===== updateCoursePrice =====

  function testUpdateCoursePrice() public {
    uint256 courseId = _createCourseAsAuthor();
    uint256 newPrice = 20;

    vm.prank(author);
    vm.expectEmit(true, false, false, true);
    emit CourseManager.CoursePriceUpdated(courseId, PRICE, newPrice);

    manager.updateCoursePrice(courseId, newPrice);
    CourseManager.Course memory course = manager.getCourse(courseId);
    assertEq(course.price, newPrice);
  }

  function testUpdateCoursePriceOnlyAuthor() public {
    uint256 courseId = _createCourseAsAuthor();

    vm.prank(user);
    vm.expectRevert("CourseManager: only author can update price");
    manager.updateCoursePrice(courseId, 20);
  }

  function testUpdateCoursePriceRevertsOnZero() public {
    uint256 courseId = _createCourseAsAuthor();

    vm.prank(author);
    vm.expectRevert("CourseManager: price must be greater than 0");
    manager.updateCoursePrice(courseId, 0);
  }

  function testUpdateCoursePriceRevertsForMissingCourse() public {
    vm.prank(author);
    vm.expectRevert("CourseManager: course does not exist");
    manager.updateCoursePrice(999, 20);
  }

  // ===== setCourseActive =====

  function testSetCourseActive() public {
    uint256 courseId = _createCourseAsAuthor();

    vm.prank(author);
    vm.expectEmit(true, false, false, true);
    emit CourseManager.CourseActiveStatusChanged(courseId, false);
    manager.setCourseActive(courseId, false);

    CourseManager.Course memory course = manager.getCourse(courseId);
    assertFalse(course.active);
  }

  function testSetCourseActiveOnlyAuthor() public {
    uint256 courseId = _createCourseAsAuthor();

    vm.prank(user);
    vm.expectRevert("CourseManager: only author can change status");
    manager.setCourseActive(courseId, false);
  }

  function testSetCourseActiveRevertsForMissingCourse() public {
    vm.prank(author);
    vm.expectRevert("CourseManager: course does not exist");
    manager.setCourseActive(42, false);
  }

  // ===== purchase =====

  function testPurchase() public {
    uint256 courseId = _createCourseAsAuthor();
    _fundUser(user, PRICE);

    vm.prank(user);
    token.approve(address(manager), PRICE);

    vm.prank(user);
    vm.expectEmit(true, true, false, true);
    emit CourseManager.CoursePurchased(user, courseId, PRICE);

    manager.purchase(courseId);

    assertTrue(manager.hasUserPurchased(user, courseId));

    uint256[] memory purchases = manager.getUserPurchasedCourses(user);
    assertEq(purchases.length, 1);
    assertEq(purchases[0], courseId);

    assertEq(manager.courseBalance(courseId), PRICE);
    assertEq(manager.authorBalance(author), PRICE);
    assertEq(token.balanceOf(address(manager)), PRICE);
    assertEq(token.balanceOf(user), 0);
  }

  function testPurchaseRevertsIfInactive() public {
    uint256 courseId = _createCourseAsAuthor();
    vm.prank(author);
    manager.setCourseActive(courseId, false);

    _fundUser(user, PRICE);
    vm.prank(user);
    token.approve(address(manager), PRICE);

    vm.prank(user);
    vm.expectRevert("CourseManager: course is not active");
    manager.purchase(courseId);
  }

  function testPurchaseRevertsIfAlreadyBought() public {
    uint256 courseId = _createCourseAsAuthor();
    _fundUser(user, PRICE);
    vm.prank(user);
    token.approve(address(manager), PRICE);

    vm.prank(user);
    manager.purchase(courseId);

    _fundUser(user, PRICE); // top up for second attempt
    vm.prank(user);
    token.approve(address(manager), PRICE);

    vm.prank(user);
    vm.expectRevert("CourseManager: already purchased");
    manager.purchase(courseId);
  }

  function testPurchaseRevertsForMissingCourse() public {
    _fundUser(user, PRICE);
    vm.prank(user);
    token.approve(address(manager), PRICE);

    vm.prank(user);
    vm.expectRevert("CourseManager: course does not exist");
    manager.purchase(1234);
  }

  // ===== withdrawYD =====

  function testWithdrawYD() public {
    uint256 courseId = _createCourseAsAuthor();
    _fundUser(user, PRICE);
    vm.prank(user);
    token.approve(address(manager), PRICE);
    vm.prank(user);
    manager.purchase(courseId);

    uint256 withdrawAmount = 6;
    vm.prank(author);
    vm.expectEmit(true, false, false, true);
    emit CourseManager.AuthorWithdrawn(author, withdrawAmount);
    manager.withdrawYD(withdrawAmount);

    assertEq(manager.authorBalance(author), PRICE - withdrawAmount);
    assertEq(token.balanceOf(author), withdrawAmount);
    assertEq(token.balanceOf(address(manager)), PRICE - withdrawAmount);
  }

  function testWithdrawYDRevertsOnZero() public {
    vm.prank(author);
    vm.expectRevert("CourseManager: amount must be greater than 0");
    manager.withdrawYD(0);
  }

  function testWithdrawYDRevertsOnInsufficientBalance() public {
    uint256 courseId = _createCourseAsAuthor();
    _fundUser(user, PRICE);
    vm.prank(user);
    token.approve(address(manager), PRICE);
    vm.prank(user);
    manager.purchase(courseId);

    vm.prank(author);
    vm.expectRevert("CourseManager: insufficient balance");
    manager.withdrawYD(PRICE + 1);
  }

  // ===== Helpers =====

  function _createCourseAsAuthor() internal returns (uint256) {
    vm.prank(author);
    return manager.createCourse(PRICE, METADATA);
  }

  function _fundUser(address wallet, uint256 amount) internal {
    token.mint(wallet, amount);
  }
}
