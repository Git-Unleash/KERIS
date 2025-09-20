const { Gateway, Wallets } = require('fabric-network');
const FabricCAServices = require('fabric-ca-client');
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
            
            // Load connection profile with better path handling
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

            // Setup admin and app user if needed
            await this.setupUsers(ccp);

            // Create gateway
            this.gateway = new Gateway();
            await this.gateway.connect(ccp, {
                wallet: this.wallet,
                identity: 'appUser',
                discovery: { enabled: true, asLocalhost: true }
            });
            console.log('🚪 Gateway connected successfully');

            // Get network and contract
            const network = await this.gateway.getNetwork(process.env.FABRIC_NETWORK_NAME);
            this.contract = network.getContract(process.env.CHAINCODE_NAME);
            console.log(`⛓️ Connected to network: ${process.env.FABRIC_NETWORK_NAME}`);
            console.log(`📋 Contract: ${process.env.CHAINCODE_NAME}`);

            console.log('✅ KERIS Healthcare Blockchain connection established!');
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

    async setupUsers(ccp) {
        try {
            // Check if admin exists
            const adminExists = await this.wallet.get('admin');
            if (!adminExists) {
                console.log('👤 Setting up admin user...');
                const caInfo = ccp.certificateAuthorities[process.env.CA_HOST_NAME];
                const ca = new FabricCAServices(caInfo.url, { trustedRoots: [], verify: false }, caInfo.caName);
                
                const enrollment = await ca.enroll({ 
                    enrollmentID: 'admin', 
                    enrollmentSecret: 'adminpw' 
                });
                
                const adminIdentity = {
                    credentials: {
                        certificate: enrollment.certificate,
                        privateKey: enrollment.key.toBytes()
                    },
                    mspId: process.env.MSP_ID,
                    type: 'X.509'
                };
                await this.wallet.put('admin', adminIdentity);
                console.log('✅ Admin user setup complete');
            }

            // Check if app user exists
            const appUserExists = await this.wallet.get('appUser');
            if (!appUserExists) {
                console.log('👤 Setting up app user...');
                const caInfo = ccp.certificateAuthorities[process.env.CA_HOST_NAME];
                const ca = new FabricCAServices(caInfo.url, { trustedRoots: [], verify: false }, caInfo.caName);
                
                const adminIdentity = await this.wallet.get('admin');
                const provider = this.wallet.getProviderRegistry().getProvider(adminIdentity.type);
                const adminUser = await provider.getUserContext(adminIdentity, 'admin');

                const secret = await ca.register({
                    affiliation: 'org1.department1',
                    enrollmentID: 'appUser',
                    role: 'client'
                }, adminUser);

                const enrollment = await ca.enroll({ 
                    enrollmentID: 'appUser', 
                    enrollmentSecret: secret 
                });
                
                const userIdentity = {
                    credentials: {
                        certificate: enrollment.certificate,
                        privateKey: enrollment.key.toBytes()
                    },
                    mspId: process.env.MSP_ID,
                    type: 'X.509'
                };
                await this.wallet.put('appUser', userIdentity);
                console.log('✅ App user setup complete');
            }
        } catch (error) {
            console.error('⚠️ User setup failed:', error.message);
            console.log('🔄 Continuing without user setup...');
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
