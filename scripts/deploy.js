async function main() {
  console.log("Deploying ArtDIDRegistry...");
  
  // Hardhat will use the besu network configuration automatically
  const [deployer] = await ethers.getSigners();
  console.log("Deploying with account:", deployer.address);
  
  const ArtDIDRegistry = await ethers.getContractFactory("ArtDIDRegistry");
  
  console.log("Deploying contract...");
  const registry = await ArtDIDRegistry.deploy();
  
  console.log("Transaction hash:", registry.deploymentTransaction().hash);
  console.log("Waiting for deployment...");
  
  await registry.waitForDeployment();
  const address = await registry.getAddress();
  
  console.log("✅ ArtDIDRegistry deployed to:", address);
  return address;
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});