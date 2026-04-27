// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./ERC8063Group.sol";

/**
 * @title ERC8063Factory
 * @author Cheng Qian (@jamesavechives)
 * @notice Deploys per-partner ERC-8063 Group tokens on Arbitrum One.
 *
 * Each partner brand that joins Deakee gets their own ERC8063Group token
 * deployed via this factory. This creates a multi-token ecosystem where:
 *   - Users hold multiple partner token balances
 *   - DKG (Deakee Group Token) serves as the base currency
 *   - Token balances gate coupon access via CouponGate
 */
contract ERC8063Factory {
    /// @notice Emitted when a new partner Group token is deployed
    event GroupDeployed(
        address indexed partner,
        address indexed groupToken,
        string name,
        string symbol
    );

    /// @notice All deployed Group tokens
    address[] public deployedGroups;

    /// @notice Partner address → their Group token
    mapping(address => address) public partnerGroup;

    /**
     * @notice Deploy a new ERC-8063 Group token for a partner brand.
     * @param name_   Token name (e.g. "Nike Rewards Token")
     * @param symbol_ Token symbol (e.g. "NIKE")
     * @param partner Partner brand address (becomes token owner)
     * @return group  Address of the newly deployed ERC8063Group
     */
    function deployGroup(
        string calldata name_,
        string calldata symbol_,
        address partner
    ) external returns (address group) {
        require(partnerGroup[partner] == address(0), "Partner already has a group");

        ERC8063Group newGroup = new ERC8063Group(name_, symbol_, partner);
        group = address(newGroup);

        deployedGroups.push(group);
        partnerGroup[partner] = group;

        emit GroupDeployed(partner, group, name_, symbol_);
    }

    /// @notice Returns the total number of deployed Group tokens
    function totalGroups() external view returns (uint256) {
        return deployedGroups.length;
    }
}
