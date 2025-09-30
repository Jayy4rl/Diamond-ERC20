// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {L_ERC20} from "../libraries/LibERC20.sol";
import {LibDiamond} from "../libraries/LibDiamond.sol";

contract DiamondInit {
    struct Args {
        string name;
        string symbol;
        uint8 decimals;
        uint256 initialSupply;
        address initialHolder;
    }

    function init(Args memory _args) external {
        L_ERC20.ERC20Storage storage es = L_ERC20.ERC20_storage();
        es.name = _args.name;
        es.symbol = _args.symbol;
        es.decimals = _args.decimals;
        es.totalSupply = _args.initialSupply;
        es.balances[_args.initialHolder] = _args.initialSupply;
    }
}
