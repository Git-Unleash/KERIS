// App.jsx
import React from "react";
import { BrowserRouter as Router, Routes, Route } from "react-router-dom";
import Login from "./pages/auth/Login";
import DoctorDashboard from "./pages/doctor/DoctorDashboard";
import Layout from "./components/Layout";
import AddPatient from "./pages/doctor/AddPatient";
import PatientDetails from "./pages/doctor/PatientDetails";
import Developer from "./devloper";



function App() {
  return (
    <Router>
      <Routes>
        <Route path="/" element={<Login />} />
        
        <Route
          path="/doctor/dashboard"
          element={
            <Layout>
              <DoctorDashboard />
            </Layout>
          }
        />
        <Route
          path="/doctor/add-patient"
          element={
            <Layout>
              <AddPatient />
            </Layout>
          }
        />
        <Route
  path="/doctor/patient-details"
  element={
    <Layout>
      <PatientDetails />
    </Layout>
  }
/>
      <Route path="/dev" element={<Developer />} />
      </Routes>
    </Router>
  );
}

export default App;