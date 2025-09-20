const { Gateway, Wallets } = require('fabric-network');
const fs = require('fs');
const path = require('path');

class FabricConnection {
    constructor() {
        this.gateway = null;
        this.wallet = null;
        this.contract = null;
    }

    async initialize() {
        try {
            console.log('🔄 Initializing KERIS Healthcare Blockchain connection...');
            
            // Load connection profile
            const ccpPath = process.env.CONNECTION_PROFILE_PATH;
            console.log(`📁 Looking for connection profile at: ${ccpPath}`);
            
            if (!fs.existsSync(ccpPath)) {
                throw new Error(`Connection profile not found at: ${ccpPath}`);
            }

            const ccp = JSON.parse(fs.readFileSync(ccpPath, 'utf8'));
            console.log('✅ Connection profile loaded successfully');

            // Create wallet
            const walletPath = path.join(__dirname, '..', '..', process.env.WALLET_PATH);
            this.wallet = await Wallets.newFileSystemWallet(walletPath);
            console.log(`💼 Wallet initialized at: ${walletPath}`);

            // Use admin identity directly from test-network
            await this.setupAdminFromTestNetwork();

            // Create gateway with simplified configuration
            this.gateway = new Gateway();
            
            const connectionOptions = {
                wallet: this.wallet,
                identity: 'admin',
                discovery: { 
                    enabled: false,  // Disable discovery to avoid access issues
                    asLocalhost: true 
                },
                eventHandlerOptions: {
                    strategy: null // Disable event handling for simplicity
                }
            };

            console.log('🚪 Connecting to gateway...');
            await this.gateway.connect(ccp, connectionOptions);
            console.log('✅ Gateway connected successfully');

            // Get network and contract
            console.log(`🔍 Getting network: ${process.env.FABRIC_NETWORK_NAME}`);
            const network = await this.gateway.getNetwork(process.env.FABRIC_NETWORK_NAME);
            
            console.log(`📋 Getting contract: ${process.env.CHAINCODE_NAME}`);
            this.contract = network.getContract(process.env.CHAINCODE_NAME);
            
            console.log('✅ KERIS Healthcare Blockchain connection established!');
            
            // Test the connection with a simple query
            await this.testConnection();
            
            return true;
            
        } catch (error) {
            console.error('❌ Failed to connect to blockchain:', error);
            console.error('🔍 Debug info:');
            console.error(`   - Connection Profile Path: ${process.env.CONNECTION_PROFILE_PATH}`);
            console.error(`   - File exists: ${fs.existsSync(process.env.CONNECTION_PROFILE_PATH)}`);
            console.error(`   - Wallet Path: ${process.env.WALLET_PATH}`);
            console.error(`   - Network Name: ${process.env.FABRIC_NETWORK_NAME}`);
            console.error(`   - Chaincode Name: ${process.env.CHAINCODE_NAME}`);
            return false;
        }
    }

    async setupAdminFromTestNetwork() {
        try {
            // Check if admin exists
            const adminExists = await this.wallet.get('admin');
            if (!adminExists) {
                console.log('👤 Setting up admin identity from test network...');
                
                // Path to admin certificates in test-network
                const adminCertPath = path.join(__dirname, '..', '..', '..', 'fabric-samples', 'test-network', 
                    'organizations', 'peerOrganizations', 'org1.example.com', 'users', 'Admin@org1.example.com', 'msp');
                
                const certPath = path.join(adminCertPath, 'signcerts', 'Admin@org1.example.com-cert.pem');
                const keyDir = path.join(adminCertPath, 'keystore');
                
                // Read certificate
                if (!fs.existsSync(certPath)) {
                    throw new Error(`Admin certificate not found at ${certPath}`);
                }
                const cert = fs.readFileSync(certPath, 'utf8');
                
                // Read private key (first file in keystore)
                if (!fs.existsSync(keyDir)) {
                    throw new Error(`Keystore directory not found at ${keyDir}`);
                }
                const keyFiles = fs.readdirSync(keyDir);
                if (keyFiles.length === 0) {
                    throw new Error(`No key files found in ${keyDir}`);
                }
                const keyPath = path.join(keyDir, keyFiles[0]);
                const key = fs.readFileSync(keyPath, 'utf8');
                
                // Create admin identity
                const adminIdentity = {
                    credentials: {
                        certificate: cert,
                        privateKey: key
                    },
                    mspId: process.env.MSP_ID,
                    type: 'X.509'
                };
                
                await this.wallet.put('admin', adminIdentity);
                console.log('✅ Admin identity created from test network certificates');
            } else {
                console.log('✅ Admin identity already exists');
            }
        } catch (error) {
            console.error('❌ Failed to setup admin identity:', error.message);
            throw error;
        }
    }

    async testConnection() {
        try {
            console.log('🧪 Testing blockchain connection...');
            // Try a simple chaincode query to verify connection works
            const result = await this.contract.evaluateTransaction('GetUser', 'DOC001');
            console.log('✅ Connection test successful');
        } catch (error) {
            if (error.message.includes('does not exist')) {
                console.log('✅ Connection test successful (user not found is expected)');
            } else {
                console.warn('⚠️ Connection test warning:', error.message);
            }
        }
    }

    async disconnect() {
        if (this.gateway) {
            console.log('🔌 Disconnecting from blockchain...');
            await this.gateway.disconnect();
        }
    }

    getContract() {
        return this.contract;
    }
}

module.exports = FabricConnection;
