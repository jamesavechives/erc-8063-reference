// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title ERC8063Group
 * @author Cheng Qian (@jamesavechives)
 * @notice Reference implementation of ERC-8063 (Groups — Membership Tokens).
 *
 * An ERC-8063 Group is an ERC-20 token extended with threshold-based membership:
 *   isMember(account, threshold) returns true if balanceOf(account) >= threshold
 *
 * This enables token-gated coupon access, tiered loyalty rewards, and on-chain
 * membership verification without off-chain oracles.
 *
 * @dev See https://ercs.ethereum.org/ERCS/erc-8063
 */
contract ERC8063Group is ERC20, Ownable {
    /// @notice Emitted when membership threshold for a tier is updated
    event ThresholdUpdated(string tier, uint256 threshold);

    /// @notice Named membership tiers (optional — isMember works with any threshold)
    mapping(string => uint256) public tiers;

    /**
     * @param name_   Token name (e.g. "Deakee Group Token")
     * @param symbol_ Token symbol (e.g. "DKG")
     * @param owner_  Initial owner (partner brand or Deakee deployer)
     */
    constructor(
        string memory name_,
        string memory symbol_,
        address owner_
    ) ERC20(name_, symbol_) Ownable(owner_) {}

    // ── ERC-8063 core ────────────────────────────────────────────────────────

    /**
     * @notice Check whether an account holds at least `threshold` tokens.
     * @param account   Address to check
     * @param threshold Minimum token balance required for membership
     * @return True if balanceOf(account) >= threshold
     */
    function isMember(address account, uint256 threshold)
        external
        view
        returns (bool)
    {
        return balanceOf(account) >= threshold;
    }

    // ── Tier management ──────────────────────────────────────────────────────

    /**
     * @notice Set a named membership tier threshold.
     * @param tier      Tier name (e.g. "bronze", "silver", "gold")
     * @param threshold Token balance required for this tier
     */
    function setTier(string calldata tier, uint256 threshold)
        external
        onlyOwner
    {
        tiers[tier] = threshold;
        emit ThresholdUpdated(tier, threshold);
    }

    /**
     * @notice Check whether an account qualifies for a named tier.
     * @param account Address to check
     * @param tier    Tier name
     */
    function isMemberOfTier(address account, string calldata tier)
        external
        view
        returns (bool)
    {
        return balanceOf(account) >= tiers[tier];
    }

    // ── Token minting ────────────────────────────────────────────────────────

    /**
     * @notice Mint tokens to an account. Only callable by owner.
     * @param to     Recipient address
     * @param amount Amount of tokens to mint (18 decimals)
     */
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }

    /**
     * @notice Burn tokens from an account. Only callable by owner.
     * @param from   Account to burn from
     * @param amount Amount to burn
     */
    function burn(address from, uint256 amount) external onlyOwner {
        _burn(from, amount);
    }
}
