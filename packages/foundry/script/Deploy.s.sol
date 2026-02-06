//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;
import "./DeployHelpers.s.sol";
import { DeployCLAWDInsurance } from "./DeployCLAWDInsurance.s.sol";
contract DeployScript is ScaffoldETHDeploy {
  function run() external { DeployCLAWDInsurance d = new DeployCLAWDInsurance(); d.run(); }
}
