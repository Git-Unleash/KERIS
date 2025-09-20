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
            // Load connection profile
            const ccpPath = path.resolve(__dirname, process.env.CONNECTION_PROFILE_PATH);
            const ccp = JSON.parse(fs.readFileSync(ccpPath, 'utf8'));

            // Create wallet
            const walletPath = path.join(__dirname, '..', '..', process.env.WALLET_PATH);
            this.wallet = await Wallets.newFileSystemWallet(walletPath);

            // Setup admin and app user if needed
            await this.setupUsers(ccp);

            // Create gateway
            this.gateway = new Gateway();
            await this.gateway.connect(ccp, {
                wallet: this.wallet,
                identity: 'appUser',
                discovery: { enabled: true, asLocalhost: true }
            });

            // Get network and contract
            const network = await this.gateway.getNetwork(process.env.FABRIC_NETWORK_NAME);
            this.contract = network.getContract(process.env.CHAINCODE_NAME);

            console.log('✅ Connected to KERIS Healthcare Blockchain');
            return true;
        } catch (error) {
            console.error('❌ Failed to connect to blockchain:', error);
            return false;
        }
    }

    async setupUsers(ccp) {
        // Check if admin exists
        const adminExists = await this.wallet.get('admin');
        if (!adminExists) {
            const ca = new FabricCAServices(ccp.certificateAuthorities[process.env.CA_HOST_NAME].url);
            const enrollment = await ca.enroll({ enrollmentID: 'admin', enrollmentSecret: 'adminpw' });
            const adminIdentity = {
                credentials: {
                    certificate: enrollment.certificate,
                    privateKey: enrollment.key.toBytes()
                },
                mspId: process.env.MSP_ID,
                type: 'X.509'
            };
            await this.wallet.put('admin', adminIdentity);
        }

        // Check if app user exists
        const appUserExists = await this.wallet.get('appUser');
        if (!appUserExists) {
            const ca = new FabricCAServices(ccp.certificateAuthorities[process.env.CA_HOST_NAME].url);
            const adminIdentity = await this.wallet.get('admin');
            const provider = this.wallet.getProviderRegistry().getProvider(adminIdentity.type);
            const adminUser = await provider.getUserContext(adminIdentity, 'admin');

            const secret = await ca.register({
                affiliation: 'org1.department1',
                enrollmentID: 'appUser',
                role: 'client'
            }, adminUser);

            const enrollment = await ca.enroll({ enrollmentID: 'appUser', enrollmentSecret: secret });
            const userIdentity = {
                credentials: {
                    certificate: enrollment.certificate,
                    privateKey: enrollment.key.toBytes()
                },
                mspId: process.env.MSP_ID,
                type: 'X.509'
            };
            await this.wallet.put('appUser', userIdentity);
        }
    }

    async disconnect() {
        if (this.gateway) {
            await this.gateway.disconnect();
        }
    }

    getContract() {
        return this.contract;
    }
}

module.exports = FabricConnection;
