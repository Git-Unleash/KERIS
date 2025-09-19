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
import UpdateVisitForm from "./pages/doctor/UpdateVisitForm";
import PatientHistory from "./pages/doctor/viewhistory";
import AdminLayout from "./components/admin/AdminLayout";
import AdminHeatmap from "./pages/admin/AdminHeatmap";
import Camp from "./pages/admin/Camp";
import DeployCamp from "./pages/admin/DeployCamp";
import CreateCamp from "./pages/admin/CreateCamp";
import TaskDetails from "./pages/admin/TaskDetails";
import AvailableTasks from "./pages/admin/AvailableTask";
import EnrolledAmbas from "./pages/admin/EnrolledAmbas";
import Verify from "./pages/admin/Verify";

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
        
        
        <Route path="/doctor/update-visit" element={<UpdateVisitForm />} />
        <Route path="/doctor/patient-history" element={<PatientHistory />} />

        <Route path="/dev" element={<Developer />} />
        <Route
          path="/admindash"
          element={
            <AdminLayout>
              <AdminDashboard />
            </AdminLayout>
          }
        />
        <Route
          path="/admin/heatmap"
          element={
            <AdminLayout>
              <AdminHeatmap />
            </AdminLayout>
          }
        />
        <Route
          path="/admin/camps"
          element={
            <AdminLayout>
              <Camp />
            </AdminLayout>
          }
        />
        <Route
          path="/admin/deploycamp"
          element={
            <AdminLayout>
              <DeployCamp />
            </AdminLayout>
          }
        />
        <Route
          path="/admin/createcamp"
          element={
            <AdminLayout>
              <CreateCamp />
            </AdminLayout>
          }
        />
        <Route
          path="/admin/tasks"
          element={
            <AdminLayout>
              <TaskDetails />
            </AdminLayout>
          }
        />
        <Route
          path="/admin/tasks/available"
          element={
            <AdminLayout>
              <AvailableTasks />
            </AdminLayout>
          }
        />
        <Route
          path="/admin/tasks/ambassadors"
          element={
            <AdminLayout>
              <EnrolledAmbas />
            </AdminLayout>
          }
        />
        <Route
          path="/admin/tasks/verification"
          element={
            <AdminLayout>
              <Verify />
            </AdminLayout>
          }
        />
        {/* Add more admin routes here, all wrapped in <AdminLayout> */}
      </Routes>
    </Router>
  );
}

export default App;
