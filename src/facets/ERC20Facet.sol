// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {L_ERC20} from "../libraries/LibERC20.sol";
import {IERC20} from "../interfaces/IERC20.sol";

contract ERC20Facet is IERC20 {
    function name() external view override returns (string memory) {
        return L_ERC20.ERC20_storage().name;
    }

    function symbol() external view override returns (string memory) {
        return L_ERC20.ERC20_storage().symbol;
    }

    function decimals() external view override returns (uint8) {
        return L_ERC20.ERC20_storage().decimals;
    }

    function totalSupply() external view override returns (uint256) {
        return L_ERC20.ERC20_storage().totalSupply;
    }

    function balanceOf(
        address account
    ) external view override returns (uint256) {
        return L_ERC20.ERC20_storage().balances[account];
    }

    function transfer(
        address to,
        uint256 amount
    ) external override returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    function allowance(
        address owner,
        address spender
    ) external view override returns (uint256) {
        return L_ERC20.ERC20_storage().allowances[owner][spender];
    }

    function approve(
        address spender,
        uint256 amount
    ) external override returns (bool) {
        _approve(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(
        address from,
        address to,
        uint256 amount
    ) external override returns (bool) {
        L_ERC20.ERC20Storage storage es = L_ERC20.ERC20_storage();
        uint256 currentAllowance = es.allowances[from][msg.sender];
        require(currentAllowance >= amount, "ERC20: insufficient allowance");

        unchecked {
            _approve(from, msg.sender, currentAllowance - amount);
        }

        _transfer(from, to, amount);
        return true;
    }

    function mint(address to, uint256 amount) external returns (bool) {
        L_ERC20._mint(to, amount);
        return true;
    }

    function _transfer(address from, address to, uint256 amount) internal {
        require(from != address(0), "ERC20: transfer from the zero address");
        require(to != address(0), "ERC20: transfer to the zero address");

        L_ERC20.ERC20Storage storage es = L_ERC20.ERC20_storage();
        uint256 fromBalance = es.balances[from];
        require(
            fromBalance >= amount,
            "ERC20: transfer amount exceeds balance"
        );

        unchecked {
            es.balances[from] = fromBalance - amount;
            es.balances[to] += amount;
        }

        emit Transfer(from, to, amount);
    }

    function _approve(address owner, address spender, uint256 amount) internal {
        require(owner != address(0), "ERC20: approve from the zero address");
        require(spender != address(0), "ERC20: approve to the zero address");

        L_ERC20.ERC20_storage().allowances[owner][spender] = amount;
        emit Approval(owner, spender, amount);
    }
}
