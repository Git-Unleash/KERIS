import React, { useState, useEffect } from "react";
import { useLocation, useNavigate } from "react-router-dom";
import axios from "axios";

// Configure axios base URL
const API_BASE_URL = "http://localhost:3000";
axios.defaults.baseURL = API_BASE_URL;

const bloodGroups = ["All Blood Groups", "A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"];

export default function PatientDetails() {
  const location = useLocation();
  const navigate = useNavigate();
  const newPatient = location.state?.patient;

  const [patients, setPatients] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [search, setSearch] = useState("");
  const [selectedPatient, setSelectedPatient] = useState(null);
  const [bloodGroup, setBloodGroup] = useState("All Blood Groups");

  // Get language flag helper function
  const getLanguageFlag = (lang) => {
    if (lang === "Hindi" || lang === "Malayalam" || lang === "Tamil") return "🇮🇳";
    if (lang === "Bengali") return "🇧🇩";
    return "🌐";
  };

  // Format date helper function
  const formatDate = (dateString) => {
    if (!dateString) return "N/A";
    const date = new Date(dateString);
    return date.toLocaleDateString("en-GB"); // DD/MM/YYYY format
  };

  // Transform backend data to match frontend structure
  const transformPatientData = (backendPatient) => {
    return {
      fullName: backendPatient.fullName,
      age: backendPatient.age,
      gender: backendPatient.gender,
      id: backendPatient.healthId || backendPatient.id,
      _id: backendPatient._id || backendPatient.id,
      language: backendPatient.language,
      languageFlag: getLanguageFlag(backendPatient.language),
      bloodGroup: backendPatient.bloodGroup,
      phone: backendPatient.phone,
      address: backendPatient.address,
      lastVisit: formatDate(backendPatient.lastVisit),
      complaint: backendPatient.complaint,
      allergies: backendPatient.allergies === "None" ? "" : backendPatient.allergies,
      medications: backendPatient.medications === "None" ? "" : backendPatient.medications,
      symptoms: backendPatient.symptoms,
      status: backendPatient.status || "Stable",
      emergencyName: backendPatient.emergencyName,
      emergencyPhone: backendPatient.emergencyPhone,
      height: backendPatient.height,
      weight: backendPatient.weight,
      fileUrls: backendPatient.fileUrls || [],
      fileNames: backendPatient.fileUrls?.map(url => url.split('/').pop()) || backendPatient.fileNames || [],
      createdAt: backendPatient.createdAt,
      updatedAt: backendPatient.updatedAt,
      homeState: backendPatient.homeState,
      occupation: backendPatient.occupation,
      currentEmployer: backendPatient.currentEmployer,
      preferredLanguage: backendPatient.preferredLanguage || backendPatient.language,
      smokingHabits: backendPatient.smokingHabits,
      workEnvironment: backendPatient.workEnvironment,
      aadhaarNumber: backendPatient.aadhaarNumber,
      familyHistory: backendPatient.familyHistory || {},
      dob: backendPatient.dob,
      consent1: backendPatient.consent1,
      consent2: backendPatient.consent2,
    };
  };

  // Handle View Details - Direct navigation without OTP
  const handleViewDetails = (patient) => {
    navigate('/doctor/view-details', { state: { patient } });
  };

  // Handle View History - Direct navigation without OTP
  const handleViewHistory = (patient) => {
    navigate('/doctor/patient-history', { state: { patient } });
  };

  // UPDATED: Load patients from both localStorage and backend
  const loadPatients = async () => {
    try {
      setLoading(true);
      setError("");
      
      console.log("Loading patients from localStorage and backend...");
      
      // Load from localStorage first
      const storedPatients = JSON.parse(localStorage.getItem("keris_patients") || "[]");
      console.log("LocalStorage patients:", storedPatients.length);
      
      let allPatients = [];
      
      // Try to fetch from backend
      try {
        const response = await axios.get("/patients");
        console.log("Backend response:", response.data);
        
        if (response.data && Array.isArray(response.data)) {
          const backendPatients = response.data.map(transformPatientData);
          
          // Merge localStorage and backend patients, avoiding duplicates
          const mergedPatients = [...storedPatients];
          
          backendPatients.forEach(backendPatient => {
            const existsInLocal = mergedPatients.find(p => 
              p.id === backendPatient.id || 
              p._id === backendPatient._id ||
              p.phone === backendPatient.phone
            );
            
            if (!existsInLocal) {
              mergedPatients.push(backendPatient);
            }
          });
          
          allPatients = mergedPatients;
        } else {
          // If backend fails, use localStorage only
          allPatients = storedPatients;
        }
      } catch (apiError) {
        console.warn("Backend API failed, using localStorage only:", apiError);
        allPatients = storedPatients;
      }
      
      // Add new patient from registration if exists and not already in list
      if (newPatient) {
        const existingPatient = allPatients.find(p => 
          p.id === newPatient.id || 
          p._id === newPatient._id ||
          p.phone === newPatient.phone
        );
        
        if (!existingPatient) {
          const transformedNewPatient = transformPatientData(newPatient);
          allPatients = [transformedNewPatient, ...allPatients];
          setSelectedPatient(transformedNewPatient);
        }
      }
      
      // Transform localStorage patients to ensure consistent structure
      const transformedPatients = allPatients.map(patient => {
        // If patient is already transformed, return as is
        if (patient.languageFlag) return patient;
        // Otherwise transform it
        return transformPatientData(patient);
      });
      
      setPatients(transformedPatients);
      
      if (!selectedPatient && transformedPatients.length > 0) {
        setSelectedPatient(transformedPatients[0]);
      }
      
      if (transformedPatients.length === 0) {
        setError("No patients found");
      }
      
    } catch (err) {
      console.error("Error loading patients:", err);
      setError("Failed to load patients. Please try again.");
    } finally {
      setLoading(false);
    }
  };

  // Load patients on component mount and when storage changes
  useEffect(() => {
    loadPatients();
    
    // Listen for changes from other tabs/windows
    const handleStorageChange = () => {
      loadPatients();
    };
    
    window.addEventListener("storage", handleStorageChange);
    return () => window.removeEventListener("storage", handleStorageChange);
  }, [newPatient]);

  // Filter patients based on search and blood group
  const filteredPatients = patients.filter((p) =>
    (p.fullName?.toLowerCase().includes(search.toLowerCase()) ||
      p.id?.toLowerCase().includes(search.toLowerCase()) ||
      p.phone?.includes(search)) &&
    (bloodGroup === "All Blood Groups" || p.bloodGroup === bloodGroup)
  );

  // Update selected patient when filters change
  useEffect(() => {
    if (!filteredPatients.find(p => p._id === selectedPatient?._id)) {
      setSelectedPatient(filteredPatients[0] || null);
    }
  }, [search, bloodGroup, filteredPatients, selectedPatient]);

  // Refresh patients data
  const handleRefresh = () => {
    loadPatients();
  };

  if (loading) {
    return (
      <div className="min-h-screen bg-[#F5F5F5] flex items-center justify-center">
        <div className="text-center">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-[#1E88E5] mx-auto mb-4"></div>
          <p className="text-[#666]">Loading patients...</p>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-[#F5F5F5] py-8 px-4">
      <div className="max-w-6xl mx-auto">
        {/* Header with Refresh Button */}
        <div className="flex items-center justify-between mb-6">
          <div>
            <h1 className="text-3xl font-bold text-[#1E88E5]">Patient Records</h1>
            <p className="text-[#666]">KERIS Migrant Worker Health System</p>
          </div>
          <button
            onClick={handleRefresh}
            className="flex items-center gap-2 px-4 py-2 bg-[#1E88E5] text-white rounded-lg hover:bg-[#1976D2] transition"
          >
            <svg width="16" height="16" fill="none" viewBox="0 0 24 24">
              <path d="M4 4v6h6M20 20v-6h-6" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
              <path d="M20.91 9A9 9 0 1 0 15 4l5 5M3.09 15A9 9 0 1 0 9 20l-5-5" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
            </svg>
            Refresh
          </button>
        </div>

        {/* Error Display */}
        {error && (
          <div className="mb-6 p-4 bg-red-100 border border-red-400 text-red-700 rounded-lg">
            <div className="flex items-center gap-2">
              <svg width="20" height="20" fill="none" viewBox="0 0 24 24">
                <path d="M12 9v3.75m-9.303 3.376c-.866 1.5.217 3.374 1.948 3.374h14.71c1.73 0 2.813-1.874 1.948-3.374L13.949 3.378c-.866-1.5-3.032-1.5-3.898 0L2.697 16.126zM12 15.75h.007v.008H12v-.008z" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/>
              </svg>
              <strong>Error:</strong> {error}
            </div>
            <button
              onClick={handleRefresh}
              className="mt-2 text-sm underline hover:no-underline"
            >
              Try again
            </button>
          </div>
        )}

        {/* Statistics Bar */}
        <div className="grid grid-cols-1 md:grid-cols-4 gap-4 mb-6">
          <div className="bg-white rounded-lg p-4 shadow">
            <div className="text-2xl font-bold text-[#1E88E5]">{patients.length}</div>
            <div className="text-sm text-[#666]">Total Patients</div>
          </div>
          <div className="bg-white rounded-lg p-4 shadow">
            <div className="text-2xl font-bold text-green-600">
              {patients.filter(p => p.status === "Stable").length}
            </div>
            <div className="text-sm text-[#666]">Stable</div>
          </div>
          <div className="bg-white rounded-lg p-4 shadow">
            <div className="text-2xl font-bold text-yellow-600">
              {patients.filter(p => p.status === "Needs Attention").length}
            </div>
            <div className="text-sm text-[#666]">Needs Attention</div>
          </div>
          <div className="bg-white rounded-lg p-4 shadow">
            <div className="text-2xl font-bold text-red-600">
              {patients.filter(p => p.status === "Critical").length}
            </div>
            <div className="text-sm text-[#666]">Critical</div>
          </div>
        </div>

        {/* Search and Filter Bar */}
        <div className="mb-6 flex flex-col md:flex-row gap-4">
          <div className="relative flex-1">
            <svg width="20" height="20" fill="none" className="absolute left-3 top-1/2 transform -translate-y-1/2 text-[#666]">
              <path d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
            </svg>
            <input
              type="text"
              placeholder="Search by name, ID, or phone..."
              value={search}
              onChange={e => setSearch(e.target.value)}
              className="w-full pl-10 pr-4 py-2 border rounded-lg focus:outline-none focus:ring-2 focus:ring-[#1E88E5]"
            />
          </div>
          <select
            value={bloodGroup}
            onChange={e => setBloodGroup(e.target.value)}
            className="w-full md:w-48 border rounded-lg px-3 py-2 focus:outline-none focus:ring-2 focus:ring-[#1E88E5]"
          >
            {bloodGroups.map(bg => (
              <option key={bg} value={bg}>{bg}</option>
            ))}
          </select>
        </div>

        {/* Results Count */}
        <div className="mb-4 text-sm text-[#666]">
          Showing {filteredPatients.length} of {patients.length} patients
        </div>

        {/* Patient Cards Grid */}
        {filteredPatients.length === 0 ? (
          <div className="text-center py-12">
            <svg width="64" height="64" fill="none" className="mx-auto mb-4 text-[#ccc]">
              <path d="M32 2a30 30 0 100 60A30 30 0 0032 2zm0 54a24 24 0 110-48 24 24 0 010 48z" fill="currentColor"/>
              <path d="M32 18v12M32 42v6" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
            </svg>
            <h3 className="text-lg font-semibold text-[#666] mb-2">No patients found</h3>
            <p className="text-[#666]">
              {patients.length === 0 
                ? "No patients registered yet." 
                : "Try adjusting your search criteria."}
            </p>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            {filteredPatients.map((p, idx) => (
              <div
                key={p._id || p.id || idx}
                className={`bg-white rounded-xl shadow border transition-all duration-200 hover:shadow-lg hover:border-[#1E88E5] hover:-translate-y-1 cursor-pointer p-6 relative ${
                  selectedPatient?._id === p._id ? 'ring-2 ring-[#1E88E5] border-[#1E88E5]' : ''
                }`}
                onClick={() => setSelectedPatient(p)}
                style={{ minWidth: 320 }}
              >
                {/* Avatar and Name */}
                <div className="flex items-center mb-2">
                  <div className="bg-[#E3F2FD] rounded-full w-12 h-12 flex items-center justify-center text-2xl font-bold text-[#1E88E5] mr-4">
                    {p.fullName?.[0]?.toUpperCase() || "P"}
                  </div>
                  <div className="flex-1">
                    <div className="font-bold text-lg text-[#222]">{p.fullName}</div>
                    <div className="text-[#666] text-sm">
                      Age: {p.age}, {p.gender?.toLowerCase()}
                    </div>
                  </div>
                  <div className="ml-auto">
                    <span className={`px-3 py-1 rounded-full text-xs font-semibold ${
                      p.status === "Critical" ? "bg-red-500 text-white" : 
                      p.status === "Needs Attention" ? "bg-yellow-400 text-[#333]" : 
                      "bg-green-600 text-white"
                    }`}>
                      {p.status || "Stable"}
                    </span>
                  </div>
                </div>

                {/* Patient ID */}
                <div className="flex items-center bg-[#F5F5F5] rounded px-3 py-2 mb-2 w-fit">
                  <svg width="18" height="18" fill="none" className="mr-2">
                    <rect x="2" y="2" width="14" height="14" rx="3" stroke="#1E88E5" strokeWidth="1.5"/>
                  </svg>
                  <span className="font-mono text-sm">{p.id}</span>
                </div>

                {/* Language & Blood Group */}
                <div className="flex items-center gap-2 mb-1">
                  <span className="flex items-center gap-1 text-sm">
                    <svg width="16" height="16" fill="none" className="inline">
                      <path d="M2 8a6 6 0 1112 0A6 6 0 012 8zm6 2.5a2.5 2.5 0 100-5 2.5 2.5 0 000 5z" stroke="#1E88E5" strokeWidth="1.2"/>
                    </svg>
                    {p.languageFlag} {p.language}
                  </span>
                  <span className="bg-[#F5F5F5] rounded px-2 py-1 text-xs font-semibold">{p.bloodGroup}</span>
                </div>

                {/* Phone */}
                <div className="flex items-center gap-1 text-sm mb-1">
                  <svg width="16" height="16" fill="none" className="inline">
                    <path d="M3 5a7 7 0 0110 0M8 13v.01" stroke="#1E88E5" strokeWidth="1.2"/>
                  </svg>
                  {p.phone}
                </div>

                {/* Address */}
                <div className="flex items-center gap-1 text-sm mb-1">
                  <svg width="16" height="16" fill="none" className="inline">
                    <path d="M8 14s6-4.5 6-8A6 6 0 002 6c0 3.5 6 8 6 8z" stroke="#1E88E5" strokeWidth="1.2"/>
                  </svg>
                  {p.address}
                </div>

                {/* Last Visit */}
                <div className="flex items-center gap-1 text-sm mb-2">
                  <svg width="16" height="16" fill="none" className="inline">
                    <rect x="2" y="4" width="12" height="10" rx="2" stroke="#1E88E5" strokeWidth="1.2"/>
                    <path d="M6 2v2M10 2v2" stroke="#1E88E5" strokeWidth="1.2" strokeLinecap="round"/>
                  </svg>
                  Last visit: {p.lastVisit}
                </div>

                {/* Chief Complaint */}
                <div className="border-l-4 border-[#1E88E5] pl-2 mb-2">
                  <span className="font-semibold text-[#1E88E5]">Chief Complaint:</span>{" "}
                  <span>{p.complaint}</span>
                </div>

                {/* Allergies */}
                {p.allergies && (
                  <div className="mb-2">
                    <span className="font-semibold text-red-600 bg-red-50 rounded px-2 py-1">Allergies:</span>{" "}
                    <span className="text-red-700">{p.allergies}</span>
                  </div>
                )}

                {/* Medications */}
                {p.medications && (
                  <div className="mb-2">
                    <span className="font-semibold text-[#222]">Current Medications:</span>{" "}
                    <span>{p.medications}</span>
                  </div>
                )}

                {/* Physical Stats */}
                {(p.height || p.weight) && (
                  <div className="mb-2 flex gap-4 text-sm">
                    {p.height && <span><strong>Height:</strong> {p.height}</span>}
                    {p.weight && <span><strong>Weight:</strong> {p.weight}</span>}
                  </div>
                )}

                {/* Uploaded Files */}
                {p.fileNames && p.fileNames.length > 0 && (
                  <div className="mb-2">
                    <span className="font-semibold text-[#222]">Medical Documents:</span>
                    <ul className="list-disc ml-6 mt-1 text-sm">
                      {p.fileNames.map((name, idx) => (
                        <li key={idx}>{name}</li>
                      ))}
                    </ul>
                  </div>
                )}

                {/* Emergency Contact */}
                <div className="mt-2">
                  <div className="font-semibold text-[#222] mb-1">Emergency Contact</div>
                  <div className="flex items-center gap-2 text-sm">
                    <svg width="16" height="16" fill="none" className="inline">
                      <path d="M8 2a6 6 0 100 12A6 6 0 008 2zm0 8a2 2 0 110-4 2 2 0 010 4z" stroke="#1E88E5" strokeWidth="1.2"/>
                    </svg>
                    {p.emergencyName}
                    <svg width="16" height="16" fill="none" className="inline">
                      <path d="M3 5a7 7 0 0110 0M8 13v.01" stroke="#1E88E5" strokeWidth="1.2"/>
                    </svg>
                    {p.emergencyPhone}
                  </div>
                </div>

                {/* View Details & History Buttons - No OTP Required */}
                <div className="flex items-center gap-2 mt-4">
                  <button
                    className="flex-1 bg-gradient-to-r from-[#1E88E5] to-[#1976D2] text-white font-semibold py-2 rounded-lg flex items-center justify-center gap-2 hover:from-[#1976D2] hover:to-[#1E88E5] transition-all duration-300"
                    onClick={e => { 
                      e.stopPropagation(); 
                      handleViewDetails(p);
                    }}
                  >
                    <svg width="18" height="18" fill="none">
                      <path d="M10 4a6 6 0 100 12A6 6 0 0010 4zm0 9a3 3 0 110-6 3 3 0 010 6z" stroke="#fff" strokeWidth="2"/>
                    </svg>
                    View & Update
                  </button>
                  
                  <button
                    className="flex-1 bg-gradient-to-r from-[#10B981] to-[#059669] text-white font-semibold py-2 rounded-lg flex items-center justify-center gap-2 hover:from-[#059669] hover:to-[#10B981] transition-all duration-300 shadow-sm hover:shadow-md"
                    onClick={e => { 
                      e.stopPropagation(); 
                      handleViewHistory(p);
                    }}
                  >
                    <svg width="18" height="18" fill="none" viewBox="0 0 24 24">
                      <path d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                    </svg>
                    View History
                  </button>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
