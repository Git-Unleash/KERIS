const axios = require('axios');

const API_BASE = 'http://localhost:3000/api/healthcare';

async function testKERISHealthcare() {
    console.log('🏥 Testing KERIS Healthcare API');
    console.log('================================');

    try {
        // Test 1: Register a doctor
        console.log('1. Registering Doctor...');
        const doctorResponse = await axios.post(`${API_BASE}/users`, {
            userID: 'DOC999',
            name: 'Dr. Test Kumar',
            role: 'doctor',
            email: 'test@keris.hospital.com',
            additionalInfo: 'Emergency Medicine'
        });
        console.log('✅ Doctor registered:', doctorResponse.data);

        // Test 2: Register a patient
        console.log('\n2. Registering Patient...');
        const patientResponse = await axios.post(`${API_BASE}/users`, {
            userID: 'PAT999',
            name: 'Test Patient',
            role: 'patient',
            email: 'patient@test.com',
            additionalInfo: '1990-01-01'
        });
        console.log('✅ Patient registered:', patientResponse.data);

        // Test 3: Create health record
        console.log('\n3. Creating Health Record...');
        const recordResponse = await axios.post(`${API_BASE}/records`, {
            recordID: 'REC999',
            patientID: 'PAT999',
            doctorID: 'DOC999',
            diagnosis: 'Test Diagnosis',
            treatment: 'Test Treatment',
            medications: ['Test Medicine 1', 'Test Medicine 2'],
            notes: 'Test notes for API testing',
            recordType: 'consultation'
        });
        console.log('✅ Record created:', recordResponse.data);

        // Test 4: Query health record
        console.log('\n4. Querying Health Record...');
        const queryResponse = await axios.get(`${API_BASE}/records/REC999?requestorID=DOC999`);
        console.log('✅ Record retrieved:', queryResponse.data);

        console.log('\n🎉 All tests passed! KERIS Healthcare API is working correctly.');

    } catch (error) {
        console.error('❌ Test failed:', error.response?.data || error.message);
    }
}

// Run tests after 2 seconds (allow server to start)
setTimeout(testKERISHealthcare, 2000);
