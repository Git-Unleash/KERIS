require('dotenv').config();
const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const helmet = require('helmet');
const morgan = require('morgan');
const path = require('path');

const FabricConnection = require('./utils/fabricConnection');
const HealthcareService = require('./services/healthcareService');
const HealthcareController = require('./controllers/healthcareController');
const createHealthcareRoutes = require('./routes/healthcareRoutes');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(helmet());
app.use(cors());
app.use(morgan('combined'));
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

// Static files
app.use(express.static(path.join(__dirname, '..', 'public')));

// Initialize Fabric connection
let fabricConnection;
let healthcareService;

async function initializeBlockchain() {
    try {
        fabricConnection = new FabricConnection();
        const connected = await fabricConnection.initialize();
        
        if (!connected) {
            throw new Error('Failed to connect to blockchain');
        }

        healthcareService = new HealthcareService(fabricConnection.getContract());
        const healthcareController = new HealthcareController(healthcareService);

        // Setup routes
        app.use('/api/healthcare', createHealthcareRoutes(healthcareController));

        // Health check
        app.get('/health', (req, res) => {
            res.json({ 
                status: 'healthy', 
                message: 'KERIS Healthcare Blockchain API is running',
                timestamp: new Date().toISOString()
            });
        });

        // API documentation
        app.get('/api', (req, res) => {
            res.json({
                name: 'KERIS Healthcare Blockchain API',
                version: '1.0.0',
                endpoints: {
                    'POST /api/healthcare/users': 'Register new user (doctor/patient)',
                    'GET /api/healthcare/users/:userID': 'Get user information',
                    'POST /api/healthcare/records': 'Create health record',
                    'GET /api/healthcare/records/:recordID?requestorID=': 'Get health record',
                    'PUT /api/healthcare/records/:recordID': 'Update health record',
                    'GET /api/healthcare/patients/:patientID/records?requestorID=': 'Get patient records',
                    'GET /api/healthcare/records?requestorID=': 'Get all records (doctors only)'
                }
            });
        });

        // Catch-all route
        app.get('*', (req, res) => {
            res.status(404).json({ error: 'Endpoint not found' });
        });

        // Error handling
        app.use((error, req, res, next) => {
            console.error('Error:', error);
            res.status(500).json({ error: 'Internal server error' });
        });

        // Start server
        app.listen(PORT, () => {
            console.log('🏥 KERIS Healthcare Blockchain API');
            console.log('=====================================');
            console.log(`🚀 Server running on port ${PORT}`);
            console.log(`📡 Health check: http://localhost:${PORT}/health`);
            console.log(`📖 API docs: http://localhost:${PORT}/api`);
            console.log(`🔗 Blockchain: Connected to ${process.env.FABRIC_NETWORK_NAME}`);
            console.log('=====================================');
        });

    } catch (error) {
        console.error('❌ Failed to initialize application:', error);
        process.exit(1);
    }
}

// Graceful shutdown
process.on('SIGINT', async () => {
    console.log('\n🔄 Shutting down gracefully...');
    if (fabricConnection) {
        await fabricConnection.disconnect();
    }
    process.exit(0);
});

// Initialize application
initializeBlockchain();
