const { Gateway, Wallets } = require('fabric-network');
const fs = require('fs');
const path = require('path');

async function testCertificates() {
    try {
        console.log('🔍 Testing certificate access...');
        
        // Exact paths
        const certPath = '/home/pranaav/programming/trial/KERIS/blockchain/fabric-samples/test-network/organizations/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp/signcerts/cert.pem';
        const keyDir = '/home/pranaav/programming/trial/KERIS/blockchain/fabric-samples/test-network/organizations/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp/keystore';
        
        console.log('📜 Certificate exists:', fs.existsSync(certPath));
        console.log('🔑 Keystore exists:', fs.existsSync(keyDir));
        
        if (fs.existsSync(keyDir)) {
            const keyFiles = fs.readdirSync(keyDir);
            console.log('🔑 Key files:', keyFiles);
            
            if (keyFiles.length > 0) {
                const keyPath = path.join(keyDir, keyFiles[0]);
                console.log('🔑 Using key file:', keyPath);
                
                // Try to read both files
                const cert = fs.readFileSync(certPath, 'utf8');
                const key = fs.readFileSync(keyPath, 'utf8');
                
                console.log('✅ Certificate read successfully (length:', cert.length, ')');
                console.log('✅ Private key read successfully (length:', key.length, ')');
                
                // Now test fabric connection
                const ccpPath = '/home/pranaav/programming/trial/KERIS/blockchain/fabric-samples/test-network/organizations/peerOrganizations/org1.example.com/connection-org1.json';
                const ccp = JSON.parse(fs.readFileSync(ccpPath, 'utf8'));
                
                const walletPath = path.join(__dirname, 'test-wallet');
                const wallet = await Wallets.newFileSystemWallet(walletPath);
                
                const adminIdentity = {
                    credentials: {
                        certificate: cert,
                        privateKey: key
                    },
                    mspId: 'Org1MSP',
                    type: 'X.509'
                };
                
                await wallet.put('admin', adminIdentity);
                console.log('✅ Admin identity created in test wallet');
                
                const gateway = new Gateway();
                await gateway.connect(ccp, {
                    wallet: wallet,
                    identity: 'admin',
                    discovery: { enabled: false, asLocalhost: true }
                });
                
                console.log('✅ Gateway connection successful');
                
                const network = await gateway.getNetwork('healthchannel');
                const contract = network.getContract('healthcare');
                
                console.log('✅ Network and contract obtained');
                
                // Test query
                const result = await contract.evaluateTransaction('GetUser', 'DOC001');
                const userData = JSON.parse(result.toString());
                
                console.log('🎉 SUCCESS! Retrieved user:', userData.name);
                
                await gateway.disconnect();
                
            } else {
                console.log('❌ No key files found in keystore');
            }
        }
        
    } catch (error) {
        console.error('❌ Test failed:', error.message);
    }
}

testCertificates();
