import React, { useState, useEffect } from "react";
import { useLocation, useNavigate, useParams } from "react-router-dom";
import axios from "axios";

// =====================
// Axios instance (simple GET headers)
// =====================
const API_BASE_URL = "http://localhost:3000";
const api = axios.create({
  baseURL: API_BASE_URL,
  timeout: 10000,
  headers: { Accept: "application/json" }
});
const postJson = (url, body) =>
  api.post(url, body, { headers: { "Content-Type": "application/json" } });

// =====================
// Data transformation from backend to frontend
// =====================
const fetchPatientById = async (patientId) => {
  try {
    // Make direct API call without any middleware transformation
    const response = await fetch(`${API_BASE_URL}/patients/${patientId}`, {
      method: 'GET',
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json'
      }
    });
    
    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`);
    }
    
    const rawBackendData = await response.json();
    console.log("Raw backend data (direct fetch):", rawBackendData);
    
    // Now map the actual backend structure
    const mappedData = mapBackendToFrontend(rawBackendData);
    console.log("Properly mapped frontend data:", mappedData);
    
    return mappedData;
  } catch (error) {
    console.error("Fetch error:", error);
    throw error;
  }
};

// Updated mapping function to handle the actual backend structure
const mapBackendToFrontend = (backendData) => {
  return {
    ...backendData,
    // Map healthId to id for frontend compatibility
    id: backendData.healthId || backendData.id,
    // Keep healthId as well
    healthId: backendData.healthId,
    // Map family history from flat structure to nested structure
    familyHistory: {
      diabetes: backendData.familyHistoryDiabetes || "",
      heartDisease: backendData.familyHistoryHeartDisease || "",
      hypertension: backendData.familyHistoryHypertension || "",
      allergies: backendData.familyHistoryAllergies || "",
      chronicConditions: backendData.familyHistoryChronicConditions || ""
    },
    // Preserve all flat family history fields for compatibility
    familyHistoryDiabetes: backendData.familyHistoryDiabetes,
    familyHistoryHeartDisease: backendData.familyHistoryHeartDisease,
    familyHistoryHypertension: backendData.familyHistoryHypertension,
    familyHistoryAllergies: backendData.familyHistoryAllergies,
    familyHistoryChronicConditions: backendData.familyHistoryChronicConditions,
    // Add language flag
    languageFlag: getLanguageFlag(backendData.language),
    // Map preferred language
    preferredLanguage: backendData.language,
    // Ensure all important backend fields are preserved
    habits: backendData.habits,
    workEnvironmentType: backendData.workEnvironmentType,
    aadhaar: backendData.aadhaar,
    bloodGroup: backendData.bloodGroup
  };
};

// Helper function to get language flag
const getLanguageFlag = (language) => {
  const flagMap = {
    'Malayalam': '🇮🇳',
    'Bengali': '🇧🇩',
    'Hindi': '🇮🇳',
    'English': '🇺🇸',
    'Tamil': '🇮🇳',
    'Telugu': '🇮🇳'
  };
  return flagMap[language] || '🌐';
};

// =====================
// Helpers
// =====================
const formatDateTime = (v) => {
  if (!v) return "Not provided";
  const d = new Date(v);
  if (isNaN(d.getTime())) return "Not provided";
  return d.toLocaleDateString("en-US", {
    year: "numeric",
    month: "long",
    day: "numeric",
    hour: "2-digit",
    minute: "2-digit"
  });
};

const DebugPanel = ({ data, title = "Render-time Patient Snapshot" }) => {
  const [open, setOpen] = useState(true);
  return (
    <div style={{ background: "#fff3cd", color: "#856404", border: "1px solid #ffeeba", borderRadius: 8, padding: 8, marginBottom: 12 }}>
      <div style={{ display: "flex", justifyContent: "space-between", cursor: "pointer" }} onClick={() => setOpen(o => !o)}>
        <strong>{title}</strong>
        <span>{open ? "Hide" : "Show"}</span>
      </div>
      {open && (
        <pre style={{ margin: 0, overflow: "auto", whiteSpace: "pre-wrap" }}>
          {JSON.stringify(data, null, 2)}
        </pre>
      )}
    </div>
  );
};

const InfoField = ({ label, value }) => {
  const formatValue = (val) => {
    if (val === undefined || val === null) return "Not provided";
    if (typeof val === "string" && val.trim() === "") return "Not provided";

    const lower = label.toLowerCase();
    if (
      lower.includes("date") ||
      lower.includes("created") ||
      lower.includes("updated") ||
      lower.includes("visit")
    ) {
      return formatDateTime(val);
    }
    if (lower.includes("health id")) return String(val).toUpperCase();
    if (lower.includes("aadhaar")) {
      const a = String(val);
      return a.length === 12 ? `${a.slice(0, 4)} **** ${a.slice(8)}` : a;
    }
    return String(val);
  };

  return (
    <div className="min-w-0">
      <div className="text-[#666] text-xs font-medium mb-1">{label}</div>
      <div className="text-[#333] font-medium text-sm leading-relaxed break-words">
        {formatValue(value)}
      </div>
    </div>
  );
};

// =====================
// API wrappers (removed OTP related functions)
// =====================
const fetchReportsByPatient = (pid) => api.get(`/patients/${pid}/reports`).then(r => r.data);

// =====================
// Modals (removed OTP Modal)
// =====================
function ReportListModal({ patientReports, patientName, onClose, onSelectReport }) {
  if (!patientReports?.length) return null;
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-75">
      <div className="bg-white rounded-xl max-w-4xl w-full max-h-[90vh] m-4 flex flex-col">
        <div className="flex items-center justify-between p-6 border-b bg-[#1E88E5] text-white rounded-t-xl">
          <h2 className="text-xl font-bold">Medical Reports - {patientName} ({patientReports.length} Reports)</h2>
          <button onClick={onClose} className="text-2xl hover:text-gray-200">×</button>
        </div>

        <div className="flex-1 overflow-y-auto p-6">
          <div className="space-y-4">
            {patientReports
              .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt))
              .map((report, index) => (
                <div key={report.reportId} className="bg-[#F8F9FA] rounded-lg p-4 border hover:border-[#1E88E5]">
                  <div className="flex items-center justify-between mb-3">
                    <div className="flex items-center gap-3">
                      <div className="bg-[#1E88E5] text-white rounded-full w-8 h-8 flex items-center justify-center text-sm font-bold">{index + 1}</div>
                      <div>
                        <h3 className="font-semibold">Visit Report</h3>
                        <p className="text-xs text-[#666]">Report ID: {report.reportId}</p>
                      </div>
                    </div>
                    <div className="text-right">
                      <div className="text-sm font-semibold text-[#1E88E5]">{new Date(report.createdAt).toLocaleDateString()}</div>
                      <div className="text-xs text-[#666]">{new Date(report.createdAt).toLocaleTimeString()}</div>
                    </div>
                  </div>

                  <div className="flex justify-end">
                    <button onClick={() => onSelectReport(report)} className="bg-[#1E88E5] text-white px-4 py-2 rounded-lg hover:bg-[#1565C0] text-sm">
                      View Full Report
                    </button>
                  </div>
                </div>
              ))}
          </div>
        </div>

        <div className="flex justify-end gap-3 p-6 border-t">
          <button onClick={onClose} className="bg-[#F5F5F5] text-[#666] px-6 py-2 rounded-lg hover:bg-[#E5E5E5]">Close</button>
        </div>
      </div>
    </div>
  );
}

function ReportViewerModal({ report, onClose }) {
  if (!report) return null;
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-75">
      <div className="bg-white rounded-xl max-w-5xl w-full max-h-[90vh] m-4 flex flex-col">
        <div className="flex items-center justify-between p-6 border-b bg-[#1E88E5] text-white rounded-t-xl">
          <h2 className="text-xl font-bold">Medical Report - {report.patientName}</h2>
          <button onClick={onClose} className="text-2xl hover:text-gray-200">×</button>
        </div>

        <div className="flex-1 overflow-y-auto p-6">
          <div className="space-y-4">
            <div className="bg-[#F8F9FA] rounded-lg p-4">
              <h3 className="text-lg font-semibold text-[#1E88E5] mb-3">Visit Information</h3>
              <p><strong>Date:</strong> {report.dateOfVisit}</p>
              <p><strong>Doctor:</strong> {report.doctorName}</p>
              <p><strong>Visit Type:</strong> {report.visitType}</p>
              {report.chiefComplaint && <p><strong>Chief Complaint:</strong> {report.chiefComplaint}</p>}
              {report.diagnosis && <p><strong>Diagnosis:</strong> {report.diagnosis}</p>}
              {report.treatment && <p><strong>Treatment:</strong> {report.treatment}</p>}
            </div>
          </div>
        </div>

        <div className="flex justify-end gap-3 p-6 border-t">
          <button onClick={onClose} className="bg-[#1E88E5] text-white px-6 py-2 rounded-lg hover:bg-[#1565C0]">Close Report</button>
        </div>
      </div>
    </div>
  );
}

// =====================
// Main component
// =====================
export default function PatientDetailsView() {
  const location = useLocation();
  const navigate = useNavigate();
  const { patientId } = useParams();

  const [patient, setPatient] = useState(null);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState(null);

  // Removed OTP related states
  const [viewingReport, setViewingReport] = useState(null);
  const [showReportList, setShowReportList] = useState(false);
  const [currentPatientReports, setCurrentPatientReports] = useState([]);

  // Single source of truth: fetch by id and render that object
  useEffect(() => {
    let cancelled = false;
    const load = async () => {
      try {
        setIsLoading(true);
        setError(null);

        if (patientId) {
          const p = await fetchPatientById(patientId); // This now returns mapped data
          if (!cancelled) {
            setPatient(p);
          }
        } else if (location.state?.patient?._id) {
          if (!cancelled) {
            // Also map location state data if it comes from backend
            const mappedPatient = mapBackendToFrontend(location.state.patient);
            setPatient(mappedPatient);
          }
        } else {
          navigate("/doctor/patient-details");
          return;
        }
      } catch (e) {
        if (!cancelled) setError(`Failed to load patient data: ${e.message}`);
      } finally {
        if (!cancelled) setIsLoading(false);
      }
    };
    load();
    return () => { cancelled = true; };
  }, [patientId, location.state, navigate]);

  // Simplified view reports function (no OTP)
  const viewPatientReports = async (pid) => {
    try {
      const backendReports = await fetchReportsByPatient(pid);
      if (Array.isArray(backendReports) && backendReports.length) {
        setCurrentPatientReports(backendReports);
        setShowReportList(true);
        return;
      }
    } catch (e) {
      console.warn("Failed to fetch reports from backend:", e);
    }
    const localReports = (JSON.parse(localStorage.getItem("keris_patient_reports") || "{}"))[pid];
    if (localReports?.length) {
      setCurrentPatientReports(localReports);
      setShowReportList(true);
    } else {
      alert("No reports found for this patient.");
    }
  };

  // Simplified update visit function (no OTP)
  const handleUpdateVisit = () => {
    navigate("/doctor/update-visit", { state: { patient } });
  };

  if (isLoading) {
    return (
      <div className="min-h-screen bg-[#F5F5F5] flex items-center justify-center">
        <div className="bg-white rounded-xl shadow-lg p-8 text-center">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-[#1E88E5] mx-auto mb-4"></div>
          <div className="text-[#666] font-medium">Loading patient data...</div>
        </div>
      </div>
    );
  }

  if (error) {
    return (
      <div className="min-h-screen bg-[#F5F5F5] flex items-center justify-center">
        <div className="bg-white rounded-xl shadow-lg p-8 text-center max-w-md mx-auto">
          <div className="text-[#EF4444] text-xl font-semibold mb-4">Error Loading Patient</div>
          <div className="text-[#666] mb-6">{error}</div>
          <div className="flex gap-3 justify-center">
            <button onClick={() => navigate("/doctor/patient-details")} className="bg-[#1E88E5] text-white px-6 py-2 rounded-lg hover:bg-[#1565C0]">Back to Patient List</button>
            <button onClick={() => window.location.reload()} className="bg-[#F5F5F5] text-[#666] px-6 py-2 rounded-lg hover:bg-[#E5E5E5]">Retry</button>
          </div>
        </div>
      </div>
    );
  }

  if (!patient) {
    return (
      <div className="min-h-screen bg-[#F5F5F5] flex items-center justify-center">
        <div className="bg-white rounded-xl shadow-lg p-8 text-center">
          <div className="text-[#666] font-medium mb-4">No patient data found</div>
          <button onClick={() => navigate("/doctor/patient-details")} className="bg-[#1E88E5] text-white px-6 py-2 rounded-lg hover:bg-[#1565C0]">Back to Patient List</button>
        </div>
      </div>
    );
  }

  // Now patient data is properly mapped from backend structure
  const patientData = patient || {};

  const sections = [
    {
      title: "Personal Information",
      icon: <path d="M10 2a4 4 0 100 8 4 4 0 000-8zM4 18a6 6 0 1112 0" stroke="#1E88E5" strokeWidth="1.5" strokeLinecap="round" />,
      bgColor: "bg-[#F8F9FA]",
      textColor: "text-[#1E88E5]",
      fields: [
        ["Full Name", patientData.fullName],
        ["Age", patientData.age ? `${patientData.age} years` : undefined],
        ["Date of Birth", patientData.dob],
        ["Gender", patientData.gender],
        ["Phone Number", patientData.phone],
        ["Home State", patientData.homeState],
        ["Current Address", patientData.address],
        ["Occupation", patientData.occupation],
        ["Work Environment Type", patientData.workEnvironmentType],
        ["Preferred Language", patientData.preferredLanguage || patientData.language],
        ["Digital Health ID", patientData.healthId || patientData.id],
        ["Aadhaar Number", patientData.aadhaar],
        ["Blood Group", patientData.bloodGroup]
      ]
    },
    {
      title: "Emergency Contact",
      icon: <path d="M3 5a2 2 0 012-2h1.586a1 1 0 01.707.293l.414.414a1 1 0 00.707.293H10a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2V5z" stroke="#F57C00" strokeWidth="1.5" />,
      bgColor: "bg-[#FFF3E0]",
      textColor: "text-[#F57C00]",
      fields: [
        ["Emergency Contact Name", patientData.emergencyName],
        ["Emergency Contact Phone", patientData.emergencyPhone]
      ]
    },
    {
      title: "Family Medical History",
      icon: <path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2M9 7a4 4 0 100 8 4 4 0 000-8z" stroke="#C2185B" strokeWidth="1.5" />,
      bgColor: "bg-[#FFF0F5]",
      textColor: "text-[#C2185B]",
      fields: [
        // Now we can use either nested or flat structure since we mapped both
        ["Family History - Diabetes", patientData.familyHistory?.diabetes || patientData.familyHistoryDiabetes],
        ["Family History - Heart Disease", patientData.familyHistory?.heartDisease || patientData.familyHistoryHeartDisease],
        ["Family History - Hypertension", patientData.familyHistory?.hypertension || patientData.familyHistoryHypertension],
        ["Family History - Allergies", patientData.familyHistory?.allergies || patientData.familyHistoryAllergies],
        ["Family History - Chronic Conditions", patientData.familyHistory?.chronicConditions || patientData.familyHistoryChronicConditions]
      ]
    },
    {
      title: "Health & Lifestyle Information",
      icon: <>
        <path d="M10 2L3 7v11a2 2 0 002 2h10a2 2 0 002-2V7l-7-5z" stroke="#2E7D32" strokeWidth="1.5" />
        <path d="M8 11h4M10 9v4" stroke="#2E7D32" strokeWidth="1.5" />
      </>,
      bgColor: "bg-[#E8F5E8]",
      textColor: "text-[#2E7D32]",
      fields: [
        ["Height", patientData.height],
        ["Weight", patientData.weight],
        ["Known Allergies", patientData.allergies],
        ["Current Medications", patientData.medications],
        ["Smoking/Alcohol Habits", patientData.habits],
        ["Chief Complaint", patientData.complaint],
        ["Current Symptoms", patientData.symptoms],
        ["Patient Status", patientData.status],
        ["Last Visit Date", patientData.lastVisit],
        ["Record Created On", patientData.createdAt],
        ["Last Updated On", patientData.updatedAt]
      ]
    }
  ];

  return (
    <div className="min-h-screen bg-[#F5F5F5] py-8 px-4">
      <div className="max-w-6xl mx-auto">
        <button onClick={() => navigate("/doctor/patient-details")} className="mb-6 flex items-center gap-2 text-[#1E88E5] hover:text-[#1565C0] font-semibold">
          <svg width="20" height="20" fill="none"><path d="M19 12H5M12 19l-7-7 7-7" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/></svg>
          Back to Patient List
        </button>

        <div className="bg-white rounded-xl shadow-lg p-6">
          <div className="border-b border-gray-200 pb-4 mb-6">
            <div className="text-[#1E88E5] font-bold text-2xl mb-2">Patient Details - {patientData.fullName || "Unknown"}</div>
            <div className="text-[#666] text-sm">
              Digital Health ID: <span className="font-mono font-bold text-[#1E88E5]">{patientData.healthId || patientData.id || "Not provided"}</span>
            </div>
            <div className="text-[#666] text-xs">
              Patient Database ID: <span className="font-mono">{patientData._id || "Not provided"}</span>
            </div>
          </div>

          <div className="space-y-6 mb-8">
            {sections.map((section, idx) => (
              <div key={idx} className={`${section.bgColor} rounded-lg p-4`}>
                <h3 className={`${section.textColor} font-semibold text-lg mb-3 flex items-center gap-2`}>
                  <svg width="20" height="20" fill="none">{section.icon}</svg>
                  {section.title}
                </h3>
                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-x-8 gap-y-3">
                  {section.fields.map(([label, value], i) => (
                    <InfoField key={i} label={label} value={value} />
                  ))}
                </div>
              </div>
            ))}

            {patientData.fileUrls?.length > 0 && (
              <div className="bg-[#F3E5F5] rounded-lg p-4">
                <h3 className="text-[#7B1FA2] font-semibold text-lg mb-3 flex items-center gap-2">
                  <svg width="20" height="20" fill="none"><path d="M14 2H6a2 2 0 00-2 2v16l4-2 4 2 4-2V4a2 2 0 00-2-2z" stroke="#7B1FA2" strokeWidth="1.5"/></svg>
                  Uploaded Documents ({patientData.fileUrls.length})
                </h3>
                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-3">
                  {patientData.fileUrls.map((fileUrl, idx) => (
                    <div key={idx} className="flex items-center gap-2 p-2 bg-white rounded border">
                      <svg width="16" height="16" fill="none"><path d="M4 2v16l4-2 4 2V2H4z" stroke="#7B1FA2" strokeWidth="1.2"/></svg>
                      <div className="flex-1 min-w-0">
                        <div className="text-sm truncate">{fileUrl.split("/").pop()}</div>
                        <a href={`${API_BASE_URL}${fileUrl}`} target="_blank" rel="noopener noreferrer" className="text-xs text-[#1E88E5] hover:underline">View File</a>
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            )}

            <div className="bg-[#E8F5E8] rounded-lg p-4">
              <h3 className="text-[#2E7D32] font-semibold text-lg mb-3 flex items-center gap-2">
                <svg width="20" height="20" fill="none">
                  <path
                    d="M9 12l2 2 4-4M21 12a9 9 0 11-18 0 9 9 0 0118 0z"
                    stroke="#2E7D32"
                    strokeWidth="1.5"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                  />
                </svg>
                Patient Consent & Privacy
              </h3>

              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div className="flex items-center gap-2">
                  <div className={`w-4 h-4 rounded-full ${patientData.consent1 ? "bg-green-500" : "bg-red-500"}`}></div>
                  <span className="text-sm font-medium">
                    Treatment Consent: {patientData.consent1 ? "Provided" : "Not Provided"}
                  </span>
                </div>

                <div className="flex items-center gap-2">
                  <div className={`w-4 h-4 rounded-full ${patientData.consent2 ? "bg-green-500" : "bg-red-500"}`}></div>
                  <span className="text-sm font-medium">
                    Data Sharing Consent: {patientData.consent2 ? "Provided" : "Not Provided"}
                  </span>
                </div>
              </div>
            </div>
          </div>

          <div className="border-t border-gray-200 pt-6">
            <button
              onClick={handleUpdateVisit}
              className="w-full bg-[#1E88E5] hover:bg-[#1565C0] text-white font-semibold py-3 rounded-xl flex items-center justify-center gap-2 text-lg transition-colors"
            >
              <svg width="22" height="22" fill="none">
                <rect x="4" y="4" width="14" height="14" rx="4" stroke="#fff" strokeWidth="1.5" />
                <path d="M11 8v6M8 11h6" stroke="#fff" strokeWidth="1.5" />
              </svg>
              Update Current Visit
            </button>
          </div>
        </div>

        {showReportList && (
          <ReportListModal
            patientReports={currentPatientReports}
            patientName={patientData.fullName}
            onClose={() => setShowReportList(false)}
            onSelectReport={(report) => {
              setShowReportList(false);
              setViewingReport(report);
            }}
          />
        )}
        {viewingReport && (
          <ReportViewerModal
            report={viewingReport}
            onClose={() => setViewingReport(null)}
          />
        )}
      </div>
    </div>
  );
}
