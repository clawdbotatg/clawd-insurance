// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title CLAWDInsurance
 * @notice Simple insurance pools. Users deposit premium (CLAWD).
 *         Owner approves claims. 3% burned per claim payout.
 */
contract CLAWDInsurance is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    IERC20 public immutable clawd;
    address public constant DEAD = 0x000000000000000000000000000000000000dEaD;

    uint256 public totalBurned;
    uint256 public totalPremiums;
    uint256 public totalClaims;

    mapping(address => uint256) public premiumPaid;
    mapping(address => bool) public hasClaimed;

    event PremiumPaid(address indexed user, uint256 amount);
    event ClaimPaid(address indexed user, uint256 payout, uint256 burned);

    constructor(address _clawd, address _owner) Ownable(_owner) {
        clawd = IERC20(_clawd);
    }

    /// @notice Pay premium into the insurance pool
    function payPremium(uint256 amount) external {
        require(amount >= 500 * 1e18, "Min 500 CLAWD");
        clawd.safeTransferFrom(msg.sender, address(this), amount);
        premiumPaid[msg.sender] += amount;
        totalPremiums += amount;
        emit PremiumPaid(msg.sender, amount);
    }

    /// @notice Owner approves a claim — pays out from pool, 3% burned
    function approveClaim(address user, uint256 payout) external onlyOwner nonReentrant {
        require(premiumPaid[user] > 0, "No premium");
        require(!hasClaimed[user], "Already claimed");
        require(clawd.balanceOf(address(this)) >= payout, "Pool insufficient");

        uint256 burnAmt = payout * 3 / 100;
        uint256 netPayout = payout - burnAmt;

        clawd.safeTransfer(DEAD, burnAmt);
        clawd.safeTransfer(user, netPayout);

        totalBurned += burnAmt;
        totalClaims++;
        hasClaimed[user] = true;

        emit ClaimPaid(user, netPayout, burnAmt);
    }

    function poolBalance() external view returns (uint256) {
        return clawd.balanceOf(address(this));
    }
}
