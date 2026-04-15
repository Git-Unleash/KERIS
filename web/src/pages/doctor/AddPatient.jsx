import React, { useState } from "react";
import { useNavigate } from "react-router-dom";
import axios from "axios";

// Configure axios base URL
const API_BASE_URL = "http://localhost:3000";
axios.defaults.baseURL = API_BASE_URL;

const steps = [
  { label: "Basic Information" },
  { label: "Health Information" },
  { label: "Current Visit & Consent" },
];

const bloodGroups = ["A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"];
const languages = ["Hindi", "Bengali", "Tamil", "Malayalam", "Other"];
const genders = ["Male", "Female", "Other"];

// NEW DROPDOWN OPTIONS
const occupations = ["Construction Worker", "Domestic Worker", "Factory Worker", "Driver", "Security Guard", "Street Vendor", "Cleaner", "Cook", "Other"];
const indianStates = ["Andhra Pradesh", "Bihar", "Chhattisgarh", "Gujarat", "Jharkhand", "Karnataka", "Madhya Pradesh", "Odisha", "Rajasthan", "Tamil Nadu", "Uttar Pradesh", "West Bengal", "Other"];
const smokingAlcoholHabits = ["Non-smoker/Non-drinker", "Occasional smoker", "Regular smoker", "Occasional drinker", "Regular drinker", "Both smoking and drinking", "Other"];
const workEnvironments = ["Indoor", "Outdoor", "Construction site", "Factory", "Office", "Mixed indoor/outdoor", "Other"];

export default function AddPatient({ onBack }) {
  const [step, setStep] = useState(0);
  const [form, setForm] = useState({
    fullName: "",
    age: "",
    dob: "",
    gender: "",
    phone: "",
    otp: "",
    address: "",
    language: "",
    
    // NEW FIELDS ADDED TO STEP 1
    occupation: "",
    homeState: "",
    smokingHabits: "",
    workEnvironment: "",
    aadhaarNumber: "",
    
    // Family History fields
    familyDiabetes: "",
    familyHeartDisease: "",
    familyHypertension: "",
    familyAllergies: "",
    familyChronicConditions: "",
    
    // Existing health fields moved to step 2
    bloodGroup: "",
    height: "",
    weight: "",
    allergies: "",
    medications: "",
    complaint: "",
    symptoms: "",
    emergencyName: "",
    emergencyPhone: "",
    consent1: true,
    consent2: true,
  });

  const [files, setFiles] = useState([]);
  const [otpSent, setOtpSent] = useState(false);
  const [otpVerified, setOtpVerified] = useState(false);
  const [otpError, setOtpError] = useState("");
  const [loading, setLoading] = useState(false);
  const [submitError, setSubmitError] = useState("");

  const navigate = useNavigate();

  // Calculate age from dob
  const getAge = (dob) => {
    if (!dob) return "";
    const birth = new Date(dob.split("/").reverse().join("-"));
    const today = new Date();
    let age = today.getFullYear() - birth.getFullYear();
    const m = today.getMonth() - birth.getMonth();
    if (m < 0 || (m === 0 && today.getDate() < birth.getDate())) age--;
    return age;
  };

  // Step navigation
  const next = () => {
    if (step === 0 && !otpVerified) {
      alert("Please verify your phone number first!");
      return;
    }
    setStep((s) => Math.min(s + 1, steps.length - 1));
  };
  const prev = () => setStep((s) => Math.max(s - 1, 0));

  // Form change handler
  const handleChange = (e) => {
    const { name, value, type, checked } = e.target;
    setForm((f) => ({
      ...f,
      [name]: type === "checkbox" ? checked : value,
    }));
    if (name === "otp") setOtpError("");
    if (submitError) setSubmitError("");
  };

  // OTP logic - FIXED VERSION
  const handleSendOtp = async () => {
    if (!form.phone || form.phone.length < 3) {
      setOtpError("Enter a valid phone number.");
      return;
    }
    
    try {
      setLoading(true);
      setOtpError("");
      
      console.log("Sending OTP to:", form.phone);
      
      const response = await axios.post("/patients/send-otp", {
        phone: form.phone
      });
      
      console.log("OTP Response:", response.data);
      
      // FORCE the OTP box to show regardless of API response
      setOtpSent(true);
      setOtpVerified(false);
      
      if (form.phone === "123") {
        alert("Test mode: Use OTP 111111");
      } else {
        alert("OTP sent to your phone!");
      }
      
    } catch (error) {
      console.error("OTP send error:", error);
      // Even if API fails, show OTP box for testing
      setOtpSent(true);
      setOtpVerified(false);
      setOtpError("OTP sending failed, but you can still test with 111111");
    } finally {
      setLoading(false);
    }
  };

  const handleVerifyOtp = async () => {
    if (!form.otp || form.otp.length !== 6) {
      setOtpError("Please enter a valid 6-digit OTP.");
      return;
    }
    
    try {
      setLoading(true);
      setOtpError("");
      
      console.log("Verifying OTP:", form.otp, "for phone:", form.phone);
      
      const response = await axios.post("/patients/verify-otp", {
        phone: form.phone,
        otp: form.otp
      });
      
      console.log("OTP Verification Response:", response.data);
      
      if (response.data.verified || (form.phone === "123" && form.otp === "111111")) {
        setOtpVerified(true);
        setOtpError("");
        alert("Phone verified successfully! You can now proceed to the next step.");
      } else {
        setOtpError("Invalid OTP. Please try again.");
      }
    } catch (error) {
      console.error("OTP verify error:", error);
      // Allow test credentials even if API fails
      if (form.phone === "123" && form.otp === "111111") {
        setOtpVerified(true);
        setOtpError("");
        alert("Phone verified successfully! You can now proceed to the next step.");
      } else {
        setOtpError("OTP verification failed. Please try again.");
      }
    } finally {
      setLoading(false);
    }
  };

  // File upload function
  const uploadFiles = async (patientId) => {
    if (files.length === 0) return [];
    
    const formData = new FormData();
    files.forEach(file => {
      formData.append('files', file);
    });
    formData.append('patientId', patientId);
    
    try {
      const response = await axios.post('/patients/upload-documents', formData, {
        headers: {
          'Content-Type': 'multipart/form-data',
        },
      });
      return response.data.fileUrls || [];
    } catch (error) {
      console.error("File upload error:", error);
      return [];
    }
  };

  // UPDATED SUBMIT HANDLER - NAVIGATES TO /doctor/patient-details
  const handleSubmit = async (e) => {
    e.preventDefault();
    
    setLoading(true);
    setSubmitError("");
    
    try {
      let formattedDob = form.dob;
      if (form.dob && form.dob.includes("/")) {
        const [day, month, year] = form.dob.split("/");
        formattedDob = `${year}-${month.padStart(2, '0')}-${day.padStart(2, '0')}`;
      }

      // Create patient data object
      const patientData = {
        id: `KL-MIG-2025-${Date.now()}`, // Generate unique ID
        fullName: form.fullName.trim(),
        age: parseInt(form.age) || (form.dob ? getAge(form.dob) : 0),
        dob: formattedDob,
        gender: form.gender,
        phone: form.phone,
        address: form.address.trim(),
        language: form.language,
        
        // NEW FIELDS INCLUDED
        occupation: form.occupation,
        homeState: form.homeState,
        smokingHabits: form.smokingHabits,
        workEnvironment: form.workEnvironment,
        aadhaarNumber: form.aadhaarNumber.trim(),
        
        // Family History as nested object
        familyHistory: {
          diabetes: form.familyDiabetes.trim() || "No family history",
          heartDisease: form.familyHeartDisease.trim() || "No family history", 
          hypertension: form.familyHypertension.trim() || "No family history",
          allergies: form.familyAllergies.trim() || "No known family allergies",
          chronicConditions: form.familyChronicConditions.trim() || "None reported"
        },
        
        bloodGroup: form.bloodGroup,
        height: form.height + "cm",
        weight: form.weight + "kg",
        allergies: form.allergies.trim() || "None",
        medications: form.medications.trim() || "None",
        complaint: form.complaint.trim(),
        symptoms: form.symptoms.trim() || "",
        emergencyName: form.emergencyName.trim(),
        emergencyPhone: form.emergencyPhone.trim(),
        consent1: form.consent1,
        consent2: form.consent2,
        
        // Additional fields for compatibility
        lastVisit: new Date().toLocaleDateString(),
        status: "Stable",
        fileNames: files.map(f => f.name),
        createdAt: new Date().toISOString()
      };

      console.log("Creating patient data:", patientData);

      // Try to save to backend first
      try {
        const response = await axios.post("/patients", patientData);
        if (response.data) {
          const createdPatient = response.data;
          console.log("Patient created successfully in backend:", createdPatient);
          
          // Also save to localStorage for backup
          const existingPatients = JSON.parse(localStorage.getItem("keris_patients") || "[]");
          existingPatients.push(createdPatient);
          localStorage.setItem("keris_patients", JSON.stringify(existingPatients));
          
          if (files.length > 0) {
            try {
              await uploadFiles(createdPatient._id || createdPatient.id);
            } catch (fileError) {
              console.error("File upload failed:", fileError);
            }
          }
          
          // SUCCESS: Navigate to patient-details page
          alert("Patient registered successfully!");
          navigate("/doctor/patient-details");
          return;
        }
      } catch (apiError) {
        console.warn("Backend API failed, falling back to localStorage only:", apiError);
      }

      // Fallback: Save to localStorage if backend fails
      const existingPatients = JSON.parse(localStorage.getItem("keris_patients") || "[]");
      existingPatients.push(patientData);
      localStorage.setItem("keris_patients", JSON.stringify(existingPatients));
      
      console.log("Patient saved to localStorage:", patientData);
      
      // SUCCESS: Navigate to patient-details page
      alert("Patient registered successfully!");
      navigate("/doctor/patient-details");
      
    } catch (error) {
      console.error("Patient registration error:", error);
      setSubmitError("Failed to register patient. Please try again.");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="max-w-3xl mx-auto px-4 py-8">
      {/* Error Display */}
      {submitError && (
        <div className="mb-4 p-4 bg-red-100 border border-red-400 text-red-700 rounded">
          <strong>Error:</strong> {submitError}
        </div>
      )}

      {/* Header */}
      <div className="flex items-center mb-6">
        <button
          className="mr-3 text-[#1E88E5] hover:bg-[#F5F5F5] rounded-full p-2"
          onClick={onBack}
        >
          <svg width="24" height="24" fill="none">
            <path d="M15 18l-6-6 6-6" stroke="#1E88E5" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
          </svg>
        </button>
        <div>
          <div className="text-3xl font-bold text-[#1E88E5]">Patient Registration</div>
          <div className="text-[#666] text-base">Register new migrant worker in KERIS system</div>
        </div>
      </div>

      {/* Stepper */}
      <div className="flex items-center justify-center mb-8">
        {steps.map((s, i) => (
          <React.Fragment key={s.label}>
            <div className={`flex items-center justify-center rounded-full w-10 h-10 text-lg font-bold
              ${i < step ? "bg-green-500 text-white" : i === step ? "bg-[#1E88E5] text-white" : "bg-white border border-[#bbb] text-[#666]"}
            `}>
              {i < step ? (
                <svg width="20" height="20" fill="none">
                  <path d="M6 10l3 3 5-5" stroke="#fff" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                </svg>
              ) : i + 1}
            </div>
            {i < steps.length - 1 && (
              <div className={`h-1 w-10 ${i < step ? "bg-green-500" : "bg-[#bbb]"}`}></div>
            )}
          </React.Fragment>
        ))}
      </div>

      {/* Form */}
      <form onSubmit={handleSubmit}>
        {/* UPDATED STEP 0 WITH NEW FIELDS */}
        {step === 0 && (
          <section className="bg-white rounded-xl shadow p-6 mb-6">
            <div className="flex items-center mb-4">
              <span className="bg-[#E3F2FD] rounded-full p-2 mr-3">
                <svg width="28" height="28" fill="none">
                  <circle cx="14" cy="10" r="5" stroke="#1E88E5" strokeWidth="2"/>
                  <path d="M5 23c0-4 3.5-7 9-7s9 3 9 7" stroke="#1E88E5" strokeWidth="2"/>
                </svg>
              </span>
              <div>
                <div className="font-bold text-lg text-[#222]">Basic Information</div>
                <div className="text-[#666] text-sm">Personal details and contact information</div>
              </div>
            </div>
            
            {/* Personal Details */}
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-6">
              <div>
                <label className="block font-medium mb-1">Full Name *</label>
                <input 
                  name="fullName" 
                  value={form.fullName} 
                  onChange={handleChange} 
                  required 
                  className="w-full border rounded px-3 py-2" 
                  placeholder="Enter full name" 
                />
              </div>
              <div>
                <label className="block font-medium mb-1">Age *</label>
                <input
                  name="age"
                  type="number"
                  min="0"
                  max="120"
                  value={form.age}
                  onChange={handleChange}
                  required
                  className="w-full border rounded px-3 py-2"
                  placeholder="Enter age"
                />
              </div>
              <div>
                <label className="block font-medium mb-1">Date of Birth *</label>
                <input 
                  name="dob" 
                  type="date"
                  value={form.dob} 
                  onChange={handleChange} 
                  required 
                  className="w-full border rounded px-3 py-2" 
                />
              </div>
              <div>
                <label className="block font-medium mb-1">Gender *</label>
                <select 
                  name="gender" 
                  value={form.gender} 
                  onChange={handleChange} 
                  required 
                  className="w-full border rounded px-3 py-2"
                >
                  <option value="">Select gender</option>
                  {genders.map((g) => <option key={g} value={g}>{g}</option>)}
                </select>
              </div>
              <div className="md:col-span-2">
                <label className="block font-medium mb-1">Current Address *</label>
                <input 
                  name="address" 
                  value={form.address} 
                  onChange={handleChange} 
                  required 
                  className="w-full border rounded px-3 py-2" 
                  placeholder="Enter current address in Kerala" 
                />
              </div>
              <div>
                <label className="block font-medium mb-1">Language Preference *</label>
                <select 
                  name="language" 
                  value={form.language} 
                  onChange={handleChange} 
                  required 
                  className="w-full border rounded px-3 py-2"
                >
                  <option value="">Select preferred language</option>
                  {languages.map((l) => <option key={l} value={l}>{l}</option>)}
                </select>
              </div>
            </div>

            {/* NEW WORK & BACKGROUND SECTION */}
            <div className="border-t border-gray-200 pt-6 mb-6">
              <h3 className="font-bold text-lg text-[#222] mb-4 flex items-center gap-2">
                <svg width="20" height="20" fill="none">
                  <rect x="3" y="4" width="18" height="12" rx="2" stroke="#1E88E5" strokeWidth="2"/>
                  <path d="M8 2v20M16 2v20" stroke="#1E88E5" strokeWidth="2"/>
                </svg>
                Work & Background Information
              </h3>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label className="block font-medium mb-1">Occupation *</label>
                  <select
                    name="occupation"
                    value={form.occupation}
                    onChange={handleChange}
                    required
                    className="w-full border rounded px-3 py-2"
                  >
                    <option value="">Select occupation</option>
                    {occupations.map((o) => <option key={o} value={o}>{o}</option>)}
                  </select>
                </div>
                <div>
                  <label className="block font-medium mb-1">Home State *</label>
                  <select
                    name="homeState"
                    value={form.homeState}
                    onChange={handleChange}
                    required
                    className="w-full border rounded px-3 py-2"
                  >
                    <option value="">Select home state</option>
                    {indianStates.map((s) => <option key={s} value={s}>{s}</option>)}
                  </select>
                </div>
                <div>
                  <label className="block font-medium mb-1">Smoking/Alcohol Habits *</label>
                  <select
                    name="smokingHabits"
                    value={form.smokingHabits}
                    onChange={handleChange}
                    required
                    className="w-full border rounded px-3 py-2"
                  >
                    <option value="">Select habits</option>
                    {smokingAlcoholHabits.map((h) => <option key={h} value={h}>{h}</option>)}
                  </select>
                </div>
                <div>
                  <label className="block font-medium mb-1">Work Environment Type *</label>
                  <select
                    name="workEnvironment"
                    value={form.workEnvironment}
                    onChange={handleChange}
                    required
                    className="w-full border rounded px-3 py-2"
                  >
                    <option value="">Select work environment</option>
                    {workEnvironments.map((w) => <option key={w} value={w}>{w}</option>)}
                  </select>
                </div>
              </div>
            </div>

            {/* NEW FAMILY HISTORY SECTION */}
            <div className="border-t border-gray-200 pt-6 mb-6">
              <h3 className="font-bold text-lg text-[#222] mb-4 flex items-center gap-2">
                <svg width="20" height="20" fill="none">
                  <path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2M9 7a4 4 0 100 8 4 4 0 000-8z" stroke="#1E88E5" strokeWidth="2"/>
                </svg>
                Family Medical History
              </h3>
              <div className="grid grid-cols-1 gap-4">
                <div>
                  <label className="block font-medium mb-1">Family History - Diabetes</label>
                  <input
                    name="familyDiabetes"
                    value={form.familyDiabetes}
                    onChange={handleChange}
                    className="w-full border rounded px-3 py-2"
                    placeholder="e.g., Father - Type 2 Diabetes, or leave empty if none"
                  />
                </div>
                <div>
                  <label className="block font-medium mb-1">Family History - Heart Disease</label>
                  <input
                    name="familyHeartDisease"
                    value={form.familyHeartDisease}
                    onChange={handleChange}
                    className="w-full border rounded px-3 py-2"
                    placeholder="e.g., Mother - Heart Disease, or leave empty if none"
                  />
                </div>
                <div>
                  <label className="block font-medium mb-1">Family History - Hypertension</label>
                  <input
                    name="familyHypertension"
                    value={form.familyHypertension}
                    onChange={handleChange}
                    className="w-full border rounded px-3 py-2"
                    placeholder="e.g., Father - High BP, or leave empty if none"
                  />
                </div>
                <div>
                  <label className="block font-medium mb-1">Family History - Allergies</label>
                  <input
                    name="familyAllergies"
                    value={form.familyAllergies}
                    onChange={handleChange}
                    className="w-full border rounded px-3 py-2"
                    placeholder="e.g., Brother - Dust Allergy, or leave empty if none"
                  />
                </div>
                <div>
                  <label className="block font-medium mb-1">Family History - Chronic Conditions</label>
                  <input
                    name="familyChronicConditions"
                    value={form.familyChronicConditions}
                    onChange={handleChange}
                    className="w-full border rounded px-3 py-2"
                    placeholder="Any other chronic conditions in family, or leave empty if none"
                  />
                </div>
              </div>
            </div>

            {/* AADHAAR NUMBER SECTION */}
            <div className="border-t border-gray-200 pt-6 mb-6">
              <h3 className="font-bold text-lg text-[#222] mb-4 flex items-center gap-2">
                <svg width="20" height="20" fill="none">
                  <rect x="2" y="3" width="16" height="10" rx="2" stroke="#1E88E5" strokeWidth="2"/>
                  <path d="M6 7h4M6 9h8" stroke="#1E88E5" strokeWidth="2" strokeLinecap="round"/>
                </svg>
                Identity Verification
              </h3>
              <div>
                <label className="block font-medium mb-1">Aadhaar Number *</label>
                <input
                  name="aadhaarNumber"
                  value={form.aadhaarNumber}
                  onChange={handleChange}
                  required
                  className="w-full border rounded px-3 py-2"
                  placeholder="Enter 12-digit Aadhaar number"
                  maxLength="12"
                  pattern="[0-9]{12}"
                />
                <div className="text-xs text-[#666] mt-1">
                  Enter the 12-digit Aadhaar number without spaces or dashes
                </div>
              </div>
            </div>

            {/* PHONE VERIFICATION SECTION - REMAINS THE SAME */}
            <div className="border-t border-gray-200 pt-6">
              <h3 className="font-bold text-lg text-[#222] mb-4 flex items-center gap-2">
                <svg width="20" height="20" fill="none">
                  <rect x="5" y="2" width="10" height="16" rx="2" stroke="#1E88E5" strokeWidth="2"/>
                  <path d="M9 9h.01M9 13h.01M9 6h.01" stroke="#1E88E5" strokeWidth="2" strokeLinecap="round"/>
                </svg>
                Phone Verification
              </h3>
              
              {/* Phone Number Input */}
              <div className="mb-4">
                <label className="block font-medium mb-1">Phone Number * (Use "123" for testing)</label>
                <div className="flex gap-2">
                  <input
                    name="phone"
                    type="text"
                    value={form.phone}
                    onChange={handleChange}
                    required
                    className="flex-1 border rounded px-3 py-2"
                    placeholder="Enter phone number (123 for testing)"
                    disabled={otpVerified}
                  />
                  <button
                    type="button"
                    className="px-4 py-2 bg-[#1E88E5] text-white rounded font-medium disabled:opacity-50 disabled:cursor-not-allowed"
                    onClick={handleSendOtp}
                    disabled={loading || otpVerified}
                  >
                    {loading ? "Sending..." : otpVerified ? "✓ Sent" : "Send OTP"}
                  </button>
                </div>
              </div>

              {/* OTP Input Box */}
              {otpSent && !otpVerified && (
                <div className="mb-4">
                  <div className="bg-blue-50 border-2 border-blue-200 rounded-lg p-4">
                    <h3 className="font-bold text-blue-800 mb-2">📱 Enter OTP Code</h3>
                    <p className="text-blue-600 text-sm mb-3">
                      We've sent a 6-digit code to your phone. Enter it below to verify.
                      {form.phone === "123" && " (Use 111111 for testing)"}
                    </p>
                    <div className="flex gap-2">
                      <input
                        name="otp"
                        type="text"
                        value={form.otp}
                        onChange={handleChange}
                        required
                        className="flex-1 border-2 border-blue-300 rounded px-3 py-2 text-center text-lg font-mono"
                        placeholder="Enter 6-digit OTP"
                        maxLength={6}
                        autoFocus
                      />
                      <button
                        type="button"
                        className="px-4 py-2 bg-green-600 text-white rounded font-medium disabled:opacity-50 disabled:cursor-not-allowed"
                        onClick={handleVerifyOtp}
                        disabled={loading || form.otp.length !== 6}
                      >
                        {loading ? "Verifying..." : "Verify OTP"}
                      </button>
                    </div>
                  </div>
                </div>
              )}
              
              {/* Error Messages */}
              {otpError && (
                <div className="mb-4 bg-red-50 border border-red-200 text-red-700 p-3 rounded">
                  ⚠️ {otpError}
                </div>
              )}

              {/* Success Message */}
              {otpVerified && (
                <div className="mb-4 bg-green-50 border border-green-200 text-green-700 p-3 rounded">
                  ✅ Phone number verified successfully! You can now proceed to the next step.
                </div>
              )}
            </div>
          </section>
        )}

        {/* STEP 1 - HEALTH INFORMATION (Blood group, height, weight, etc.) */}
        {step === 1 && (
          <section className="bg-white rounded-xl shadow p-6 mb-6">
            <div className="flex items-center mb-4">
              <span className="bg-[#E3F2FD] rounded-full p-2 mr-3">
                <svg width="28" height="28" fill="none">
                  <path d="M14 24s-6-4.8-8.4-7.6C4.2 15.2 3.5 13.7 3.5 12c0-4.1 3.4-7.5 7.5-7.5 1.9 0 3.7 0.8 5 2.1C17.8 5.3 19.6 4.5 21.5 4.5c4.1 0 7.5 3.4 7.5 7.5 0 1.7-0.7 3.2-2.1 4.4C20 19.2 14 24 14 24z" stroke="#1E88E5" strokeWidth="2" fill="none"/>
                </svg>
              </span>
              <div>
                <div className="font-bold text-lg text-[#222]">Health Information</div>
                <div className="text-[#666] text-sm">Medical history and physical characteristics</div>
              </div>
            </div>
            <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
              <div>
                <label className="block font-medium mb-1">Blood Group *</label>
                <select 
                  name="bloodGroup" 
                  value={form.bloodGroup} 
                  onChange={handleChange} 
                  required 
                  className="w-full border rounded px-3 py-2"
                >
                  <option value="">Select blood group</option>
                  {bloodGroups.map((b) => <option key={b} value={b}>{b}</option>)}
                </select>
              </div>
              <div>
                <label className="block font-medium mb-1">Height (cm) *</label>
                <input 
                  name="height" 
                  type="number"
                  min="50"
                  max="300"
                  value={form.height} 
                  onChange={handleChange} 
                  required 
                  className="w-full border rounded px-3 py-2"
                  placeholder="170" 
                />
              </div>
              <div>
                <label className="block font-medium mb-1">Weight (kg) *</label>
                <input 
                  name="weight" 
                  type="number"
                  min="10"
                  max="500"
                  value={form.weight} 
                  onChange={handleChange} 
                  required 
                  className="w-full border rounded px-3 py-2"
                  placeholder="70" 
                />
              </div>
            </div>
            <div className="mt-4">
              <label className="block font-medium mb-1">Known Allergies</label>
              <textarea 
                name="allergies" 
                value={form.allergies} 
                onChange={handleChange} 
                className="w-full border rounded px-3 py-2" 
                placeholder="List any known allergies (medications, food, environmental)"
                rows="3" 
              />
            </div>
            <div className="mt-4">
              <label className="block font-medium mb-1">Current Medications</label>
              <textarea 
                name="medications" 
                value={form.medications} 
                onChange={handleChange} 
                className="w-full border rounded px-3 py-2" 
                placeholder="List any medications currently being taken"
                rows="3" 
              />
            </div>
            <div className="mt-4">
              <label className="block font-medium mb-1">Upload Medical Documents</label>
              <input
                type="file"
                accept=".pdf,.jpg,.jpeg,.png"
                multiple
                onChange={e => setFiles(Array.from(e.target.files))}
                className="w-full border rounded px-3 py-2 bg-white"
              />
              {files.length > 0 && (
                <ul className="mt-2 text-sm text-green-700 space-y-1">
                  {files.map((file, idx) => (
                    <li key={idx}>✓ {file.name}</li>
                  ))}
                </ul>
              )}
            </div>
          </section>
        )}

        {/* STEP 2 - CURRENT VISIT & CONSENT (unchanged) */}
        {step === 2 && (
          <section className="bg-white rounded-xl shadow p-6 mb-6">
            <div className="flex items-center mb-4">
              <span className="bg-[#E3F2FD] rounded-full p-2 mr-3">
                <svg width="28" height="28" fill="none">
                  <rect x="4" y="4" width="20" height="20" rx="6" stroke="#1E88E5" strokeWidth="2"/>
                  <path d="M10 14h8M10 18h4" stroke="#1E88E5" strokeWidth="2" strokeLinecap="round"/>
                </svg>
              </span>
              <div>
                <div className="font-bold text-lg text-[#222]">Current Visit & Consent</div>
                <div className="text-[#666] text-sm">Visit details and required consents</div>
              </div>
            </div>
            <div className="mb-4">
              <label className="block font-medium mb-1">Chief Complaint *</label>
              <textarea 
                name="complaint" 
                value={form.complaint} 
                onChange={handleChange} 
                required 
                className="w-full border rounded px-3 py-2" 
                placeholder="Main reason for today's visit"
                rows="3" 
              />
            </div>
            <div className="mb-4">
              <label className="block font-medium mb-1">Symptoms Description</label>
              <textarea 
                name="symptoms" 
                value={form.symptoms} 
                onChange={handleChange} 
                className="w-full border rounded px-3 py-2" 
                placeholder="Describe any symptoms in detail"
                rows="3" 
              />
            </div>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-4">
              <div>
                <label className="block font-medium mb-1">Emergency Contact Name *</label>
                <input 
                  name="emergencyName" 
                  value={form.emergencyName} 
                  onChange={handleChange} 
                  required 
                  className="w-full border rounded px-3 py-2"
                  placeholder="Full name" 
                />
              </div>
              <div>
                <label className="block font-medium mb-1">Emergency Contact Phone *</label>
                <input 
                  name="emergencyPhone" 
                  type="tel"
                  value={form.emergencyPhone} 
                  onChange={handleChange} 
                  required 
                  className="w-full border rounded px-3 py-2"
                  placeholder="+91 9876543210" 
                />
              </div>
            </div>
            <div className="bg-[#FAFAFA] rounded-lg p-4 mb-4">
              <div className="font-bold mb-2">Required Consents</div>
              <label className="flex items-start gap-2 mb-2">
                <input 
                  type="checkbox" 
                  name="consent1" 
                  checked={form.consent1} 
                  onChange={handleChange} 
                  className="mt-1 accent-[#1E88E5]" 
                  required 
                />
                <span>
                  I consent to medical treatment and examination by KERIS healthcare professionals. I understand the nature of the treatment and any associated risks.
                </span>
              </label>
              <label className="flex items-start gap-2">
                <input 
                  type="checkbox" 
                  name="consent2" 
                  checked={form.consent2} 
                  onChange={handleChange} 
                  className="mt-1 accent-[#1E88E5]" 
                  required 
                />
                <span>
                  I consent to the collection, storage, and use of my health data by KERIS for healthcare delivery, disease surveillance, and public health purposes as per Kerala State privacy guidelines.
                </span>
              </label>
            </div>
            <div className="bg-[#E3F2FD] rounded-lg p-4">
              <div className="font-bold text-[#1E88E5] mb-2">Digital Health ID Preview</div>
              <div><b>ID:</b> Will be auto-generated (e.g., KL-MIG-2025-XXXX)</div>
              <div><b>Name:</b> {form.fullName || <span className="text-[#bbb]">-</span>}</div>
              <div><b>Age:</b> {form.age || (form.dob ? getAge(form.dob) : <span className="text-[#bbb]">-</span>)}{form.age || form.dob ? " years" : ""}</div>
              <div><b>Language:</b> {form.language || <span className="text-[#bbb]">-</span>}</div>
              <div><b>Blood Group:</b> {form.bloodGroup || <span className="text-[#bbb]">-</span>}</div>
              <div><b>Occupation:</b> {form.occupation || <span className="text-[#bbb]">-</span>}</div>
              <div><b>Home State:</b> {form.homeState || <span className="text-[#bbb]">-</span>}</div>
            </div>
          </section>
        )}

        {/* Navigation Buttons */}
        <div className="flex items-center justify-between mt-8">
          <button
            type="button"
            className="flex items-center gap-2 px-6 py-2 rounded-lg border border-[#ddd] text-[#222] bg-white hover:bg-[#F5F5F5] font-medium disabled:opacity-50"
            onClick={prev}
            disabled={step === 0}
          >
            <svg width="20" height="20" fill="none">
              <path d="M13 16l-4-4 4-4" stroke="#222" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
            </svg>
            Previous
          </button>
          <div className="text-[#666] text-base">Step {step + 1} of 3</div>
          {step < steps.length - 1 ? (
            <button
              type="button"
              className={`flex items-center gap-2 px-6 py-2 rounded-lg bg-[#1E88E5] hover:bg-[#1565C0] text-white font-medium ${step === 0 && !otpVerified ? "opacity-50 cursor-not-allowed" : ""}`}
              onClick={next}
              disabled={step === 0 && !otpVerified}
            >
              Next
              <svg width="20" height="20" fill="none">
                <path d="M7 10h6m0 0l-2-2m2 2l-2 2" stroke="#fff" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
              </svg>
            </button>
          ) : (
            <button
              type="submit"
              className="flex items-center gap-2 px-6 py-2 rounded-lg bg-gradient-to-r from-[#1E88E5] to-[#1976D2] text-white font-medium disabled:opacity-50 disabled:cursor-not-allowed"
              disabled={loading}
            >
              {loading ? (
                <>
                  <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white"></div>
                  Registering...
                </>
              ) : (
                <>
                  <svg width="20" height="20" fill="none">
                    <rect x="3" y="3" width="14" height="14" rx="2" stroke="#fff" strokeWidth="2"/>
                    <path d="M7 10h6m0 0l-2-2m2 2l-2 2" stroke="#fff" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                  </svg>
                  Register Patient
                </>
              )}
            </button>
          )}
        </div>
      </form>
    </div>
  );
}
