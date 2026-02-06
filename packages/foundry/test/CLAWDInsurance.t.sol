// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import "forge-std/Test.sol";
import "../contracts/CLAWDInsurance.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MockCLAWD is ERC20 {
    constructor() ERC20("CLAWD","CLAWD") { _mint(msg.sender, 100e27); }
}

contract CLAWDInsuranceTest is Test {
    CLAWDInsurance public ins;
    MockCLAWD public clawd;
    address owner = address(0xBEEF);
    address alice = address(0xA11CE);
    address constant DEAD = 0x000000000000000000000000000000000000dEaD;
    uint256 constant PREMIUM = 10000 * 1e18;
    uint256 constant PAYOUT = 5000 * 1e18;

    function setUp() public {
        clawd = new MockCLAWD();
        ins = new CLAWDInsurance(address(clawd), owner);
        clawd.transfer(alice, 1e24);
        vm.prank(alice); clawd.approve(address(ins), type(uint256).max);
    }

    function test_PayPremium() public {
        vm.prank(alice); ins.payPremium(PREMIUM);
        assertEq(ins.premiumPaid(alice), PREMIUM);
        assertEq(ins.totalPremiums(), PREMIUM);
    }

    function test_ApproveClaim() public {
        vm.prank(alice); ins.payPremium(PREMIUM);
        uint256 deadBefore = clawd.balanceOf(DEAD);
        vm.prank(owner); ins.approveClaim(alice, PAYOUT);
        assertEq(clawd.balanceOf(DEAD), deadBefore + PAYOUT * 3 / 100);
        assertTrue(ins.hasClaimed(alice));
    }

    function test_RevertDoubleClaim() public {
        vm.prank(alice); ins.payPremium(PREMIUM);
        vm.prank(owner); ins.approveClaim(alice, PAYOUT);
        vm.prank(owner);
        vm.expectRevert(bytes("Already claimed"));
        ins.approveClaim(alice, PAYOUT);
    }

    function test_RevertNoPremium() public {
        vm.prank(owner);
        vm.expectRevert(bytes("No premium"));
        ins.approveClaim(alice, PAYOUT);
    }

    function test_PoolBalance() public {
        vm.prank(alice); ins.payPremium(PREMIUM);
        assertEq(ins.poolBalance(), PREMIUM);
    }

    function test_Stats() public {
        vm.prank(alice); ins.payPremium(PREMIUM);
        vm.prank(owner); ins.approveClaim(alice, PAYOUT);
        assertEq(ins.totalClaims(), 1);
        assertEq(ins.totalBurned(), PAYOUT * 3 / 100);
    }
}
