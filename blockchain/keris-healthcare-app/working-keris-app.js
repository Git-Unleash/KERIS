const express = require('express');
const { execSync } = require('child_process');
const path = require('path');
const fabricRoot = '/home/pranaav/programming/trial/KERIS/blockchain/fabric-samples';
const testNetworkPath = path.join(fabricRoot, 'test-network');
const fabricBinPath = path.join(fabricRoot, 'bin');
const peerBinary = path.join(fabricBinPath, 'peer');


const app = express();
app.use(express.json());
app.use(express.static('public'));

// Environment for peer commands
const peerEnv = {
    ...process.env,
    FABRIC_CFG_PATH: path.join(testNetworkPath, '..', 'config'),
    CORE_PEER_TLS_ENABLED: 'true',
    CORE_PEER_LOCALMSPID: 'Org1MSP',
    CORE_PEER_TLS_ROOTCERT_FILE: path.join(testNetworkPath, 'organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt'),
    CORE_PEER_MSPCONFIGPATH: path.join(testNetworkPath, 'organizations/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp'),
    CORE_PEER_ADDRESS: 'localhost:7051'
};

// Helper function to execute peer commands
function executePeerCommand(command) {
    try {
        const result = execSync(command, {
            cwd: testNetworkPath,
            env: peerEnv,
            stdio: ['pipe', 'pipe', 'pipe'],
            timeout: 30000
        });
        return result.toString().trim();
    } catch (error) {
        throw new Error(error.stderr ? error.stderr.toString() : error.message);
    }
}

// API Routes

// Health check
app.get('/health', (req, res) => {
    res.json({
        status: 'healthy',
        message: 'KERIS Healthcare Blockchain API',
        timestamp: new Date().toISOString(),
        blockchain: 'connected via peer CLI'
    });
});

// API documentation
app.get('/api', (req, res) => {
    res.json({
        name: 'KERIS Healthcare Blockchain API',
        version: '1.0.0',
        status: 'running',
        endpoints: {
            'GET /health': 'System health check',
            'POST /api/healthcare/users': 'Register new user (doctor/patient)',
            'GET /api/healthcare/users/:userID': 'Get user information',
            'POST /api/healthcare/records': 'Create health record',
            'GET /api/healthcare/records/:recordID': 'Get health record',
            'PUT /api/healthcare/records/:recordID': 'Update health record',
            'GET /api/healthcare/patients/:patientID/records': 'Get patient records',
            'GET /api/healthcare/records': 'Get all records (doctors only)'
        }
    });
});

// Register user
app.post('/api/healthcare/users', async (req, res) => {
    try {
        const { userID, name, role, email, additionalInfo } = req.body;
        
        if (!userID || !name || !role || !email) {
            return res.status(400).json({ success: false, message: 'Missing required fields' });
        }

        const invokeCmd = `peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com --tls --cafile "${testNetworkPath}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem" -C healthchannel -n healthcare --peerAddresses localhost:7051 --tlsRootCertFiles "${testNetworkPath}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt" --peerAddresses localhost:9051 --tlsRootCertFiles "${testNetworkPath}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt" -c '{"function":"RegisterUser","Args":["${userID}","${name}","${role}","${email}","${additionalInfo || ''}"]}'`;

        executePeerCommand(invokeCmd);
        
        res.json({ success: true, message: `User ${userID} registered successfully` });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
});

// Get user
app.get('/api/healthcare/users/:userID', async (req, res) => {
    try {
        const { userID } = req.params;
        
        const queryCmd = `peer chaincode query -C healthchannel -n healthcare -c '{"function":"GetUser","Args":["${userID}"]}'`;
        const result = executePeerCommand(queryCmd);
        
        const userData = JSON.parse(result);
        res.json({ success: true, data: userData });
    } catch (error) {
        if (error.message.includes('does not exist')) {
            res.status(404).json({ success: false, message: `User ${req.params.userID} not found` });
        } else {
            res.status(500).json({ success: false, message: error.message });
        }
    }
});

// Create health record
app.post('/api/healthcare/records', async (req, res) => {
    try {
        const { recordID, patientID, doctorID, diagnosis, treatment, medications, notes, recordType } = req.body;
        
        if (!recordID || !patientID || !doctorID || !diagnosis) {
            return res.status(400).json({ success: false, message: 'Missing required fields' });
        }

        const medicationsJson = JSON.stringify(medications || []);
        
        const invokeCmd = `peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com --tls --cafile "${testNetworkPath}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem" -C healthchannel -n healthcare --peerAddresses localhost:7051 --tlsRootCertFiles "${testNetworkPath}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt" --peerAddresses localhost:9051 --tlsRootCertFiles "${testNetworkPath}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt" -c '{"function":"CreateHealthRecord","Args":["${recordID}","${patientID}","${doctorID}","${diagnosis}","${treatment || ''}","${medicationsJson}","${notes || ''}","${recordType || 'consultation'}"]}'`;

        executePeerCommand(invokeCmd);
        
        res.json({ success: true, message: `Health record ${recordID} created successfully` });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
});

// Get health record
app.get('/api/healthcare/records/:recordID', async (req, res) => {
    try {
        const { recordID } = req.params;
        const { requestorID } = req.query;
        
        if (!requestorID) {
            return res.status(400).json({ success: false, message: 'requestorID is required' });
        }

        const queryCmd = `peer chaincode query -C healthchannel -n healthcare -c '{"function":"GetHealthRecord","Args":["${recordID}","${requestorID}"]}'`;
        const result = executePeerCommand(queryCmd);
        
        const recordData = JSON.parse(result);
        res.json({ success: true, data: recordData });
    } catch (error) {
        if (error.message.includes('does not exist') || error.message.includes('can only access')) {
            res.status(403).json({ success: false, message: error.message });
        } else {
            res.status(500).json({ success: false, message: error.message });
        }
    }
});

// Update health record
app.put('/api/healthcare/records/:recordID', async (req, res) => {
    try {
        const { recordID } = req.params;
        const { doctorID, diagnosis, treatment, medications, notes } = req.body;
        
        if (!doctorID || !diagnosis) {
            return res.status(400).json({ success: false, message: 'Missing required fields' });
        }

        const medicationsJson = JSON.stringify(medications || []);
        
        const invokeCmd = `peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com --tls --cafile "${testNetworkPath}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem" -C healthchannel -n healthcare --peerAddresses localhost:7051 --tlsRootCertFiles "${testNetworkPath}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt" --peerAddresses localhost:9051 --tlsRootCertFiles "${testNetworkPath}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt" -c '{"function":"UpdateHealthRecord","Args":["${recordID}","${doctorID}","${diagnosis}","${treatment || ''}","${medicationsJson}","${notes || ''}"]}'`;

        executePeerCommand(invokeCmd);
        
        res.json({ success: true, message: `Health record ${recordID} updated successfully` });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
});

// Get patient records
app.get('/api/healthcare/patients/:patientID/records', async (req, res) => {
    try {
        const { patientID } = req.params;
        const { requestorID } = req.query;
        
        if (!requestorID) {
            return res.status(400).json({ success: false, message: 'requestorID is required' });
        }

        const queryCmd = `peer chaincode query -C healthchannel -n healthcare -c '{"function":"GetPatientRecords","Args":["${patientID}","${requestorID}"]}'`;
        const result = executePeerCommand(queryCmd);
        
        const recordData = JSON.parse(result);
        res.json({ success: true, data: recordData });
    } catch (error) {
        if (error.message.includes('can only access')) {
            res.status(403).json({ success: false, message: error.message });
        } else {
            res.status(500).json({ success: false, message: error.message });
        }
    }
});

// Get all records
app.get('/api/healthcare/records', async (req, res) => {
    try {
        const { requestorID } = req.query;
        
        if (!requestorID) {
            return res.status(400).json({ success: false, message: 'requestorID is required' });
        }

        const queryCmd = `peer chaincode query -C healthchannel -n healthcare -c '{"function":"GetAllRecords","Args":["${requestorID}"]}'`;
        const result = executePeerCommand(queryCmd);
        
        const recordData = JSON.parse(result);
        res.json({ success: true, data: recordData });
    } catch (error) {
        if (error.message.includes('only doctors')) {
            res.status(403).json({ success: false, message: error.message });
        } else {
            res.status(500).json({ success: false, message: error.message });
        }
    }
});

// Root route
app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

// Start server
const PORT = process.env.PORT || 3001;
app.listen(PORT, () => {
    console.log('\n🏥 KERIS Healthcare Blockchain API (Working Version)');
    console.log('===================================================');
    console.log(`🚀 Server running on port ${PORT}`);
    console.log(`🌐 Frontend: http://localhost:${PORT}/`);
    console.log(`📡 Health check: http://localhost:${PORT}/health`);
    console.log(`📖 API docs: http://localhost:${PORT}/api`);
    console.log(`🔗 Blockchain: Connected via peer CLI`);
    console.log('===================================================\n');
});
