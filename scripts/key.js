const { ethers } = require('ethers');

try {
  const wallet = new ethers.Wallet('0x8f2a55949038a9610f50fb23b5883af3b4ecb3c3bb792cbcefbd1542c692be63');
  console.log('✅ Private key is valid');
  console.log('Address:', wallet.address);
} catch (error) {
  console.log('❌ Private key error:', error.message);
}