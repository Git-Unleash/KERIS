const express = require('express');
const router = express.Router();

function createHealthcareRoutes(healthcareController) {
    // User routes
    router.post('/users', (req, res) => healthcareController.registerUser(req, res));
    router.get('/users/:userID', (req, res) => healthcareController.getUser(req, res));

    // Health record routes
    router.post('/records', (req, res) => healthcareController.createHealthRecord(req, res));
    router.get('/records/:recordID', (req, res) => healthcareController.getHealthRecord(req, res));
    router.put('/records/:recordID', (req, res) => healthcareController.updateHealthRecord(req, res));
    router.get('/patients/:patientID/records', (req, res) => healthcareController.getPatientRecords(req, res));
    router.get('/records', (req, res) => healthcareController.getAllRecords(req, res));

    return router;
}

module.exports = createHealthcareRoutes;
