# YDToken 部署
== Logs ==
  YDToken deployed to 0x5FbDB2315678afecb367f032d93F642f64180aa3

## Setting up 1 EVM.
==========================
Simulated On-chain Traces:

  [1052739] → new YDToken@0x5FbDB2315678afecb367f032d93F642f64180aa3
    ├─ emit OwnershipTransferred(previousOwner: 0x0000000000000000000000000000000000000000, newOwner: 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266)
    ├─ emit Transfer(from: 0x0000000000000000000000000000000000000000, to: 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266, value: 1000000 [1e6])
    └─ ← [Return] 4678 bytes of code


==========================

Chain 31337

Estimated gas price: 2.000000001 gwei

Estimated total gas used for script: 1572902

Estimated amount required: 0.003145804001572902 ETH

==========================

##### anvil-hardhat
✅  [Success] Hash: 0x6ad90260d86c97cb8aec4de50135ac0e8f326af8419859b7aaef3baa83bdeb73
Contract Address: 0x5FbDB2315678afecb367f032d93F642f64180aa3
Block: 1
Paid: 0.001209925001209925 ETH (1209925 gas * 1.000000001 gwei)

✅ Sequence #1 on anvil-hardhat | Total Paid: 0.001209925001209925 ETH (1209925 gas * avg 1.000000001 gwei)
                                                                                                                        

==========================

ONCHAIN EXECUTION COMPLETE & SUCCESSFUL.

Transactions saved to: /Users/heweicheng/Desktop/study/web3-foundry-solidity/broadcast/DeployYDToken.s.sol/31337/run-latest.json

Sensitive values saved to: /Users/heweicheng/Desktop/study/web3-foundry-solidity/cache/DeployYDToken.s.sol/31337/run-latest.json

# YDFaucet 部署
Script ran successfully.

== Logs ==
  Using existing YDToken at 0x5FbDB2315678afecb367f032d93F642f64180aa3
  YDFaucet deployed to 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512
  Funded faucet with 100000 tokens
  Deployment complete!
  Token address: 0x5FbDB2315678afecb367f032d93F642f64180aa3
  Faucet address: 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512

## Setting up 1 EVM.
==========================
Simulated On-chain Traces:

  [419831] → new YDFaucet@0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512
    └─ ← [Return] 1874 bytes of code

  [30523] 0x5FbDB2315678afecb367f032d93F642f64180aa3::transfer(YDFaucet: [0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512], 100000 [1e5])
    ├─ emit Transfer(from: 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266, to: YDFaucet: [0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512], value: 100000 [1e5])
    └─ ← [Return] true


==========================

Chain 31337

Estimated gas price: 2.000000001 gwei

Estimated total gas used for script: 730038

Estimated amount required: 0.001460076000730038 ETH

==========================

##### anvil-hardhat
✅  [Success] Hash: 0xbd5818542dd19e129900a736efbcb0bf91e02a0d27cc8167aa764528d21c0423
Block: 3
Paid: 0.000040558010014386 ETH (52119 gas * 0.778180894 gwei)


##### anvil-hardhat
✅  [Success] Hash: 0x3296fa2819944e886384e59916def08754bcd6bff2df42c6f5ced3705fde0fb3
Contract Address: 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512
Block: 2
Paid: 0.00044802267222303 ETH (506193 gas * 0.88508271 gwei)

✅ Sequence #1 on anvil-hardhat | Total Paid: 0.000488580682237416 ETH (558312 gas * avg 0.831631802 gwei)
                                                                                                                        

==========================

ONCHAIN EXECUTION COMPLETE & SUCCESSFUL.

Transactions saved to: /Users/heweicheng/Desktop/study/web3-foundry-solidity/broadcast/DeployYDFaucet.s.sol/31337/run-latest.json

Sensitive values saved to: /Users/heweicheng/Desktop/study/web3-foundry-solidity/cache/DeployYDFaucet.s.sol/31337/run-latest.json

# YDEthSwap
Script ran successfully.

== Logs ==
  Using existing YDToken at 0x5FbDB2315678afecb367f032d93F642f64180aa3
  YDEthSwap deployed to 0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9
  Exchange rate: 1000 YD per 1 ETH
  Deployment complete!
  Token address: 0x5FbDB2315678afecb367f032d93F642f64180aa3
  Swap address: 0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9
  Exchange rate: 1000 YD per 1 ETH

## Setting up 1 EVM.
==========================
Simulated On-chain Traces:

  [1133960] → new YDEthSwap@0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9
    ├─ emit OwnershipTransferred(previousOwner: 0x0000000000000000000000000000000000000000, newOwner: 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266)
    └─ ← [Return] 5209 bytes of code


==========================

Chain 31337

Estimated gas price: 1.556361787 gwei

Estimated total gas used for script: 1664629

Estimated amount required: 0.002590764965132023 ETH

==========================

##### anvil-hardhat
✅  [Success] Hash: 0x1f15378ecb76a865c64f8a737a6ce9b674021fc91e53a664c408fbc7d4d7e32b
Contract Address: 0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9
Block: 4
Paid: 0.000872324943672744 ETH (1280484 gas * 0.681246266 gwei)

✅ Sequence #1 on anvil-hardhat | Total Paid: 0.000872324943672744 ETH (1280484 gas * avg 0.681246266 gwei)
                                                                                                                        

==========================

ONCHAIN EXECUTION COMPLETE & SUCCESSFUL.

Transactions saved to: /Users/heweicheng/Desktop/study/web3-foundry-solidity/broadcast/DeployYDEthSwap.s.sol/31337/run-latest.json

Sensitive values saved to: /Users/heweicheng/Desktop/study/web3-foundry-solidity/cache/DeployYDEthSwap.s.sol/31337/run-latest.json

# CourseManager

== Logs ==
  Using existing YDToken at 0x5FbDB2315678afecb367f032d93F642f64180aa3
  CourseManager deployed to 0xDc64a140Aa3E981100a9becA4E685f962f0cF6C9
  Deployment complete
  YDToken: 0x5FbDB2315678afecb367f032d93F642f64180aa3
  CourseManager: 0xDc64a140Aa3E981100a9becA4E685f962f0cF6C9

## Setting up 1 EVM.

==========================

Chain 31337

Estimated gas price: 1.362492531 gwei

Estimated total gas used for script: 2986270

Estimated amount required: 0.00406877057054937 ETH

==========================

##### anvil-hardhat
✅  [Success] Hash: 0x4d217cb042054d23cd1082a1f14864160f556babc152fc2aabe7bf9a7f4a3132
Contract Address: 0xDc64a140Aa3E981100a9becA4E685f962f0cF6C9
Block: 5
Paid: 0.001385996633967398 ETH (2297131 gas * 0.603359858 gwei)

✅ Sequence #1 on anvil-hardhat | Total Paid: 0.001385996633967398 ETH (2297131 gas * avg 0.603359858 gwei)
                                                                                              

==========================

ONCHAIN EXECUTION COMPLETE & SUCCESSFUL.

Transactions saved to: /Users/heweicheng/Desktop/study/web3-foundry-solidity/broadcast/DeployCourseManager.s.sol/31337/run-latest.json

Sensitive values saved to: /Users/heweicheng/Desktop/study/web3-foundry-solidity/cache/DeployCourseManager.s.sol/31337/run-latest.json
