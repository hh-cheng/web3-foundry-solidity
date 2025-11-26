// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import { Script } from "forge-std/Script.sol";
import { console2 } from "forge-std/console2.sol";

import { YDToken } from "../src/YDToken.sol";
import { YDFaucet } from "../src/YDFaucet.sol";

contract DeployYDFaucet is Script {
  function run() public {
    uint256 pk = vm.envUint("PRIVATE_KEY");
    
    // 如果设置了 TOKEN_ADDRESS 环境变量，使用它；否则部署新的 token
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
    
    // 部署 YDFaucet
    YDFaucet faucet = new YDFaucet(tokenAddress);
    console2.log("YDFaucet deployed to", address(faucet));
    
    // 如果设置了 FAUCET_BALANCE 环境变量，给 faucet 转一些代币
    uint256 faucetBalance = vm.envOr("FAUCET_BALANCE", uint256(10_000));
    if (faucetBalance > 0) {
      YDToken token = YDToken(tokenAddress);
      bool success = token.transfer(address(faucet), faucetBalance);
      require(success, "Failed to fund faucet");
      console2.log("Funded faucet with", faucetBalance, "tokens");
    }
    
    vm.stopBroadcast();
    
    console2.log("Deployment complete!");
    console2.log("Token address:", tokenAddress);
    console2.log("Faucet address:", address(faucet));
  }
}

