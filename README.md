## Foundry

**Foundry is a blazing fast, portable and modular toolkit for Ethereum application development written in Rust.**

Foundry consists of:

-   **Forge**: Ethereum testing framework (like Truffle, Hardhat and DappTools).
-   **Cast**: Swiss army knife for interacting with EVM smart contracts, sending transactions and getting chain data.
-   **Anvil**: Local Ethereum node, akin to Ganache, Hardhat Network.
-   **Chisel**: Fast, utilitarian, and verbose solidity REPL.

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


DiamondCutFacet deployed at: 0x219CffCc4fb2F57f00FDD2e505Ff9f406da3a505
  DiamondLoupeFacet deployed at: 0xd77fBFc5d4Ee063CCd7b9b484f690d4f0896A047
  ERC20Facet deployed at: 0x21cD1f42a39Cdd6eb0D970554376CE023459ec95
  DiamondInit deployed at: 0x0AB4E264a1F6c3DC0DfC03E64F3d46e365BcAc3C
  Diamond deployed at: 0x0C197298f792eBc913Ebd46A3E29e55e0fDE01ff