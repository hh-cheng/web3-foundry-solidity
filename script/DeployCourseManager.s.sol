// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import { Script } from "forge-std/Script.sol";
import { console2 } from "forge-std/console2.sol";
import { CourseManager } from "../src/CourseManager.sol";
import { YDToken } from "../src/YDToken.sol";

contract DeployCourseManager is Script {
  function run() external {
    uint256 pk = vm.envUint("PRIVATE_KEY");

    address tokenAddress;
    bool hasExistingToken = vm.envExists("YD_TOKEN_ADDRESS");

    vm.startBroadcast(pk);

    if (hasExistingToken) {
      tokenAddress = vm.envAddress("YD_TOKEN_ADDRESS");
      console2.log("Using existing YDToken at", tokenAddress);
    } else {
      YDToken token = new YDToken();
      tokenAddress = address(token);
      console2.log("Deployed new YDToken at", tokenAddress);
    }

    CourseManager manager = new CourseManager(tokenAddress);
    console2.log("CourseManager deployed to", address(manager));

    vm.stopBroadcast();

    console2.log("Deployment complete");
    console2.log("YDToken:", tokenAddress);
    console2.log("CourseManager:", address(manager));
  }
}
