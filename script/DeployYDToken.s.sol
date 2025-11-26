// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import { Script } from "forge-std/Script.sol";
import { console2 } from "forge-std/console2.sol";

import { YDToken } from "../src/YDToken.sol";

contract DeployYDToken is Script {
  function run() public {
    uint256 pk = vm.envUint("PRIVATE_KEY");
    
    vm.startBroadcast(pk);
    YDToken token = new YDToken();
    vm.stopBroadcast();

    console2.log("YDToken deployed to", address(token));
  }
}
