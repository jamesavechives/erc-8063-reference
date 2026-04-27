// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./ERC8063Group.sol";

/**
 * @title CouponGate
 * @author Cheng Qian (@jamesavechives)
 * @notice Threshold-gated coupon access control using ERC-8063 membership checks.
 *
 * Partners register coupons with a minimum DKG (or partner token) threshold.
 * Users can claim a coupon only if isMember(user, threshold) returns true on
 * the associated ERC8063Group token.
 */
contract CouponGate {
    struct Coupon {
        address groupToken;   // ERC8063Group token to check
        uint256 threshold;    // Minimum balance required
        uint256 maxClaims;    // 0 = unlimited
        uint256 claimCount;
        bool active;
        string metadataUri;   // IPFS/Arweave URI for coupon metadata
    }

    /// @notice Emitted when a new coupon is registered
    event CouponRegistered(uint256 indexed couponId, address groupToken, uint256 threshold);

    /// @notice Emitted when a user successfully claims a coupon
    event CouponClaimed(uint256 indexed couponId, address indexed user);

    uint256 public nextCouponId;
    mapping(uint256 => Coupon) public coupons;
    mapping(uint256 => mapping(address => bool)) public hasClaimed;

    /**
     * @notice Register a new coupon with membership requirements.
     * @param groupToken   ERC8063Group token address
     * @param threshold    Minimum token balance for access
     * @param maxClaims    Maximum number of claims (0 = unlimited)
     * @param metadataUri  URI pointing to coupon metadata
     * @return couponId    ID of the registered coupon
     */
    function registerCoupon(
        address groupToken,
        uint256 threshold,
        uint256 maxClaims,
        string calldata metadataUri
    ) external returns (uint256 couponId) {
        couponId = nextCouponId++;
        coupons[couponId] = Coupon({
            groupToken: groupToken,
            threshold: threshold,
            maxClaims: maxClaims,
            claimCount: 0,
            active: true,
            metadataUri: metadataUri
        });
        emit CouponRegistered(couponId, groupToken, threshold);
    }

    /**
     * @notice Check whether a user is eligible to claim a coupon.
     * @param couponId Coupon ID
     * @param user     User address
     */
    function isEligible(uint256 couponId, address user)
        public
        view
        returns (bool)
    {
        Coupon storage c = coupons[couponId];
        if (!c.active) return false;
        if (hasClaimed[couponId][user]) return false;
        if (c.maxClaims > 0 && c.claimCount >= c.maxClaims) return false;
        return ERC8063Group(c.groupToken).isMember(user, c.threshold);
    }

    /**
     * @notice Claim a coupon. Records the claim on-chain.
     * @param couponId Coupon ID to claim
     */
    function claim(uint256 couponId) external {
        require(isEligible(couponId, msg.sender), "Not eligible");
        hasClaimed[couponId][msg.sender] = true;
        coupons[couponId].claimCount++;
        emit CouponClaimed(couponId, msg.sender);
    }
}
