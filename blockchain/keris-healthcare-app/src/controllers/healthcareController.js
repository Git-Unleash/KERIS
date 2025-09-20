class HealthcareController {
    constructor(healthcareService) {
        this.healthcareService = healthcareService;
    }

    // User endpoints
    async registerUser(req, res) {
        const { userID, name, role, email, additionalInfo } = req.body;
        
        if (!userID || !name || !role || !email) {
            return res.status(400).json({ error: 'Missing required fields' });
        }

        const result = await this.healthcareService.registerUser(userID, name, role, email, additionalInfo || '');
        
        if (result.success) {
            res.status(201).json(result);
        } else {
            res.status(400).json(result);
        }
    }

    async getUser(req, res) {
        const { userID } = req.params;
        
        const result = await this.healthcareService.getUser(userID);
        
        if (result.success) {
            res.json(result);
        } else {
            res.status(404).json(result);
        }
    }

    // Health record endpoints
    async createHealthRecord(req, res) {
        const { recordID, patientID, doctorID, diagnosis, treatment, medications, notes, recordType } = req.body;
        
        if (!recordID || !patientID || !doctorID || !diagnosis) {
            return res.status(400).json({ error: 'Missing required fields' });
        }

        const result = await this.healthcareService.createHealthRecord(
            recordID, patientID, doctorID, diagnosis, treatment || '', 
            medications || [], notes || '', recordType || 'consultation'
        );
        
        if (result.success) {
            res.status(201).json(result);
        } else {
            res.status(400).json(result);
        }
    }

    async getHealthRecord(req, res) {
        const { recordID } = req.params;
        const { requestorID } = req.query;
        
        if (!requestorID) {
            return res.status(400).json({ error: 'requestorID is required' });
        }

        const result = await this.healthcareService.getHealthRecord(recordID, requestorID);
        
        if (result.success) {
            res.json(result);
        } else {
            res.status(403).json(result);
        }
    }

    async updateHealthRecord(req, res) {
        const { recordID } = req.params;
        const { doctorID, diagnosis, treatment, medications, notes } = req.body;
        
        const result = await this.healthcareService.updateHealthRecord(
            recordID, doctorID, diagnosis, treatment, medications || [], notes || ''
        );
        
        if (result.success) {
            res.json(result);
        } else {
            res.status(400).json(result);
        }
    }

    async getPatientRecords(req, res) {
        const { patientID } = req.params;
        const { requestorID } = req.query;
        
        if (!requestorID) {
            return res.status(400).json({ error: 'requestorID is required' });
        }

        const result = await this.healthcareService.getPatientRecords(patientID, requestorID);
        
        if (result.success) {
            res.json(result);
        } else {
            res.status(403).json(result);
        }
    }

    async getAllRecords(req, res) {
        const { requestorID } = req.query;
        
        if (!requestorID) {
            return res.status(400).json({ error: 'requestorID is required' });
        }

        const result = await this.healthcareService.getAllRecords(requestorID);
        
        if (result.success) {
            res.json(result);
        } else {
            res.status(403).json(result);
        }
    }
}

module.exports = HealthcareController;
