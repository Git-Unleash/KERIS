import React, { useState, useEffect } from "react";
import { useLocation, useNavigate } from "react-router-dom";

// Storage & API utilities
const STORAGE_KEY = 'keris_patient_reports';
const saveReportsToStorage = (reports) => localStorage.setItem(STORAGE_KEY, JSON.stringify(reports));
const loadReportsFromStorage = () => JSON.parse(localStorage.getItem(STORAGE_KEY) || '{}');
const sendOTPToPatient = async (phone) => new Promise(res => setTimeout(res, 500));
const validateOTP = async (phone, otp) => new Promise(res => setTimeout(() => res(otp === "123456"), 700));

// Utility InfoField component
const InfoField = ({ label, value }) => (
  <div className="min-w-0">
    <div className="text-[#666] text-xs font-medium mb-1">{label}</div>
    <div className="text-[#333] font-medium text-sm leading-relaxed break-words">{value}</div>
  </div>
);

// OTP Modal Component
function OTPModal({ phone, onClose, onVerified }) {
  const [otpValues, setOtpValues] = useState(Array(6).fill(""));
  const [isVerifying, setIsVerifying] = useState(false);
  const [otpError, setOtpError] = useState("");
  const [timeRemaining, setTimeRemaining] = useState(60);

  useEffect(() => {
    sendOTPToPatient(phone);
    const timer = setInterval(() => setTimeRemaining(t => t > 0 ? t - 1 : 0), 1000);
    return () => clearInterval(timer);
  }, [phone]);

  const handleChange = (idx, val) => {
    if (val !== "" && !/^[0-9]$/.test(val)) return;
    const newOtp = [...otpValues];
    newOtp[idx] = val;
    setOtpValues(newOtp);
    if (val && idx < 5) document.getElementById(`otp-input-${idx + 1}`)?.focus();
    setOtpError("");
  };

  const verifyOTP = async () => {
    const enteredOTP = otpValues.join('');
    if (enteredOTP.length === 6) {
      setIsVerifying(true);
      const isValid = await validateOTP(phone, enteredOTP);
      if (isValid) onVerified();
      else setOtpError("Invalid OTP. Please try again.");
      setIsVerifying(false);
    }
  };

  const resendOTP = () => {
    sendOTPToPatient(phone);
    setTimeRemaining(60);
    setOtpError("");
    setOtpValues(Array(6).fill(""));
    document.getElementById('otp-input-0')?.focus();
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-50">
      <div className="bg-white rounded-xl w-[90vw] max-w-[400px] shadow-lg">
        <div className="bg-[#1E88E5] rounded-t-xl px-6 py-4">
          <h2 className="text-white text-lg font-semibold">Patient Privacy Verification</h2>
        </div>
        <div className="px-6 py-6">
          <div className="mb-2 text-[#333] font-medium">OTP has been sent to patient's registered mobile number</div>
          <div className="mb-4 text-[#666] text-sm">OTP sent to <span className="font-mono">{phone.replace(/(\+91)(\d{4})(\d{4})(\d{2})/, '$1-XXXX-XXXX-$4')}</span></div>
          <div className="flex gap-2 justify-center mb-2">
            {otpValues.map((v, idx) => (
              <input
                key={idx}
                id={`otp-input-${idx}`}
                type="text"
                inputMode="numeric"
                maxLength="1"
                className={`w-10 h-12 text-center text-xl border rounded focus:outline-none ${v ? 'border-[#1E88E5]' : 'border-[#ccc]'}`}
                value={v}
                onChange={(e) => handleChange(idx, e.target.value)}
                autoFocus={idx === 0}
                disabled={isVerifying}
              />
            ))}
          </div>
          {otpError && <div className="text-[#EF4444] text-sm mb-2">{otpError}</div>}
          <div className="flex gap-2 mt-4">
            <button
              className="flex-1 bg-[#1E88E5] text-white font-semibold py-2 rounded disabled:opacity-60"
              disabled={otpValues.join('').length !== 6 || isVerifying}
              onClick={verifyOTP}
            >
              {isVerifying ? "Verifying..." : "Verify OTP"}
            </button>
            <button
              className="flex-1 bg-[#F5F5F5] text-[#1E88E5] font-semibold py-2 rounded border border-[#1E88E5] disabled:opacity-60"
              disabled={timeRemaining > 0}
              onClick={resendOTP}
            >
              Resend OTP
            </button>
          </div>
          <div className="flex justify-between items-center mt-3">
            <button className="text-[#666] px-3 py-1 rounded hover:bg-[#eee]" onClick={onClose}>Cancel</button>
            <span className="text-xs text-[#666]">Resend OTP in 0:{timeRemaining.toString().padStart(2, '0')}</span>
          </div>
        </div>
      </div>
    </div>
  );
}

// Report Viewer Modal
function ReportViewerModal({ report, onClose }) {
  if (!report) return null;

  const InfoRow = ({ label, value }) => value && <div><span className="font-semibold text-[#666]">{label}:</span> {value}</div>;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-75">
      <div className="bg-white rounded-xl max-w-5xl w-full max-h-[90vh] m-4 flex flex-col">
        <div className="flex items-center justify-between p-6 border-b bg-[#1E88E5] text-white rounded-t-xl">
          <h2 className="text-xl font-bold">Medical Report - {report.patientName}</h2>
          <button onClick={onClose} className="text-2xl hover:text-gray-200">×</button>
        </div>

        <div className="flex-1 overflow-y-auto p-6 space-y-6">
          <div className="bg-[#F8F9FA] rounded-lg p-4">
            <h3 className="text-lg font-semibold text-[#1E88E5] mb-3">Doctor Information</h3>
            <div className="grid grid-cols-2 gap-4 text-sm">
              <InfoRow label="Doctor" value={report.doctorName} />
              <InfoRow label="License" value={report.licenseNumber} />
              <InfoRow label="Specialization" value={report.specialization} />
              <InfoRow label="Hospital" value={report.hospitalName} />
            </div>
          </div>

          <div className="bg-[#E3F2FD] rounded-lg p-4">
            <h3 className="text-lg font-semibold text-[#1E88E5] mb-3">Visit Information</h3>
            <div className="grid grid-cols-3 gap-4 text-sm">
              <InfoRow label="Date" value={report.dateOfVisit} />
              <InfoRow label="Time" value={report.timeOfVisit} />
              <InfoRow label="Visit Type" value={report.visitType} />
            </div>
          </div>

          <div className="space-y-4">
            <h3 className="text-lg font-semibold text-[#1E88E5]">Clinical Assessment</h3>
            {report.chiefComplaint && (
              <div className="bg-[#FFF8E1] p-4 rounded-lg">
                <span className="font-semibold text-[#FF8F00]">Chief Complaint</span>
                <p className="mt-1 text-[#333]">{report.chiefComplaint}</p>
              </div>
            )}
            {report.history && (
              <div className="bg-[#E8F5E8] p-4 rounded-lg">
                <span className="font-semibold text-[#2E7D32]">History of Present Illness</span>
                <p className="mt-1 text-[#333]">{report.history}</p>
              </div>
            )}
            {report.diagnosis && (
              <div className="bg-[#E3F2FD] p-4 rounded-lg">
                <span className="font-semibold text-[#1E88E5]">Diagnosis</span>
                <p className="mt-1 text-[#333]">{report.diagnosis}</p>
              </div>
            )}
            {report.treatment && (
              <div className="bg-[#FFF0F5] p-4 rounded-lg">
                <span className="font-semibold text-[#C2185B]">Treatment Plan</span>
                <p className="mt-1 text-[#333]">{report.treatment}</p>
              </div>
            )}
          </div>

          {(report.bloodPressure || report.heartRate || report.temperature || report.painScale) && (
            <div className="bg-[#F8F9FA] rounded-lg p-4">
              <h3 className="text-lg font-semibold text-[#1E88E5] mb-3">Vital Signs</h3>
              <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 text-sm">
                {report.bloodPressure && <InfoRow label="BP" value={report.bloodPressure} />}
                {report.heartRate && <InfoRow label="HR" value={`${report.heartRate} bpm`} />}
                {report.temperature && <InfoRow label="Temp" value={`${report.temperature}°C`} />}
                {report.painScale && <InfoRow label="Pain" value={`${report.painScale}/10`} />}
              </div>
            </div>
          )}

          {report.prescriptions?.length > 0 && (
            <div className="bg-[#E8F5E8] rounded-lg p-4">
              <h3 className="text-lg font-semibold text-[#2E7D32] mb-3">Prescribed Medications</h3>
              <div className="border border-gray-300 rounded overflow-hidden">
                <div className="bg-gray-100 px-4 py-2 border-b"><h4 className="font-bold">Medicines</h4></div>
                <div className="bg-gray-50 border-b grid grid-cols-12 gap-2 px-4 py-2 text-sm font-semibold">
                  <div className="col-span-4">Name</div>
                  <div className="col-span-5">Instructions</div>
                  <div className="col-span-3">Frequency</div>
                </div>
                {report.prescriptions.map((med, idx) => (
                  <div key={idx} className="border-b grid grid-cols-12 gap-2 px-4 py-2 text-sm">
                    <div className="col-span-4 font-medium">{med.name}</div>
                    <div className="col-span-5">{med.instructions}</div>
                    <div className="col-span-3 text-center">{med.morning}-{med.afternoon}-{med.night}<br/><span className="text-xs text-[#666]">Morning - Afternoon - Night</span></div>
                  </div>
                ))}
              </div>
            </div>
          )}

          {report.medications && !report.prescriptions && (
            <div className="bg-[#E8F5E8] rounded-lg p-4">
              <h3 className="text-lg font-semibold text-[#2E7D32] mb-3">Prescribed Medications</h3>
              <p className="text-[#333]">{report.medications}</p>
            </div>
          )}

          {report.uploadedFiles?.length > 0 && (
            <div className="bg-[#F3E5F5] rounded-lg p-4">
              <h3 className="text-lg font-semibold text-[#7B1FA2] mb-3">📎 Attached Documents ({report.uploadedFiles.length})</h3>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
                {report.uploadedFiles.map((file, idx) => (
                  <div key={idx} className="bg-white p-3 rounded-lg flex items-center gap-3 border">
                    <div className="text-2xl">{file.type?.includes('pdf') ? '📄' : file.type?.includes('image') ? '🖼️' : '📎'}</div>
                    <div className="flex-1 min-w-0">
                      <div className="font-medium truncate">{file.name}</div>
                      <div className="text-xs text-[#666]">{file.size} • {file.category}</div>
                    </div>
                    {file.url && <button onClick={() => window.open(file.url, '_blank')} className="text-[#1E88E5] p-2 rounded">👁️</button>}
                  </div>
                ))}
              </div>
            </div>
          )}

          <div className="text-xs text-[#666] border-t pt-4 bg-[#F8F9FA] rounded p-4">
            <div className="grid grid-cols-1 md:grid-cols-3 gap-2">
              <div>Report ID: {report.reportId}</div>
              <div>Generated: {new Date(report.createdAt).toLocaleString()}</div>
              <div>Patient ID: {report.patientId}</div>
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

// Report List Modal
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
            {patientReports.sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt)).map((report, index) => (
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

                <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mb-4">
                  <div><span className="font-semibold text-[#666] text-sm">Visit Type:</span><p>{report.visitType}</p></div>
                  <div><span className="font-semibold text-[#666] text-sm">Doctor:</span><p>{report.doctorName}</p></div>
                  <div><span className="font-semibold text-[#666] text-sm">Visit Date:</span><p>{report.dateOfVisit}</p></div>
                </div>

                {report.chiefComplaint && <div className="mb-3"><span className="font-semibold text-[#666] text-sm">Chief Complaint:</span><p className="text-sm">{report.chiefComplaint}</p></div>}
                {report.diagnosis && <div className="mb-3"><span className="font-semibold text-[#666] text-sm">Diagnosis:</span><p className="text-sm">{report.diagnosis}</p></div>}
                {report.uploadedFiles?.length > 0 && <div className="mb-3"><span className="font-semibold text-[#666] text-sm">Attachments:</span><p className="text-sm">{report.uploadedFiles.length} file(s)</p></div>}

                <div className="flex justify-end">
                  <button onClick={() => onSelectReport(report)} className="bg-[#1E88E5] text-white px-4 py-2 rounded-lg hover:bg-[#1565C0] text-sm">View Full Report</button>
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

// Prescription Manager
function PrescriptionManager({ prescriptions, setPrescriptions }) {
  const [newMed, setNewMed] = useState({ name: "", instructions: "", morning: 0, afternoon: 0, night: 0 });

  const addMedicine = () => {
    if (newMed.name.trim()) {
      setPrescriptions([...prescriptions, { ...newMed, id: Date.now() }]);
      setNewMed({ name: "", instructions: "", morning: 0, afternoon: 0, night: 0 });
    }
  };

  const updateMedicine = (id, field, value) => {
    setPrescriptions(prescriptions.map(med => med.id === id ? { ...med, [field]: value } : med));
  };

  const removeMedicine = (id) => {
    setPrescriptions(prescriptions.filter(med => med.id !== id));
  };

  return (
    <div className="mb-4">
      <label className="block text-xs text-[#666] font-semibold mb-3">Prescribed Medications</label>
      
      {prescriptions.length > 0 && (
        <div className="border border-gray-300 rounded-lg mb-4 overflow-hidden">
          <div className="bg-gray-100 border-b border-gray-300">
            <div className="px-4 py-2"><h3 className="font-bold text-[#333] text-lg">Medicines</h3></div>
          </div>
          
          <div className="bg-gray-50 border-b border-gray-300 grid grid-cols-12 gap-2 px-4 py-2 text-sm font-semibold text-[#333]">
            <div className="col-span-4">Name</div>
            <div className="col-span-4">Instructions</div>
            <div className="col-span-3">Frequency</div>
            <div className="col-span-1">Action</div>
          </div>
          
          {prescriptions.map((med) => (
            <div key={med.id} className="border-b border-gray-200 grid grid-cols-12 gap-2 px-4 py-3 items-center">
              <div className="col-span-4">
                <input
                  type="text"
                  value={med.name}
                  onChange={(e) => updateMedicine(med.id, 'name', e.target.value)}
                  className="w-full border border-gray-300 rounded px-2 py-1 text-sm"
                  placeholder="Medicine name"
                />
              </div>
              
              <div className="col-span-4">
                <textarea
                  value={med.instructions}
                  onChange={(e) => updateMedicine(med.id, 'instructions', e.target.value)}
                  className="w-full border border-gray-300 rounded px-2 py-1 text-sm resize-none"
                  rows="2"
                  placeholder="Instructions for use"
                />
              </div>
              
              <div className="col-span-3">
                <div className="flex items-center gap-1 text-xs">
                  <div className="flex flex-col items-center">
                    <input
                      type="number"
                      min="0"
                      max="10"
                      value={med.morning}
                      onChange={(e) => updateMedicine(med.id, 'morning', parseInt(e.target.value) || 0)}
                      className="w-12 h-8 border border-gray-300 rounded text-center text-xs"
                    />
                    <span className="text-xs text-[#666]">Morning</span>
                  </div>
                  <span className="mx-1">-</span>
                  <div className="flex flex-col items-center">
                    <input
                      type="number"
                      min="0"
                      max="10"
                      value={med.afternoon}
                      onChange={(e) => updateMedicine(med.id, 'afternoon', parseInt(e.target.value) || 0)}
                      className="w-12 h-8 border border-gray-300 rounded text-center text-xs"
                    />
                    <span className="text-xs text-[#666]">Afternoon</span>
                  </div>
                  <span className="mx-1">-</span>
                  <div className="flex flex-col items-center">
                    <input
                      type="number"
                      min="0"
                      max="10"
                      value={med.night}
                      onChange={(e) => updateMedicine(med.id, 'night', parseInt(e.target.value) || 0)}
                      className="w-12 h-8 border border-gray-300 rounded text-center text-xs"
                    />
                    <span className="text-xs text-[#666]">Night</span>
                  </div>
                </div>
              </div>
              
              <div className="col-span-1 flex justify-center">
                <button
                  type="button"
                  onClick={() => removeMedicine(med.id)}
                  className="text-red-600 hover:text-red-800 p-1"
                  title="Remove medicine"
                >
                  <svg width="16" height="16" fill="none" viewBox="0 0 24 24">
                    <path stroke="currentColor" strokeWidth="2" d="M6 18L18 6m0 12L6 6"/>
                  </svg>
                </button>
              </div>
            </div>
          ))}
        </div>
      )}
      
      <div className="bg-[#F8F9FA] border border-gray-300 rounded-lg p-4">
        <h4 className="text-sm font-semibold text-[#333] mb-3">Add New Medicine</h4>
        
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-3">
          <div>
            <input
              type="text"
              value={newMed.name}
              onChange={(e) => setNewMed({...newMed, name: e.target.value})}
              className="w-full border border-gray-300 rounded px-3 py-2 text-sm"
              placeholder="Medicine name (e.g., Tab. Zerodol SP)"
            />
          </div>
          <div>
            <textarea
              value={newMed.instructions}
              onChange={(e) => setNewMed({...newMed, instructions: e.target.value})}
              className="w-full border border-gray-300 rounded px-3 py-2 text-sm resize-none"
              rows="2"
              placeholder="Instructions (e.g., 4 days after meal)"
            />
          </div>
        </div>
        
        <div className="flex items-center gap-4 mb-3">
          <span className="text-sm text-[#666] font-medium">Frequency:</span>
          <div className="flex items-center gap-2">
            {['morning', 'afternoon', 'night'].map(time => (
              <div key={time} className="flex flex-col items-center">
                <input
                  type="number"
                  min="0"
                  max="10"
                  value={newMed[time]}
                  onChange={(e) => setNewMed({...newMed, [time]: parseInt(e.target.value) || 0})}
                  className="w-16 h-8 border border-gray-300 rounded text-center text-sm"
                />
                <span className="text-xs text-[#666] capitalize">{time}</span>
              </div>
            ))}
          </div>
        </div>
        
        <button
          type="button"
          onClick={addMedicine}
          className="bg-[#1E88E5] text-white px-4 py-2 rounded-lg text-sm hover:bg-[#1565C0] transition-colors"
        >
          Add Medicine
        </button>
      </div>
    </div>
  );
}

// Updated Doctor Update Form with profile integration and no digital signature
function DoctorUpdateForm({ patient, onClose }) {
  // Get latest doctor profile from localStorage
  const doctorProfile = JSON.parse(localStorage.getItem("doctorProfile")) || {
    fullName: "Doctor",
    licenseNumber: "",
    specialization: "",
    hospital: ""
  };

  const [form, setForm] = useState({
    doctorName: doctorProfile.fullName,
    licenseNumber: doctorProfile.licenseNumber,
    specialization: doctorProfile.specialization,
    hospitalName: doctorProfile.hospital,
    dateOfVisit: new Date().toISOString().slice(0, 10),
    timeOfVisit: new Date().toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit', hour12: false }),
    visitType: "Follow-up",
    chiefComplaint: "",
    history: "",
    painScale: 5,
    reviewOfSystems: "",
    bloodPressure: "",
    heartRate: "",
    temperature: "",
    respiratoryRate: "",
    oxygenSaturation: "",
    weight: "",
    height: "",
    diagnosis: "",
    treatment: ""
  });

  useEffect(() => {
    setForm(prev => ({
      ...prev,
      doctorName: doctorProfile.fullName,
      licenseNumber: doctorProfile.licenseNumber,
      specialization: doctorProfile.specialization,
      hospitalName: doctorProfile.hospital
    }));
  }, [doctorProfile.fullName, doctorProfile.licenseNumber, doctorProfile.specialization, doctorProfile.hospital]);

  const [prescriptions, setPrescriptions] = useState([]);
  const [uploadedFiles, setUploadedFiles] = useState([]);
  const [selectedCategory, setSelectedCategory] = useState("Lab Reports");
  const [isDragging, setIsDragging] = useState(false);
  const [uploadProgress, setUploadProgress] = useState({});
  const [previewFile, setPreviewFile] = useState(null);

  const handleChange = (e) => {
    const { name, value } = e.target;
    setForm(prev => ({ ...prev, [name]: value }));
  };

  // FILE UPLOAD FUNCTIONALITY - COMPLETE
  const fileCategories = [
    { id: "lab-reports", label: "Lab Reports", icon: "🧪" },
    { id: "xrays-imaging", label: "X-rays/Imaging", icon: "📷" },
    { id: "prescriptions", label: "Prescriptions", icon: "💊" },
    { id: "referrals", label: "Referrals", icon: "📋" },
    { id: "other", label: "Other", icon: "📎" }
  ];

  const acceptedFileTypes = {
    'application/pdf': ['.pdf'],
    'image/jpeg': ['.jpg', '.jpeg'],
    'image/png': ['.png'],
    'application/msword': ['.doc'],
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document': ['.docx']
  };

  const maxFileSize = 10 * 1024 * 1024; // 10MB

  const validateFile = (file) => {
    if (file.size > maxFileSize) {
      return { valid: false, error: `File size must be less than ${maxFileSize / (1024 * 1024)}MB` };
    }

    const isValidType = Object.keys(acceptedFileTypes).includes(file.type) ||
                       Object.values(acceptedFileTypes).flat().some(ext => file.name.toLowerCase().endsWith(ext));
    
    if (!isValidType) {
      return { valid: false, error: 'File type not supported. Please upload PDF, JPG, PNG, DOC, or DOCX files.' };
    }

    return { valid: true };
  };

  const generateFileId = () => Date.now() + Math.random().toString(36).substr(2, 9);

  const handleFileUpload = (files) => {
    Array.from(files).forEach(file => {
      const validation = validateFile(file);
      if (!validation.valid) {
        alert(validation.error);
        return;
      }

      const fileId = generateFileId();
      const fileInfo = {
        id: fileId,
        name: file.name,
        size: (file.size / 1024).toFixed(1) + ' KB',
        type: file.type,
        category: selectedCategory,
        uploadDate: new Date().toISOString(),
        file: file,
        url: URL.createObjectURL(file)
      };

      setUploadProgress(prev => ({ ...prev, [fileId]: 0 }));
      setUploadedFiles(prev => [...prev, fileInfo]);

      let progress = 0;
      const uploadInterval = setInterval(() => {
        progress += Math.random() * 30;
        if (progress >= 100) {
          progress = 100;
          clearInterval(uploadInterval);
          setUploadProgress(prev => {
            const newProgress = { ...prev };
            delete newProgress[fileId];
            return newProgress;
          });
          return;
        }
        setUploadProgress(prev => ({ ...prev, [fileId]: Math.round(progress) }));
      }, 200);
    });
  };

  const handleDragOver = (e) => {
    e.preventDefault();
    setIsDragging(true);
  };

  const handleDragLeave = (e) => {
    e.preventDefault();
    setIsDragging(false);
  };

  const handleDrop = (e) => {
    e.preventDefault();
    setIsDragging(false);
    const files = e.dataTransfer.files;
    if (files.length > 0) {
      handleFileUpload(files);
    }
  };

  const handleFileInputChange = (e) => {
    const files = e.target.files;
    if (files.length > 0) {
      handleFileUpload(files);
    }
  };

  const deleteFile = (fileId) => {
    setUploadedFiles(prev => {
      const fileToDelete = prev.find(f => f.id === fileId);
      if (fileToDelete && fileToDelete.url) {
        URL.revokeObjectURL(fileToDelete.url);
      }
      return prev.filter(f => f.id !== fileId);
    });
    setUploadProgress(prev => {
      const newProgress = { ...prev };
      delete newProgress[fileId];
      return newProgress;
    });
  };

  const viewFile = (file) => {
    setPreviewFile(file);
  };

  const downloadFile = (file) => {
    const link = document.createElement('a');
    link.href = file.url;
    link.download = file.name;
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  const getFileIcon = (fileType) => {
    if (fileType.includes('pdf')) return '📄';
    if (fileType.includes('image')) return '🖼️';
    if (fileType.includes('word') || fileType.includes('document')) return '📝';
    return '📎';
  };

  const handleSaveReport = () => {
    const reportData = {
      reportId: `RPT-${Date.now()}`,
      patientId: patient.id,
      patientName: patient.fullName,
      createdAt: new Date().toISOString(),
      ...form,
      prescriptions: prescriptions,
      uploadedFiles: uploadedFiles
    };

    const existingReports = loadReportsFromStorage();
    if (!existingReports[patient.id]) {
      existingReports[patient.id] = [];
    }
    existingReports[patient.id].push(reportData);
    saveReportsToStorage(existingReports);

    alert("Patient report saved successfully!");
    onClose();
  };

  return (
    <div className="bg-white rounded-xl shadow p-6 mt-6">
      <div className="font-bold text-lg mb-2 text-[#1E88E5]">Update Current Visit</div>
      
      {/* Doctor Information - Updated to use profile data without digital signature */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <InfoField label="Doctor's Full Name" value={form.doctorName} />
        <InfoField label="License Number" value={form.licenseNumber} />
        <InfoField label="Specialization" value={form.specialization} />
        <InfoField label="Hospital/Clinic" value={form.hospitalName} />
        <InfoField label="Date of Visit" value={form.dateOfVisit} />
        <InfoField label="Time of Visit" value={form.timeOfVisit} />
        <div>
          <div className="text-[#666] text-xs">Visit Type</div>
          <select name="visitType" value={form.visitType} onChange={handleChange} className="w-full border rounded px-2 py-1">
            <option>Follow-up</option>
            <option>Routine checkup</option>
            <option>Emergency</option>
            <option>New patient</option>
          </select>
        </div>
      </div>

      <div className="mt-4">
        <div className="text-[#1E88E5] font-semibold mb-2">SOAP Assessment</div>
        
        <div className="mb-2">
          <label className="block text-xs text-[#666]">Chief Complaint</label>
          <textarea name="chiefComplaint" value={form.chiefComplaint} onChange={handleChange} className="w-full border rounded px-2 py-1" />
        </div>
        
        <div className="mb-2">
          <label className="block text-xs text-[#666]">History of Present Illness</label>
          <textarea name="history" value={form.history} onChange={handleChange} className="w-full border rounded px-2 py-1" />
        </div>
        
        <div className="mb-2">
          <label className="block text-xs text-[#666]">Pain Scale ({form.painScale})</label>
          <input type="range" min="1" max="10" name="painScale" value={form.painScale} onChange={handleChange} className="w-full" />
        </div>
        
        <div className="mb-2">
          <label className="block text-xs text-[#666]">Review of Systems</label>
          <input name="reviewOfSystems" value={form.reviewOfSystems} onChange={handleChange} className="w-full border rounded px-2 py-1" />
        </div>
        
        <div className="grid grid-cols-2 gap-2 mb-2">
          <input name="bloodPressure" value={form.bloodPressure} onChange={handleChange} placeholder="Blood Pressure" className="border rounded px-2 py-1" />
          <input name="heartRate" value={form.heartRate} onChange={handleChange} placeholder="Heart Rate" className="border rounded px-2 py-1" />
          <input name="temperature" value={form.temperature} onChange={handleChange} placeholder="Temperature" className="border rounded px-2 py-1" />
          <input name="respiratoryRate" value={form.respiratoryRate} onChange={handleChange} placeholder="Respiratory Rate" className="border rounded px-2 py-1" />
          <input name="oxygenSaturation" value={form.oxygenSaturation} onChange={handleChange} placeholder="Oxygen Saturation" className="border rounded px-2 py-1" />
          <input name="weight" value={form.weight} onChange={handleChange} placeholder="Weight" className="border rounded px-2 py-1" />
          <input name="height" value={form.height} onChange={handleChange} placeholder="Height" className="border rounded px-2 py-1" />
        </div>
        
        <div className="mb-2">
          <label className="block text-xs text-[#666]">Diagnosis</label>
          <input name="diagnosis" value={form.diagnosis} onChange={handleChange} className="w-full border rounded px-2 py-1" />
        </div>
        
        <div className="mb-2">
          <label className="block text-xs text-[#666]">Treatment Plan</label>
          <textarea name="treatment" value={form.treatment} onChange={handleChange} className="w-full border rounded px-2 py-1" />
        </div>

        <PrescriptionManager prescriptions={prescriptions} setPrescriptions={setPrescriptions} />

        {/* FILE UPLOAD SECTION - COMPLETE */}
        <div className="mt-6 border-t pt-6">
          <div className="text-[#1E88E5] font-semibold text-lg mb-4 flex items-center gap-2">
            <svg width="24" height="24" fill="none">
              <path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8l-6-6z" stroke="#1E88E5" strokeWidth="2"/>
              <polyline points="14,2 14,8 20,8" stroke="#1E88E5" strokeWidth="2"/>
              <line x1="16" y1="13" x2="8" y2="13" stroke="#1E88E5" strokeWidth="2"/>
              <line x1="16" y1="17" x2="8" y2="17" stroke="#1E88E5" strokeWidth="2"/>
              <polyline points="10,9 9,9 8,9" stroke="#1E88E5" strokeWidth="2"/>
            </svg>
            Upload Medical Documents
          </div>

          <div className="mb-4">
            <label className="block text-sm text-[#666] mb-2">Document Category</label>
            <div className="flex flex-wrap gap-2">
              {fileCategories.map(category => (
                <button
                  key={category.id}
                  type="button"
                  onClick={() => setSelectedCategory(category.label)}
                  className={`px-3 py-2 rounded-lg text-sm font-medium transition-all ${
                    selectedCategory === category.label 
                      ? 'bg-[#1E88E5] text-white' 
                      : 'bg-[#F5F5F5] text-[#666] hover:bg-[#E3F2FD]'
                  }`}
                >
                  {category.icon} {category.label}
                </button>
              ))}
            </div>
          </div>

          <div 
            className={`border-2 border-dashed rounded-xl p-8 text-center transition-all ${
              isDragging 
                ? 'border-[#1E88E5] bg-[#E3F2FD]' 
                : 'border-[#D1D5DB] hover:border-[#1E88E5] hover:bg-[#F8F9FA]'
            }`}
            onDragOver={handleDragOver}
            onDragLeave={handleDragLeave}
            onDrop={handleDrop}
          >
            <svg width="48" height="48" fill="none" className="mx-auto mb-4 text-[#1E88E5]">
              <path d="M28 8H12a4 4 0 00-4 4v20m32-12v8m0 0v8a4 4 0 01-4 4H12a4 4 0 01-4-4v-4m32-4l-3.172-3.172a4 4 0 00-5.656 0L28 28M8 32l9.172-9.172a4 4 0 015.656 0L28 28m0 0l4 4m4-24h8m-4-4v8m-12 4h.02" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
            </svg>
            <h3 className="text-lg font-semibold text-[#333] mb-2">
              Drag & drop files here or{' '}
              <label className="text-[#1E88E5] cursor-pointer hover:underline">
                click to browse
                <input
                  type="file"
                  multiple
                  className="hidden"
                  accept=".pdf,.jpg,.jpeg,.png,.doc,.docx"
                  onChange={handleFileInputChange}
                />
              </label>
            </h3>
            <p className="text-[#666] text-sm">
              Supported formats: PDF, JPG, PNG, DOC, DOCX (Max 10MB each)
            </p>
            <p className="text-[#666] text-xs mt-1">
              Selected category: <span className="font-semibold text-[#1E88E5]">{selectedCategory}</span>
            </p>
          </div>

          {uploadedFiles.length > 0 && (
            <div className="mt-6">
              <h4 className="text-[#333] font-semibold mb-3">Uploaded Documents ({uploadedFiles.length})</h4>
              <div className="space-y-2">
                {uploadedFiles.map(file => (
                  <div key={file.id} className="bg-[#F8F9FA] rounded-lg p-3 flex items-center gap-3">
                    <div className="text-2xl">{getFileIcon(file.type)}</div>
                    <div className="flex-1 min-w-0">
                      <div className="font-medium text-[#333] truncate">{file.name}</div>
                      <div className="text-xs text-[#666] flex items-center gap-2">
                        <span>{file.size}</span>
                        <span>•</span>
                        <span>{file.category}</span>
                        <span>•</span>
                        <span>{new Date(file.uploadDate).toLocaleString()}</span>
                      </div>
                      {uploadProgress[file.id] !== undefined && (
                        <div className="mt-1">
                          <div className="bg-[#E5E7EB] rounded-full h-1.5">
                            <div 
                              className="bg-[#1E88E5] h-1.5 rounded-full transition-all duration-300" 
                              style={{ width: `${uploadProgress[file.id]}%` }}
                            ></div>
                          </div>
                          <div className="text-xs text-[#1E88E5] mt-1">Uploading... {uploadProgress[file.id]}%</div>
                        </div>
                      )}
                    </div>
                    <div className="flex items-center gap-2">
                      <button
                        type="button"
                        onClick={() => viewFile(file)}
                        className="p-2 text-[#1E88E5] hover:bg-[#E3F2FD] rounded-lg transition-colors"
                        title="View file"
                      >
                        <svg width="18" height="18" fill="none">
                          <path d="M1 9s4-8 8-8 8 8 8 8-4 8-8 8-8-8-8-8z" stroke="currentColor" strokeWidth="2"/>
                          <circle cx="9" cy="9" r="3" stroke="currentColor" strokeWidth="2"/>
                        </svg>
                      </button>
                      <button
                        type="button"
                        onClick={() => downloadFile(file)}
                        className="p-2 text-[#10B981] hover:bg-[#D1FAE5] rounded-lg transition-colors"
                        title="Download file"
                      >
                        <svg width="18" height="18" fill="none">
                          <path d="M21 15v4a2 2 0 01-2 2H5a2 2 0 01-2-2v-4M7 10l5 5 5-5M12 15V3" stroke="currentColor" strokeWidth="2"/>
                        </svg>
                      </button>
                      <button
                        type="button"
                        onClick={() => deleteFile(file.id)}
                        className="p-2 text-[#EF4444] hover:bg-[#FEE2E2] rounded-lg transition-colors"
                        title="Delete file"
                      >
                        <svg width="18" height="18" fill="none">
                          <polyline points="3,6 5,6 21,6" stroke="currentColor" strokeWidth="2"/>
                          <path d="M8 6V4a2 2 0 012-2h4a2 2 0 012 2v2m3 0v14a2 2 0 01-2 2H7a2 2 0 01-2-2V6h14zM10 11v6M14 11v6" stroke="currentColor" strokeWidth="2"/>
                        </svg>
                      </button>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          )}

          {previewFile && (
            <div className="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-75">
              <div className="bg-white rounded-xl max-w-4xl max-h-[90vh] w-full m-4 flex flex-col">
                <div className="flex items-center justify-between p-4 border-b">
                  <h3 className="text-lg font-semibold text-[#333]">File Preview - {previewFile.name}</h3>
                  <button onClick={() => setPreviewFile(null)} className="text-[#666] hover:text-[#333] text-2xl">×</button>
                </div>
                <div className="flex-1 p-4 overflow-auto">
                  {previewFile.type.includes('image') ? (
                    <img src={previewFile.url} alt={previewFile.name} className="max-w-full max-h-full mx-auto" />
                  ) : previewFile.type.includes('pdf') ? (
                    <iframe src={previewFile.url} className="w-full h-96 border rounded" title={previewFile.name}></iframe>
                  ) : (
                    <div className="text-center py-8">
                      <div className="text-4xl mb-4">{getFileIcon(previewFile.type)}</div>
                      <p className="text-[#666]">Preview not available for this file type</p>
                      <button onClick={() => downloadFile(previewFile)} className="mt-4 bg-[#1E88E5] text-white px-4 py-2 rounded-lg hover:bg-[#1565C0]">
                        Download to View
                      </button>
                    </div>
                  )}
                </div>
              </div>
            </div>
          )}
        </div>

        <div className="flex justify-end mt-6 pt-4 border-t">
          <div className="flex gap-3">
            <button
              type="button"
              className="bg-[#F5F5F5] text-[#666] px-6 py-2 rounded-lg hover:bg-[#E5E5E5] transition-colors"
              onClick={onClose}
            >
              Cancel
            </button>
            <button
              type="button"
              className="bg-[#1E88E5] text-white px-6 py-2 rounded-lg hover:bg-[#1565C0] transition-colors"
              onClick={handleSaveReport}
            >
              Save Report
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}

// Main ViewDetails Component
export default function ViewDetails() {
  const location = useLocation();
  const navigate = useNavigate();
  const patient = location.state?.patient;

  const [showOtpModal, setShowOtpModal] = useState(true);
  const [otpVerified, setOtpVerified] = useState(false);
  const [showDoctorForm, setShowDoctorForm] = useState(false);
  const [viewingReport, setViewingReport] = useState(null);
  const [showReportList, setShowReportList] = useState(false);
  const [currentPatientReports, setCurrentPatientReports] = useState([]);

  useEffect(() => {
    if (!patient) navigate('/doctor/patient-details');
  }, [patient, navigate]);

  if (!patient) return <div>Loading...</div>;

  const handleOtpVerified = () => { setOtpVerified(true); setShowOtpModal(false); };
  
  const viewPatientReports = (patientId) => {
    const reports = loadReportsFromStorage()[patientId];
    if (reports?.length) {
      setCurrentPatientReports(reports);
      setShowReportList(true);
    } else {
      alert("No reports found for this patient. Please add a visit first.");
    }
  };

  const sections = [
    {
      title: "Personal Information",
      icon: <path d="M10 2a4 4 0 100 8 4 4 0 000-8zM4 18a6 6 0 1112 0" stroke="#1E88E5" strokeWidth="1.5" strokeLinecap="round"/>,
      bgColor: "bg-[#F8F9FA]", textColor: "text-[#1E88E5]",
      fields: [
        ["Full Name", patient.fullName], ["Age", `${patient.age} years`], ["Gender", patient.gender],
        ["Phone Number", patient.phone], ["Home State", patient.homeState || "Not specified"],
        ["Current Location in Kerala", patient.address], ["Occupation", patient.occupation || "Not specified"],
        ["Current Employer", patient.currentEmployer || "Not specified"],
        ["Preferred Language", patient.preferredLanguage || patient.language]
      ]
    },
    {
      title: "Emergency Contact", 
      icon: <path d="M3 5a2 2 0 012-2h1.586a1 1 0 01.707.293l.414.414a1 1 0 00.707.293H10a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2V5z" stroke="#F57C00" strokeWidth="1.5"/>,
      bgColor: "bg-[#FFF3E0]", textColor: "text-[#F57C00]",
      fields: [["Contact Name", patient.emergencyName || "Not provided"], ["Contact Phone", patient.emergencyPhone || "Not provided"]]
    },
    {
      title: "Family History",
      icon: <path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2M9 7a4 4 0 100 8 4 4 0 000-8z" stroke="#C2185B" strokeWidth="1.5"/>,
      bgColor: "bg-[#FFF0F5]", textColor: "text-[#C2185B]",
      fields: [
        ["Diabetes", patient.familyHistory?.diabetes || "No family history"],
        ["Heart Disease", patient.familyHistory?.heartDisease || "No family history"],
        ["Hypertension", patient.familyHistory?.hypertension || "No family history"],
        ["Allergies", patient.familyHistory?.allergies || "No known family allergies"],
        ["Chronic Conditions", patient.familyHistory?.chronicConditions || "None reported"]
      ]
    },
    {
      title: "Basic Health Information",
      icon: <><path d="M10 2L3 7v11a2 2 0 002 2h10a2 2 0 002-2V7l-7-5z" stroke="#2E7D32" strokeWidth="1.5"/><path d="M8 11h4M10 9v4" stroke="#2E7D32" strokeWidth="1.5"/></>,
      bgColor: "bg-[#E8F5E8]", textColor: "text-[#2E7D32]",
      fields: [
        ["Blood Group", patient.bloodGroup || "Not specified"], ["Known Allergies", patient.allergies || "None reported"],
        ["Daily Medications", patient.medications || "None currently"], ["Smoking/Alcohol Habits", patient.smokingHabits || "Not specified"],
        ["Work Environment Type", patient.workEnvironment || "Not specified"], ["Last Visit Date", patient.lastVisit]
      ]
    }
  ];

  return (
    <div className="min-h-screen bg-[#F5F5F5] py-8 px-4">
      <div className="max-w-6xl mx-auto">
        <button onClick={() => navigate('/doctor/patient-details')} className="mb-6 flex items-center gap-2 text-[#1E88E5] hover:text-[#1565C0] font-semibold">
          <svg width="20" height="20" fill="none"><path d="M19 12H5M12 19l-7-7 7-7" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/></svg>
          Back to Patient List
        </button>

        {showOtpModal && <OTPModal phone={patient?.phone} onClose={() => navigate('/doctor/patient-details')} onVerified={handleOtpVerified} />}

        {otpVerified && (
          <div className="fixed inset-0 z-40 flex items-center justify-center bg-black bg-opacity-40 p-4">
            <div className="bg-white rounded-xl shadow-lg max-w-6xl w-full max-h-[90vh] overflow-hidden relative flex flex-col">
              <div className="flex-shrink-0 border-b border-gray-200 px-6 py-4">
                <button className="absolute top-4 right-6 text-[#1E88E5] text-2xl hover:text-[#1565C0] z-10" onClick={() => navigate('/doctor/patient-details')}>×</button>
                <div className="text-[#1E88E5] font-bold text-xl mb-1">Patient Details - {patient.fullName}</div>
                <div className="text-[#666] text-sm">Digital Health ID: <span className="font-mono">{patient.id}</span></div>
              </div>

              <div className="flex-1 overflow-y-auto px-6 py-4">
                {sections.map((section, idx) => (
                  <div key={idx} className={`${section.bgColor} rounded-lg p-4 mb-4`}>
                    <h3 className={`${section.textColor} font-semibold text-lg mb-3 flex items-center gap-2`}>
                      <svg width="20" height="20" fill="none">{section.icon}</svg>
                      {section.title}
                    </h3>
                    <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-x-8 gap-y-3">
                      {section.fields.map(([label, value], i) => <InfoField key={i} label={label} value={value} />)}
                    </div>
                  </div>
                ))}

                {patient.fileNames?.length > 0 && (
                  <div className="bg-[#F3E5F5] rounded-lg p-4 mb-4">
                    <h3 className="text-[#7B1FA2] font-semibold text-lg mb-3 flex items-center gap-2">
                      <svg width="20" height="20" fill="none"><path d="M14 2H6a2 2 0 00-2 2v16l4-2 4 2 4-2V4a2 2 0 00-2-2z" stroke="#7B1FA2" strokeWidth="1.5"/></svg>
                      Uploaded Documents
                    </h3>
                    <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-3">
                      {patient.fileNames.map((fileName, idx) => (
                        <div key={idx} className="flex items-center gap-2 p-2 bg-white rounded border">
                          <svg width="16" height="16" fill="none"><path d="M4 2v16l4-2 4 2V2H4z" stroke="#7B1FA2" strokeWidth="1.2"/></svg>
                          <span className="text-sm flex-1">{fileName}</span>
                        </div>
                      ))}
                    </div>
                  </div>
                )}

                <div className="bg-[#E3F2FD] rounded-lg p-4 mb-4">
                  <h3 className="text-[#1E88E5] font-semibold text-lg mb-3 flex items-center gap-2">
                    <svg width="20" height="20" fill="none"><path d="M9 12h6M9 16h6M9 8h6M4 6h16M6 2v4M18 2v4" stroke="#1E88E5" strokeWidth="1.5" strokeLinecap="round"/></svg>
                    Previous Consultations
                  </h3>
                  <div className="text-[#666] text-sm mb-2">Latest patient interactions and medical history</div>
                  <div className="border border-gray-200 rounded-lg overflow-hidden">
                    <div className="bg-gray-50 px-4 py-2 grid grid-cols-5 gap-4 text-xs font-semibold text-gray-600 uppercase">
                      {["Date", "Doctor", "Complaint", "Status", "Action"].map(h => <div key={h}>{h}</div>)}
                    </div>
                    <div className="px-4 py-3 border-b grid grid-cols-5 gap-4 items-center">
                      <div className="text-sm">{patient.lastVisit}</div>
                      <div className="text-sm">Dr. Priya Nair</div>
                      <div className="text-sm">{patient.complaint}</div>
                      <div><span className={`px-2 py-1 rounded-full text-xs font-semibold ${patient.status === "Critical" ? "bg-red-100 text-red-700" : patient.status === "Needs Attention" ? "bg-yellow-100 text-yellow-700" : "bg-green-100 text-green-700"}`}>{patient.status}</span></div>
                      <div><button onClick={() => viewPatientReports(patient.id)} className="text-[#1E88E5] text-xs font-semibold hover:underline">View Reports</button></div>
                    </div>
                  </div>
                </div>
              </div>

              <div className="flex-shrink-0 border-t border-gray-200 px-6 py-4">
                <button onClick={() => setShowDoctorForm(true)} className="w-full bg-[#1E88E5] hover:bg-[#1565C0] text-white font-semibold py-3 rounded-xl flex items-center justify-center gap-2 text-lg transition-colors">
                  <svg width="22" height="22" fill="none"><rect x="4" y="4" width="14" height="14" rx="4" stroke="#fff" strokeWidth="1.5"/><path d="M11 8v6M8 11h6" stroke="#fff" strokeWidth="1.5"/></svg>
                  Update Current Visit
                </button>
              </div>

              {showDoctorForm && (
                <div className="absolute inset-0 bg-white rounded-xl flex flex-col">
                  <div className="flex-shrink-0 border-b border-gray-200 px-6 py-4">
                    <button className="absolute top-4 right-6 text-[#1E88E5] text-2xl hover:text-[#1565C0]" onClick={() => setShowDoctorForm(false)}>×</button>
                    <div className="text-[#1E88E5] font-bold text-xl">Update Current Visit - {patient.fullName}</div>
                  </div>
                  
                  <div className="flex-1 overflow-y-auto px-6 py-4">
                    <DoctorUpdateForm patient={patient} onClose={() => setShowDoctorForm(false)} />
                  </div>
                </div>
              )}
            </div>
          </div>
        )}

        {showReportList && <ReportListModal patientReports={currentPatientReports} patientName={patient?.fullName} onClose={() => setShowReportList(false)} onSelectReport={(report) => { setShowReportList(false); setViewingReport(report); }} />}
        {viewingReport && <ReportViewerModal report={viewingReport} onClose={() => setViewingReport(null)} />}
      </div>
    </div>
  );
}
