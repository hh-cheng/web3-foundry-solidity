// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import { Ownable } from "@openzeppelin/contracts/access/Ownable.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import { ReentrancyGuard } from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title CourseManager
 * @notice Manages course creation, purchases, and author payouts
 * @dev Uses YD Token (ERC20) for course purchases
 */
contract CourseManager is Ownable, ReentrancyGuard {
  // Course structure
  struct Course {
    uint256 id;
    address author;
    uint256 price;        // Price in YD Token (0 decimals)
    string metadataUri;   // Course metadata URI
    bool active;          // Whether course is active/available
  }

  // YD Token contract
  IERC20 public immutable ydToken;

  // Course storage
  mapping(uint256 => Course) public courses;
  uint256 public nextCourseId;

  // Purchase tracking
  mapping(address => mapping(uint256 => bool)) public hasPurchased;
  mapping(address => uint256[]) public userPurchasedCourses;

  // Balance tracking
  mapping(uint256 => uint256) public courseBalance;  // Total balance per course
  mapping(address => uint256) public authorBalance;   // Total balance per author

  // Events
  event CourseCreated(
    uint256 indexed courseId,
    address indexed author,
    uint256 price,
    string metadataUri
  );

  event CoursePurchased(
    address indexed user,
    uint256 indexed courseId,
    uint256 price
  );

  event CoursePriceUpdated(
    uint256 indexed courseId,
    uint256 oldPrice,
    uint256 newPrice
  );

  event CourseActiveStatusChanged(
    uint256 indexed courseId,
    bool active
  );

  event AuthorWithdrawn(
    address indexed author,
    uint256 amount
  );

  /**
   * @notice Constructor
   * @param _ydToken Address of the YD Token contract
   */
  constructor(address _ydToken) Ownable(msg.sender) {
    require(_ydToken != address(0), "CourseManager: invalid YD Token address");
    ydToken = IERC20(_ydToken);
    nextCourseId = 1; // Start course IDs from 1
  }

  /**
   * @notice Create a new course
   * @param priceInYD Price in YD Token (0 decimals, so 10 = 10 tokens)
   * @param metadataUri URI pointing to course metadata
   * @return courseId The ID of the newly created course
   */
  function createCourse(
    uint256 priceInYD,
    string calldata metadataUri
  ) external returns (uint256 courseId) {
    require(priceInYD > 0, "CourseManager: price must be greater than 0");
    require(bytes(metadataUri).length > 0, "CourseManager: metadata URI cannot be empty");

    courseId = nextCourseId;
    nextCourseId++;

    courses[courseId] = Course({
      id: courseId,
      author: msg.sender,
      price: priceInYD,
      metadataUri: metadataUri,
      active: true
    });

    emit CourseCreated(courseId, msg.sender, priceInYD, metadataUri);
  }

  /**
   * @notice Update course price (only course author)
   * @param courseId The course ID
   * @param newPrice New price in YD Token
   */
  function updateCoursePrice(uint256 courseId, uint256 newPrice) external {
    Course storage course = courses[courseId];
    require(course.id != 0, "CourseManager: course does not exist");
    require(course.author == msg.sender, "CourseManager: only author can update price");
    require(newPrice > 0, "CourseManager: price must be greater than 0");

    uint256 oldPrice = course.price;
    course.price = newPrice;

    emit CoursePriceUpdated(courseId, oldPrice, newPrice);
  }

  /**
   * @notice Set course active status (only course author)
   * @param courseId The course ID
   * @param isActive Whether the course should be active
   */
  function setCourseActive(uint256 courseId, bool isActive) external {
    Course storage course = courses[courseId];
    require(course.id != 0, "CourseManager: course does not exist");
    require(course.author == msg.sender, "CourseManager: only author can change status");

    course.active = isActive;

    emit CourseActiveStatusChanged(courseId, isActive);
  }

  /**
   * @notice Purchase a course
   * @param courseId The course ID to purchase
   */
  function purchase(uint256 courseId) external nonReentrant {
    Course storage course = courses[courseId];
    require(course.id != 0, "CourseManager: course does not exist");
    require(course.active, "CourseManager: course is not active");
    require(!hasPurchased[msg.sender][courseId], "CourseManager: already purchased");

    uint256 price = course.price;

    // Transfer YD tokens from user to contract
    require(
      ydToken.transferFrom(msg.sender, address(this), price),
      "CourseManager: token transfer failed"
    );

    // Update purchase tracking
    hasPurchased[msg.sender][courseId] = true;
    userPurchasedCourses[msg.sender].push(courseId);

    // Update balances
    courseBalance[courseId] += price;
    authorBalance[course.author] += price;

    emit CoursePurchased(msg.sender, courseId, price);
  }

  /**
   * @notice Withdraw YD tokens (for course authors)
   * @param amount Amount to withdraw
   */
  function withdrawYD(uint256 amount) external nonReentrant {
    require(amount > 0, "CourseManager: amount must be greater than 0");
    require(
      authorBalance[msg.sender] >= amount,
      "CourseManager: insufficient balance"
    );

    authorBalance[msg.sender] -= amount;

    require(
      ydToken.transfer(msg.sender, amount),
      "CourseManager: token transfer failed"
    );

    emit AuthorWithdrawn(msg.sender, amount);
  }

  /**
   * @notice Get user's purchased course IDs
   * @param user User address
   * @return Array of course IDs purchased by the user
   */
  function getUserPurchasedCourses(address user) external view returns (uint256[] memory) {
    return userPurchasedCourses[user];
  }

  /**
   * @notice Check if user has purchased a course
   * @param user User address
   * @param courseId Course ID
   * @return Whether the user has purchased the course
   */
  function hasUserPurchased(address user, uint256 courseId) external view returns (bool) {
    return hasPurchased[user][courseId];
  }

  /**
   * @notice Get course details
   * @param courseId Course ID
   * @return Course struct
   */
  function getCourse(uint256 courseId) external view returns (Course memory) {
    return courses[courseId];
  }

  /**
   * @notice Get author's balance
   * @param author Author address
   * @return Balance in YD Token
   */
  function getAuthorBalance(address author) external view returns (uint256) {
    return authorBalance[author];
  }

  /**
   * @notice Get course balance
   * @param courseId Course ID
   * @return Total balance collected for the course
   */
  function getCourseBalance(uint256 courseId) external view returns (uint256) {
    return courseBalance[courseId];
  }
}
