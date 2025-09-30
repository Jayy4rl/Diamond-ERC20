// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

library L_ERC20 {
    bytes32 constant ERC20_STORAGE_POSITION =
        keccak256("diamond.standard.erc20.storage");

    struct ERC20Storage {
        string name;
        string symbol;
        uint8 decimals;
        uint256 totalSupply;
        mapping(address => uint256) balances;
        mapping(address => mapping(address => uint256)) allowances;
    }

    event Transfer(address indexed from, address indexed to, uint256 value);

    function ERC20_storage() internal pure returns (ERC20Storage storage es) {
        bytes32 position = ERC20_STORAGE_POSITION;
        assembly {
            es.slot := position
        }
    }

    function _mint(address to, uint256 amount) internal {
        require(to != address(0), "ERC20: mint to the zero address");

        ERC20Storage storage es = ERC20_storage();
        es.totalSupply += amount;
        es.balances[to] += amount;

        emit Transfer(address(0), to, amount);
    }
}
