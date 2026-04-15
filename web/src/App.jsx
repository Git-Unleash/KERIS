// App.jsx
import React from "react";
import { BrowserRouter as Router, Routes, Route } from "react-router-dom";
import Login from "./pages/auth/Login";
import DoctorDashboard from "./pages/doctor/DoctorDashboard";
import Layout from "./components/Layout";
import AddPatient from "./pages/doctor/AddPatient";
import PatientDetails from "./pages/doctor/PatientDetails";
import ViewDetails from "./pages/doctor/viewDetails";
import Developer from "./devloper";
import AdminDashboard from "./pages/admin/AdminDashboard";
import Heatmap from "./pages/doctor/Heatmap";
import Profile from "./pages/doctor/Profile";

function App() {
  return (
    <Router>
      <Routes>
        <Route path="/" element={<Login />} />
        <Route path="/doctor/profile" element={<Profile />} /> {/* Add this line */}
        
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
        
        <Route
          path="/doctor/view-details"
          element={
            <Layout>
              <ViewDetails />
            </Layout>
          }
        />
        
        <Route
          path="/doctor/heatmap"
          element={
            <Layout>
              <Heatmap />
            </Layout>
          }
        />
        
        <Route path="/dev" element={<Developer />} />
        
        <Route path="/admindash" element={<AdminDashboard />} />
      </Routes>
    </Router>
  );
}

export default App;
