const SupplyChainFinance = artifacts.require("SupplyChainFinance");

module.exports = function (deployer, network, accounts) {
  const supplier = accounts[1];
  deployer.deploy(SupplyChainFinance, supplier);
};
