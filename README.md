# web3-foundry-solidity

## 部署到测试网

以部署到 Anvil 为例

1. 编写部署脚本
2. 设置部署账号私钥 PRIVATE_KEY
3. `source .env`
4. 在终端执行以下命令
   ```shell
   forge script script/DeployYDToken.s.sol \
     --rpc-url $ANVIL_RPC_URL \
     --broadcast
   ```
5. 验证
   ```shell
   cast call 0x123...abcd "name()(string)" --rpc-url $ANVIL_RPC_URL
   cast call 0x123...abcd "decimals()(uint8)" --rpc-url $ANVIL_RPC_URL
   cast call 0x123...abcd "totalSupply()(uint256)" --rpc-url $ANVIL_RPC_URL
   ```

如果要部署到其他网络首先要更换`私钥`，然后更换对应网络的`RPC_URL`


## Foundry

**Foundry is a blazing fast, portable and modular toolkit for Ethereum application development written in Rust.**

Foundry consists of:

- **Forge**: Ethereum testing framework (like Truffle, Hardhat and DappTools).
- **Cast**: Swiss army knife for interacting with EVM smart contracts, sending transactions and getting chain data.
- **Anvil**: Local Ethereum node, akin to Ganache, Hardhat Network.
- **Chisel**: Fast, utilitarian, and verbose solidity REPL.

## Documentation

https://book.getfoundry.sh/

## Usage

### Build

```shell
$ forge build
```

### Test

```shell
$ forge test
```

### Format

```shell
$ forge fmt
```

### Gas Snapshots

```shell
$ forge snapshot
```

### Anvil

```shell
$ anvil
```

### Deploy

```shell
$ forge script script/Counter.s.sol:CounterScript --rpc-url <your_rpc_url> --private-key <your_private_key>
```

### Cast

```shell
$ cast <subcommand>
```

### Help

```shell
$ forge --help
$ anvil --help
$ cast --help
```
