import { useNavigate } from "react-router-dom";
import React, { useState, useEffect } from "react";
import axios from "axios";

// Configure axios base URL
const API_BASE_URL = "http://localhost:3000";
axios.defaults.baseURL = API_BASE_URL;

// --- SVG Outline Icons ---
const HeartIcon = ({ className }) => (
  <svg className={className} width="32" height="32" viewBox="0 0 40 40" fill="none" aria-hidden="true">
    <path
      d="M20 34s-9.5-7.7-13.2-12.1C3.1 19.1 2 16.7 2 14.1 2 9.1 6.1 5 11.1 5c2.6 0 5.1 1.2 6.7 3.2C19.9 6.2 22.4 5 25 5c5 0 9.1 4.1 9.1 9.1 0 2.6-1.1 5-4.8 7.8C29.5 26.3 20 34 20 34z"
      stroke="#fff"
      strokeWidth="2"
      fill="none"
      strokeLinejoin="round"
    />
  </svg>
);

const HamburgerIcon = ({ className }) => (
  <svg className={className} width="32" height="32" viewBox="0 0 32 32" fill="none" aria-hidden="true">
    <rect x="6" y="9" width="20" height="2.5" rx="1.25" fill="#fff" />
    <rect x="6" y="15" width="20" height="2.5" rx="1.25" fill="#fff" />
    <rect x="6" y="21" width="20" height="2.5" rx="1.25" fill="#fff" />
  </svg>
);

const UserIcon = ({ className }) => (
  <svg className={className} width="22" height="22" viewBox="0 0 22 22" fill="none" aria-hidden="true">
    <circle cx="11" cy="7" r="4" stroke="currentColor" strokeWidth="1.5" />
    <path d="M3.5 18c0-3.038 2.462-5.5 5.5-5.5h4c3.038 0 5.5 2.462 5.5 5.5" stroke="currentColor" strokeWidth="1.5" />
  </svg>
);

const CalendarIcon = ({ className }) => (
  <svg className={className} width="22" height="22" viewBox="0 0 22 22" fill="none" aria-hidden="true">
    <rect x="3" y="6" width="16" height="13" rx="3" stroke="#1E88E5" strokeWidth="1.5" />
    <path d="M7 3v3M15 3v3" stroke="#1E88E5" strokeWidth="1.5" strokeLinecap="round" />
  </svg>
);

const StethoscopeIcon = ({ className }) => (
  <svg className={className} width="22" height="22" viewBox="0 0 22 22" fill="none" aria-hidden="true">
    <path d="M6 4v5a5 5 0 0010 0V4" stroke="#1E88E5" strokeWidth="1.5" />
    <circle cx="17" cy="15" r="2" stroke="#1E88E5" strokeWidth="1.5" />
    <path d="M17 17v1a4 4 0 01-8 0v-1" stroke="#1E88E5" strokeWidth="1.5" />
  </svg>
);

const EyeIcon = ({ className }) => (
  <svg className={className} width="20" height="20" viewBox="0 0 22 22" fill="none" aria-hidden="true">
    <ellipse cx="11" cy="11" rx="7" ry="5" stroke="#333" strokeWidth="1.5" />
    <circle cx="11" cy="11" r="2" fill="#333" />
  </svg>
);

// --- Main Component ---
export default function DoctorDashboard() {
  const navigate = useNavigate();
  
  // State management
  const [doctorProfile, setDoctorProfile] = useState(null);
  const [recentVisits, setRecentVisits] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  // Get today's date in "Thursday 18 September, 2025" format
  const today = new Date();
  const formattedDate = today.toLocaleDateString("en-GB", {
    weekday: "long",
    day: "2-digit",
    month: "long",
    year: "numeric"
  });

  // Fetch doctor profile and recent visits
  useEffect(() => {
    fetchDoctorData();
  }, []);

  const fetchDoctorData = async () => {
    try {
      setLoading(true);
      setError(null);

      // Get token from sessionStorage
      const token = sessionStorage.getItem('access_token');
      if (!token) {
        navigate('/login');
        return;
      }

      // Fetch doctor profile first
      const doctorResponse = await axios.get('/doctors/me', {
        headers: { 'Authorization': `Bearer ${token}` }
      });

      const doctorData = doctorResponse.data;
      setDoctorProfile(doctorData);

      // Store in localStorage for backup
      const profileForStorage = {
        fullName: doctorData.fullName || "Doctor",
        specialization: doctorData.specialization || "",
        licenseNumber: doctorData.licenseNumber || "",
        hospital: doctorData.hospitalClinic || ""
      };
      localStorage.setItem("doctorProfile", JSON.stringify(profileForStorage));

      // Fetch recent visits using doctor ID
      const visitsResponse = await axios.get(`/visits/doctor/${doctorData._id}/recent?hours=24`, {
        headers: { 'Authorization': `Bearer ${token}` }
      });

      // Transform visits data for display
      const transformedVisits = visitsResponse.data.map(visit => ({
        name: visit.patientName,
        id: visit.patientId,
        lastVisit: formatDate(visit.visitDate, visit.visitTime),
        age: visit.patientAge || "N/A", // Add age if available from patient data
        lang: visit.patientLanguage || "N/A", // Add language if available
        complaint: visit.soap.chiefComplaint,
        status: getPatientStatus(visit),
        statusColor: getStatusColor(visit),
        visitType: visit.visitType,
        diagnosis: visit.diagnosis,
        painScale: visit.soap.painScale,
        rawVisit: visit // Store original data for navigation
      }));

      setRecentVisits(transformedVisits);

    } catch (err) {
      console.error('Error fetching doctor data:', err);
      setError('Failed to load dashboard data');
      
      if (err.response?.status === 401) {
        navigate('/login');
        return;
      }

      // Fallback to localStorage for doctor profile
      const localProfile = JSON.parse(localStorage.getItem("doctorProfile")) || {
        fullName: "Doctor",
        specialization: "",
      };
      setDoctorProfile(localProfile);
    } finally {
      setLoading(false);
    }
  };

  // Helper functions
  const formatDate = (dateString, timeString) => {
    const date = new Date(dateString);
    return date.toLocaleDateString("en-GB") + (timeString ? ` at ${timeString}` : '');
  };

  const getPatientStatus = (visit) => {
    const painLevel = parseInt(visit.soap.painScale.split('/')[0]) || 0;
    const urgentKeywords = ['chest pain', 'difficulty breathing', 'severe', 'emergency', 'critical'];
    const hasUrgentKeyword = urgentKeywords.some(keyword => 
      visit.soap.chiefComplaint.toLowerCase().includes(keyword)
    );

    if (visit.visitType === 'Emergency' || hasUrgentKeyword || painLevel >= 8) {
      return 'Critical';
    } else if (painLevel >= 5 || visit.visitType === 'Follow-up') {
      return 'Needs Attention';
    } else {
      return 'Stable';
    }
  };

  const getStatusColor = (visit) => {
    const status = getPatientStatus(visit);
    switch (status) {
      case 'Critical': return 'bg-red-500 text-white';
      case 'Needs Attention': return 'bg-yellow-400 text-[#333]';
      default: return 'bg-green-600 text-white';
    }
  };

  // Navigation handlers
  const handleViewPatient = (visit) => {
    navigate('/doctor/patient-history', { 
      state: { 
        patient: { 
          _id: visit.id, 
          fullName: visit.name 
        } 
      } 
    });
  };

  const handleLogout = () => {
    sessionStorage.clear();
    localStorage.removeItem("doctorProfile");
    navigate("/");
  };

  const profile = doctorProfile || { fullName: "Doctor", specialization: "" };

  return (
    <div className="min-h-screen bg-[#F5F5F5]">
      {/* Top Navigation Bar */}
      <nav
        className="fixed top-0 left-0 w-full flex items-center px-6"
        style={{
          background: "linear-gradient(90deg, #1E88E5 60%, #2196F3 100%)",
          height: 72,
          zIndex: 10,
        }}
        aria-label="KERIS Navigation"
      >
        <button
          className="mr-6 focus:outline-none focus-visible:ring-2 focus-visible:ring-white rounded"
          aria-label="Open menu"
          tabIndex={0}
        >
          <HamburgerIcon className="w-8 h-8" />
        </button>
        <div className="flex items-center">
          <span className="mr-3" aria-hidden="true">
            <HeartIcon className="w-8 h-8" />
          </span>
          <div>
            <span className="block text-white font-bold text-2xl leading-tight" style={{ letterSpacing: 1 }}>KERIS</span>
            <span className="block text-white text-sm opacity-80 -mt-1">Kerala E-health</span>
          </div>
        </div>
        <div className="flex-1" />
        <div className="flex items-center gap-3">
          <div className="flex items-center gap-2">
            <UserIcon className="w-6 h-6 text-white" />
            <div className="text-white text-right">
              <div className="font-semibold leading-tight">{profile.fullName}</div>
              <div className="text-xs opacity-80">
                <span className="font-bold">DOCTOR</span>
                <span className="mx-1">·</span>
                {profile.specialization}
              </div>
            </div>
          </div>
          <button
            className="ml-4 p-2 rounded-full hover:bg-white/10 transition"
            aria-label="Logout"
            onClick={handleLogout}
          >
            <svg width="22" height="22" fill="none" viewBox="0 0 22 22">
              <path d="M13 16l4-4m0 0l-4-4m4 4H7" stroke="#fff" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/>
              <path d="M11 19a8 8 0 100-16 8 8 0 000 16z" stroke="#fff" strokeWidth="1.5" opacity="0.5"/>
            </svg>
          </button>
        </div>
      </nav>

      {/* Main Content */}
      <div className="pt-[88px] px-4 max-w-5xl mx-auto">
        {/* Welcome */}
        <div className="mb-6">
          <h1 className="text-3xl font-bold text-[#1E88E5] mb-1">
            Welcome back, {profile.fullName}!
          </h1>
          <div className="text-xl text-gray-500 mb-6">
            Today is {formattedDate}
          </div>
          <div className="font-semibold leading-tight">{profile.fullName}</div>
          <div className="text-xs opacity-80">
            <span className="font-bold">DOCTOR</span>
            <span className="mx-1">·</span>
            {profile.specialization}
          </div>
        </div>

        {/* Recent Patient Consultations */}
        <div className="mb-8">
          <div className="flex items-center justify-between mb-2">
            <div>
              <div className="text-xl font-bold text-[#222] flex items-center gap-2">
                Recent Patient Consultations
                {loading && (
                  <div className="animate-spin rounded-full h-5 w-5 border-b-2 border-[#1E88E5]"></div>
                )}
              </div>
              <div className="text-[#666] text-base">
                Latest patient interactions requiring your attention ({recentVisits.length} visits)
              </div>
            </div>
            <div className="flex items-center gap-2">
              <button 
                onClick={fetchDoctorData}
                className="flex items-center gap-2 px-3 py-2 border border-[#D1D5DB] rounded-lg text-[#333] hover:bg-[#F5F5F5] transition text-sm font-medium"
                disabled={loading}
              >
                <svg width="16" height="16" fill="none" viewBox="0 0 24 24">
                  <path d="M4 4v6h6M20 20v-6h-6" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                  <path d="M20.91 9A9 9 0 1 0 15 4l5 5M3.09 15A9 9 0 1 0 9 20l-5-5" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                </svg>
                Refresh
              </button>
              <button 
                className="flex items-center gap-2 px-4 py-2 border border-[#D1D5DB] rounded-lg text-[#333] hover:bg-[#F5F5F5] transition text-base font-medium"
                onClick={() => navigate("/doctor/patient-details")}
              >
                <EyeIcon className="w-5 h-5" />
                View All
              </button>
            </div>
          </div>

          {/* Error Display */}
          {error && (
            <div className="mb-4 p-4 bg-red-100 border border-red-400 text-red-700 rounded-lg">
              <div className="flex items-center gap-2">
                <svg width="20" height="20" fill="none" viewBox="0 0 24 24">
                  <path d="M12 9v3.75m-9.303 3.376c-.866 1.5.217 3.374 1.948 3.374h14.71c1.73 0 2.813-1.874 1.948-3.374L13.949 3.378c-.866-1.5-3.032-1.5-3.898 0L2.697 16.126zM12 15.75h.007v.008H12v-.008z" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/>
                </svg>
                <strong>Error:</strong> {error}
              </div>
            </div>
          )}

          {/* Visits List */}
          <div className="space-y-4">
            {loading ? (
              // Loading skeleton
              Array.from({ length: 3 }).map((_, idx) => (
                <div key={idx} className="bg-white rounded-xl shadow-sm p-4 border border-[#eee] animate-pulse">
                  <div className="flex items-center gap-4">
                    <div className="bg-gray-200 rounded-full w-11 h-11"></div>
                    <div className="flex-1">
                      <div className="h-4 bg-gray-200 rounded w-48 mb-2"></div>
                      <div className="h-3 bg-gray-200 rounded w-64 mb-1"></div>
                      <div className="h-3 bg-gray-200 rounded w-56"></div>
                    </div>
                  </div>
                </div>
              ))
            ) : recentVisits.length === 0 ? (
              <div className="bg-white rounded-xl shadow-sm p-8 text-center border border-[#eee]">
                <StethoscopeIcon className="w-16 h-16 mx-auto mb-4 text-gray-400" />
                <h3 className="text-lg font-semibold text-gray-600 mb-2">No recent consultations</h3>
                <p className="text-gray-500 mb-4">No patients have visited in the last 24 hours.</p>
                <button 
                  onClick={() => navigate("/doctor/patient-details")}
                  className="px-4 py-2 bg-[#1E88E5] text-white rounded-lg hover:bg-[#1565C0] transition"
                >
                  View All Patients
                </button>
              </div>
            ) : (
              recentVisits.slice(0, 5).map((visit, idx) => (
                <div key={visit.id + idx} className="bg-white rounded-xl shadow-sm p-4 flex items-center justify-between border border-[#eee] hover:shadow-md transition-shadow">
                  <div className="flex items-center gap-4">
                    <div className="bg-[#F5F5F5] rounded-full p-2">
                      <UserIcon className="w-7 h-7 text-[#1E88E5]" />
                    </div>
                    <div>
                      <div className="flex items-center gap-2 mb-1">
                        <span className="font-semibold text-[#222] text-lg">{visit.name}</span>
                        <span className={`px-2 py-1 rounded-full text-xs font-semibold border ${visit.visitType === 'Emergency' ? 'bg-red-100 text-red-800 border-red-200' : visit.visitType === 'Follow-up' ? 'bg-blue-100 text-blue-800 border-blue-200' : 'bg-green-100 text-green-800 border-green-200'}`}>
                          {visit.visitType}
                        </span>
                      </div>
                      <div className="text-[#666] text-sm mb-1">
                        Last Visit: {visit.lastVisit} · Pain: {visit.painScale}
                      </div>
                      <div className="text-[#666] text-sm">
                        <span className="font-medium">Complaint:</span> {visit.complaint}
                      </div>
                      {visit.diagnosis && (
                        <div className="text-[#666] text-sm">
                          <span className="font-medium">Diagnosis:</span> {visit.diagnosis}
                        </div>
                      )}
                    </div>
                  </div>
                  <div className="flex flex-col items-end gap-2">
                    <span className={`rounded-full px-3 py-1 text-xs font-semibold ${visit.statusColor}`}>
                      {visit.status}
                    </span>
                    <button 
                      className="p-2 rounded-full hover:bg-[#F5F5F5] transition" 
                      aria-label="View patient"
                      onClick={() => handleViewPatient(visit)}
                    >
                      <EyeIcon className="w-5 h-5" />
                    </button>
                  </div>
                </div>
              ))
            )}
          </div>

          {recentVisits.length > 5 && (
            <div className="text-center mt-4">
              <button 
                onClick={() => navigate("/doctor/patient-details")}
                className="text-[#1E88E5] hover:text-[#1565C0] font-medium"
              >
                View {recentVisits.length - 5} more recent consultations →
              </button>
            </div>
          )}
        </div>

        {/* Quick Actions */}
        <div className="bg-white rounded-xl shadow-sm p-6 mb-8">
          <div className="font-bold text-lg text-[#222] mb-1">Quick Actions</div>
          <div className="text-[#666] mb-4">Common tasks and shortcuts</div>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
            <button
              className="flex items-center justify-center gap-2 bg-[#1E88E5] hover:bg-[#1565C0] transition text-white font-semibold rounded-lg h-14 text-base"
              onClick={() => navigate("/doctor/patient-details")}
            >
              <UserIcon className="w-5 h-5" />
              View All Patients
            </button>
            
            <button 
              className="flex items-center justify-center gap-2 border border-[#D1D5DB] text-[#333] font-semibold rounded-lg h-14 text-base hover:bg-[#F5F5F5] transition"
              onClick={() => navigate("/doctor/add-patient")}
            >
              <svg width="20" height="20" fill="none" viewBox="0 0 24 24">
                <path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2" stroke="currentColor" strokeWidth="2"/>
                <circle cx="8.5" cy="7" r="4" stroke="currentColor" strokeWidth="2"/>
                <line x1="20" y1="8" x2="20" y2="14" stroke="currentColor" strokeWidth="2"/>
                <line x1="23" y1="11" x2="17" y2="11" stroke="currentColor" strokeWidth="2"/>
              </svg>
              Add New Patient
            </button>

            <button className="flex items-center justify-center gap-2 border border-[#D1D5DB] text-[#333] font-semibold rounded-lg h-14 text-base hover:bg-[#F5F5F5] transition">
              <EyeIcon className="w-5 h-5" />
              View Health Camps
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
