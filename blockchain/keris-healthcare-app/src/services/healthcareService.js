class HealthcareService {
    constructor(contract) {
        this.contract = contract;
    }

    // User Management
    async registerUser(userID, name, role, email, additionalInfo) {
        try {
            await this.contract.submitTransaction('RegisterUser', userID, name, role, email, additionalInfo);
            return { success: true, message: `User ${userID} registered successfully` };
        } catch (error) {
            return { success: false, message: error.message };
        }
    }

    async getUser(userID) {
        try {
            const result = await this.contract.evaluateTransaction('GetUser', userID);
            return { success: true, data: JSON.parse(result.toString()) };
        } catch (error) {
            return { success: false, message: error.message };
        }
    }

    // Health Records Management
    async createHealthRecord(recordID, patientID, doctorID, diagnosis, treatment, medications, notes, recordType) {
        try {
            const medicationsJson = JSON.stringify(medications);
            await this.contract.submitTransaction('CreateHealthRecord', recordID, patientID, doctorID, diagnosis, treatment, medicationsJson, notes, recordType);
            return { success: true, message: `Health record ${recordID} created successfully` };
        } catch (error) {
            return { success: false, message: error.message };
        }
    }

    async getHealthRecord(recordID, requestorID) {
        try {
            const result = await this.contract.evaluateTransaction('GetHealthRecord', recordID, requestorID);
            return { success: true, data: JSON.parse(result.toString()) };
        } catch (error) {
            return { success: false, message: error.message };
        }
    }

    async updateHealthRecord(recordID, doctorID, diagnosis, treatment, medications, notes) {
        try {
            const medicationsJson = JSON.stringify(medications);
            await this.contract.submitTransaction('UpdateHealthRecord', recordID, doctorID, diagnosis, treatment, medicationsJson, notes);
            return { success: true, message: `Health record ${recordID} updated successfully` };
        } catch (error) {
            return { success: false, message: error.message };
        }
    }

    async getPatientRecords(patientID, requestorID) {
        try {
            const result = await this.contract.evaluateTransaction('GetPatientRecords', patientID, requestorID);
            return { success: true, data: JSON.parse(result.toString()) };
        } catch (error) {
            return { success: false, message: error.message };
        }
    }

    async getAllRecords(requestorID) {
        try {
            const result = await this.contract.evaluateTransaction('GetAllRecords', requestorID);
            return { success: true, data: JSON.parse(result.toString()) };
        } catch (error) {
            return { success: false, message: error.message };
        }
    }
}

module.exports = HealthcareService;
