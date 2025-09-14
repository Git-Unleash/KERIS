// App.jsx
import React from "react";
import { BrowserRouter as Router, Routes, Route } from "react-router-dom";
import AadhaarPage from "./aadhar";
import OtpPage from "./otppage";



function App() {
  return (
    <Router>
      <Routes>
        <Route path="/" element={<AadhaarPage />} />
        <Route path="/otp" element={<OtpPage />} />
      </Routes>
    </Router>
  );
}

export default App;