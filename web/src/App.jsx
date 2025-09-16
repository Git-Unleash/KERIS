// App.jsx
import React from "react";
import { BrowserRouter as Router, Routes, Route } from "react-router-dom";
import AadhaarPage from "./aadhar";
import OtpPage from "./otppage";
import DeveloperAdminPanel from "./devloper";



function App() {
  return (
    <Router>
      <Routes>
        <Route path="/" element={<AadhaarPage />} />
        <Route path="/otp" element={<OtpPage />} />
        <Route path="/dev" element={<DeveloperAdminPanel />} />
      </Routes>
    </Router>
  );
}

export default App;