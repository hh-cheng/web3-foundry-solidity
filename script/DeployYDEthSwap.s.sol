// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import { Script } from "forge-std/Script.sol";
import { console2 } from "forge-std/console2.sol";

import { YDToken } from "../src/YDToken.sol";
import { YDEthSwap } from "../src/YDEthSwap.sol";

contract DeployYDEthSwap is Script {
  function run() public {
    uint256 pk = vm.envUint("PRIVATE_KEY");
    
    // 如果设置了 YD_TOKEN_ADDRESS 环境变量，使用它；否则部署新的 token
    address tokenAddress;
    bool useExistingToken = vm.envExists("YD_TOKEN_ADDRESS");
    
    vm.startBroadcast(pk);
    
    if (useExistingToken) {
      // 使用现有的 token 地址
      tokenAddress = vm.envAddress("YD_TOKEN_ADDRESS");
      console2.log("Using existing YDToken at", tokenAddress);
    } else {
      // 部署新的 YDToken
      YDToken token = new YDToken();
      tokenAddress = address(token);
      console2.log("YDToken deployed to", tokenAddress);
    }
    
    // 获取汇率，默认为 1000 (1 ETH = 1000 YD)
    uint256 ydPerEth = vm.envOr("YD_PER_ETH", uint256(1000));
    
    // 部署 YDEthSwap
    YDEthSwap swap = new YDEthSwap(tokenAddress, ydPerEth);
    console2.log("YDEthSwap deployed to", address(swap));
    console2.log("Exchange rate:", ydPerEth, "YD per 1 ETH");
    
    // 如果设置了 INITIAL_ETH_DEPOSIT 环境变量，给 swap 合约存入一些 ETH
    uint256 initialEthDeposit = vm.envOr("INITIAL_ETH_DEPOSIT", uint256(0));
    if (initialEthDeposit > 0) {
      swap.depositETH{value: initialEthDeposit}();
      console2.log("Deposited", initialEthDeposit, "ETH to swap contract");
    }
    
    vm.stopBroadcast();
    
    console2.log("Deployment complete!");
    console2.log("Token address:", tokenAddress);
    console2.log("Swap address:", address(swap));
    console2.log("Exchange rate:", ydPerEth, "YD per 1 ETH");
    if (initialEthDeposit > 0) {
      console2.log("Initial ETH deposit:", initialEthDeposit);
    }
  }
}

