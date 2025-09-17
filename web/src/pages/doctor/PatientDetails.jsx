import React, { useState, useEffect } from "react";
import { useLocation } from "react-router-dom";
import axios from "axios";

// Configure axios base URL
const API_BASE_URL = "http://localhost:3000";
axios.defaults.baseURL = API_BASE_URL;

const bloodGroups = ["All Blood Groups", "A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"];

// REPORT STORAGE FUNCTIONS
const STORAGE_KEY = 'keris_patient_reports';

const saveReportsToStorage = (reports) => {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(reports));
  } catch (error) {
    console.error('Failed to save reports to localStorage:', error);
  }
};

const loadReportsFromStorage = () => {
  try {
    const stored = localStorage.getItem(STORAGE_KEY);
    return stored ? JSON.parse(stored) : {};
  } catch (error) {
    console.error('Failed to load reports from localStorage:', error);
    return {};
  }
};

// Dummy OTP API
const sendOTPToPatient = async (phone) => {
  await new Promise((res) => setTimeout(res, 500));
  return true;
};
const validateOTP = async (phone, otp) => {
  await new Promise((res) => setTimeout(res, 700));
  return otp === "123456";
};

// REPORT VIEWER MODAL COMPONENT
function ReportViewerModal({ report, onClose }) {
  if (!report) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-75">
      <div className="bg-white rounded-xl max-w-5xl w-full max-h-[90vh] m-4 flex flex-col">
        {/* Header */}
        <div className="flex items-center justify-between p-6 border-b bg-[#1E88E5] text-white rounded-t-xl">
          <h2 className="text-xl font-bold">Medical Report - {report.patientName}</h2>
          <button onClick={onClose} className="text-2xl hover:text-gray-200">×</button>
        </div>

        {/* Scrollable Content */}
        <div className="flex-1 overflow-y-auto p-6 space-y-6">
          {/* Doctor Information */}
          <div className="bg-[#F8F9FA] rounded-lg p-4">
            <h3 className="text-lg font-semibold text-[#1E88E5] mb-3">Doctor Information</h3>
            <div className="grid grid-cols-2 gap-4 text-sm">
              <div><span className="font-semibold text-[#666]">Doctor:</span> {report.doctorName}</div>
              <div><span className="font-semibold text-[#666]">License:</span> {report.licenseNumber}</div>
              <div><span className="font-semibold text-[#666]">Specialization:</span> {report.specialization}</div>
              <div><span className="font-semibold text-[#666]">Hospital:</span> {report.hospitalName}</div>
            </div>
          </div>

          {/* Visit Details */}
          <div className="bg-[#E3F2FD] rounded-lg p-4">
            <h3 className="text-lg font-semibold text-[#1E88E5] mb-3">Visit Information</h3>
            <div className="grid grid-cols-3 gap-4 text-sm">
              <div><span className="font-semibold text-[#666]">Date:</span> {report.dateOfVisit}</div>
              <div><span className="font-semibold text-[#666]">Time:</span> {report.timeOfVisit}</div>
              <div><span className="font-semibold text-[#666]">Visit Type:</span> {report.visitType}</div>
            </div>
          </div>

          {/* Clinical Assessment */}
          <div className="space-y-4">
            <h3 className="text-lg font-semibold text-[#1E88E5]">Clinical Assessment</h3>
            
            {report.chiefComplaint && (
              <div className="bg-[#FFF8E1] p-4 rounded-lg">
                <span className="font-semibold text-[#FF8F00]">Chief Complaint:</span>
                <p className="mt-1 text-[#333]">{report.chiefComplaint}</p>
              </div>
            )}

            {report.history && (
              <div className="bg-[#E8F5E8] p-4 rounded-lg">
                <span className="font-semibold text-[#2E7D32]">History of Present Illness:</span>
                <p className="mt-1 text-[#333]">{report.history}</p>
              </div>
            )}

            {report.diagnosis && (
              <div className="bg-[#E3F2FD] p-4 rounded-lg">
                <span className="font-semibold text-[#1E88E5]">Diagnosis:</span>
                <p className="mt-1 text-[#333]">{report.diagnosis}</p>
              </div>
            )}

            {report.treatment && (
              <div className="bg-[#FFF0F5] p-4 rounded-lg">
                <span className="font-semibold text-[#C2185B]">Treatment Plan:</span>
                <p className="mt-1 text-[#333]">{report.treatment}</p>
              </div>
            )}
          </div>

          {/* Vital Signs */}
          {(report.bloodPressure || report.heartRate || report.temperature || report.painScale) && (
            <div className="bg-[#F8F9FA] rounded-lg p-4">
              <h3 className="text-lg font-semibold text-[#1E88E5] mb-3">Vital Signs</h3>
              <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 text-sm">
                {report.bloodPressure && <div><span className="font-semibold text-[#666]">BP:</span> {report.bloodPressure}</div>}
                {report.heartRate && <div><span className="font-semibold text-[#666]">HR:</span> {report.heartRate} bpm</div>}
                {report.temperature && <div><span className="font-semibold text-[#666]">Temp:</span> {report.temperature}°C</div>}
                {report.painScale && <div><span className="font-semibold text-[#666]">Pain:</span> {report.painScale}/10</div>}
              </div>
            </div>
          )}

          {/* UPDATED PRESCRIPTION TABLE - NEW FORMAT */}
          {report.prescriptions && report.prescriptions.length > 0 && (
            <div className="bg-[#E8F5E8] rounded-lg p-4">
              <h3 className="text-lg font-semibold text-[#2E7D32] mb-3">Prescribed Medications</h3>
              <div className="border border-gray-300 rounded overflow-hidden">
                <div className="bg-gray-100 px-4 py-2 border-b border-gray-300">
                  <h4 className="font-bold text-[#333]">Medicines</h4>
                </div>
                <div className="bg-gray-50 border-b border-gray-300 grid grid-cols-12 gap-2 px-4 py-2 text-sm font-semibold">
                  <div className="col-span-4">Name</div>
                  <div className="col-span-5">Instructions</div>
                  <div className="col-span-3">Frequency</div>
                </div>
                {report.prescriptions.map((med, idx) => (
                  <div key={idx} className="border-b border-gray-200 grid grid-cols-12 gap-2 px-4 py-2 text-sm">
                    <div className="col-span-4 font-medium">{med.name}</div>
                    <div className="col-span-5">{med.instructions}</div>
                    <div className="col-span-3 text-center">
                      {med.morning} - {med.afternoon} - {med.night}
                      <br />
                      <span className="text-xs text-[#666]">Morning - Afternoon - Night</span>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          )}

          {/* Fallback for old medications format */}
          {report.medications && !report.prescriptions && (
            <div className="bg-[#E8F5E8] rounded-lg p-4">
              <h3 className="text-lg font-semibold text-[#2E7D32] mb-3">Prescribed Medications</h3>
              <p className="text-[#333]">{report.medications}</p>
            </div>
          )}

          {/* Uploaded Files */}
          {report.uploadedFiles && report.uploadedFiles.length > 0 && (
            <div className="bg-[#F3E5F5] rounded-lg p-4">
              <h3 className="text-lg font-semibold text-[#7B1FA2] mb-3">
                Attached Documents ({report.uploadedFiles.length})
              </h3>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
                {report.uploadedFiles.map((file, idx) => (
                  <div key={idx} className="bg-white p-3 rounded-lg flex items-center gap-3 border">
                    <div className="text-2xl">
                      {file.type?.includes('pdf') ? '📄' : 
                       file.type?.includes('image') ? '🖼️' : '📁'}
                    </div>
                    <div className="flex-1 min-w-0">
                      <div className="font-medium text-[#333] truncate">{file.name}</div>
                      <div className="text-xs text-[#666]">{file.size} • {file.category}</div>
                    </div>
                    {file.url && (
                      <button
                        onClick={() => window.open(file.url, '_blank')}
                        className="text-[#1E88E5] hover:text-[#1565C0] p-2 rounded"
                        title="View file"
                      >
                        👁️
                      </button>
                    )}
                  </div>
                ))}
              </div>
            </div>
          )}

          {/* Report Footer */}
          <div className="text-xs text-[#666] border-t pt-4 bg-[#F8F9FA] rounded p-4">
            <div className="grid grid-cols-1 md:grid-cols-3 gap-2">
              <div>Report ID: {report.reportId}</div>
              <div>Generated: {new Date(report.createdAt).toLocaleString()}</div>
              <div>Patient ID: {report.patientId}</div>
            </div>
          </div>
        </div>

        {/* Footer Buttons */}
        <div className="flex justify-end gap-3 p-6 border-t">
          <button
            onClick={onClose}
            className="bg-[#1E88E5] text-white px-6 py-2 rounded-lg hover:bg-[#1565C0] transition-colors"
          >
            Close Report
          </button>
        </div>
      </div>
    </div>
  );
}

// ADD REPORT LIST MODAL COMPONENT - NEW COMPONENT
function ReportListModal({ patientReports, patientName, onClose, onSelectReport }) {
  if (!patientReports || patientReports.length === 0) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-75">
      <div className="bg-white rounded-xl max-w-4xl w-full max-h-[90vh] m-4 flex flex-col">
        {/* Header */}
        <div className="flex items-center justify-between p-6 border-b bg-[#1E88E5] text-white rounded-t-xl">
          <h2 className="text-xl font-bold">Medical Reports - {patientName} ({patientReports.length} Reports)</h2>
          <button onClick={onClose} className="text-2xl hover:text-gray-200">×</button>
        </div>

        {/* Scrollable Content */}
        <div className="flex-1 overflow-y-auto p-6">
          <div className="space-y-4">
            {patientReports
              .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt)) // Most recent first
              .map((report, index) => (
              <div key={report.reportId} className="bg-[#F8F9FA] rounded-lg p-4 border hover:border-[#1E88E5] transition-colors">
                <div className="flex items-center justify-between mb-3">
                  <div className="flex items-center gap-3">
                    <div className="bg-[#1E88E5] text-white rounded-full w-8 h-8 flex items-center justify-center text-sm font-bold">
                      {index + 1}
                    </div>
                    <div>
                      <h3 className="font-semibold text-[#333]">Visit Report</h3>
                      <p className="text-xs text-[#666]">Report ID: {report.reportId}</p>
                    </div>
                  </div>
                  <div className="text-right">
                    <div className="text-sm font-semibold text-[#1E88E5]">
                      {new Date(report.createdAt).toLocaleDateString()}
                    </div>
                    <div className="text-xs text-[#666]">
                      {new Date(report.createdAt).toLocaleTimeString()}
                    </div>
                  </div>
                </div>

                <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mb-4">
                  <div>
                    <span className="font-semibold text-[#666] text-sm">Visit Type:</span>
                    <p className="text-[#333]">{report.visitType}</p>
                  </div>
                  <div>
                    <span className="font-semibold text-[#666] text-sm">Doctor:</span>
                    <p className="text-[#333]">{report.doctorName}</p>
                  </div>
                  <div>
                    <span className="font-semibold text-[#666] text-sm">Visit Date:</span>
                    <p className="text-[#333]">{report.dateOfVisit}</p>
                  </div>
                </div>

                {report.chiefComplaint && (
                  <div className="mb-3">
                    <span className="font-semibold text-[#666] text-sm">Chief Complaint:</span>
                    <p className="text-[#333] text-sm">{report.chiefComplaint}</p>
                  </div>
                )}

                {report.diagnosis && (
                  <div className="mb-3">
                    <span className="font-semibold text-[#666] text-sm">Diagnosis:</span>
                    <p className="text-[#333] text-sm">{report.diagnosis}</p>
                  </div>
                )}

                {report.uploadedFiles && report.uploadedFiles.length > 0 && (
                  <div className="mb-3">
                    <span className="font-semibold text-[#666] text-sm">Attachments:</span>
                    <p className="text-[#333] text-sm">{report.uploadedFiles.length} file(s) uploaded</p>
                  </div>
                )}

                <div className="flex justify-end">
                  <button
                    onClick={() => onSelectReport(report)}
                    className="bg-[#1E88E5] text-white px-4 py-2 rounded-lg hover:bg-[#1565C0] transition-colors text-sm"
                  >
                    View Full Report
                  </button>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Footer */}
        <div className="flex justify-end gap-3 p-6 border-t">
          <button
            onClick={onClose}
            className="bg-[#F5F5F5] text-[#666] px-6 py-2 rounded-lg hover:bg-[#E5E5E5] transition-colors"
          >
            Close
          </button>
        </div>
      </div>
    </div>
  );
}

function OTPModal({ phone, onClose, onVerified }) {
  const [otpValues, setOtpValues] = useState(["", "", "", "", "", ""]);
  const [isVerifying, setIsVerifying] = useState(false);
  const [otpError, setOtpError] = useState("");
  const [timeRemaining, setTimeRemaining] = useState(60);
  const [resendDisabled, setResendDisabled] = useState(true);

  useEffect(() => {
    sendOTPToPatient(phone);
    setTimeRemaining(60);
    setResendDisabled(true);
    // eslint-disable-next-line
  }, [phone]);

  useEffect(() => {
    if (timeRemaining > 0) {
      const timer = setTimeout(() => setTimeRemaining(timeRemaining - 1), 1000);
      return () => clearTimeout(timer);
    } else {
      setResendDisabled(false);
    }
  }, [timeRemaining]);

  const handleChange = (idx, val) => {
    if (!/^[0-9]?$/.test(val)) return;
    const newOtp = [...otpValues];
    newOtp[idx] = val;
    setOtpValues(newOtp);
    if (val && idx < 5) {
      document.getElementById(`otp-input-${idx + 1}`)?.focus();
    }
    setOtpError("");
  };

  const handlePaste = (e) => {
    const paste = e.clipboardData.getData("text").replace(/\D/g, "").slice(0, 6);
    if (paste.length === 6) {
      setOtpValues(paste.split(""));
      document.getElementById("otp-input-5")?.focus();
    }
  };

  const verifyOTP = async () => {
    const enteredOTP = otpValues.join("");
    if (enteredOTP.length === 6) {
      setIsVerifying(true);
      const isValid = await validateOTP(phone, enteredOTP);
      if (isValid) {
        onVerified();
      } else {
        setOtpError("Invalid OTP. Please try again.");
      }
      setIsVerifying(false);
    }
  };

  const resendOTP = () => {
    sendOTPToPatient(phone);
    setTimeRemaining(60);
    setResendDisabled(true);
    setOtpError("");
    setOtpValues(["", "", "", "", "", ""]);
    document.getElementById("otp-input-0")?.focus();
  };

  // Masked phone
  const maskedPhone = phone.replace(/^(\+91-?)?(\d{4})\d{4}(\d{4})$/, "+91-XXXX-XXXX-$3");

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-50">
      <div className="bg-white rounded-xl w-[90vw] max-w-[400px] shadow-lg">
        <div className="bg-[#1E88E5] rounded-t-xl px-6 py-4">
          <h2 className="text-white text-lg font-semibold">Patient Privacy Verification</h2>
        </div>
        <div className="px-6 py-6">
          <div className="mb-2 text-[#333] font-medium">OTP has been sent to patient's registered mobile number</div>
          <div className="mb-4 text-[#666] text-sm">OTP sent to <span className="font-mono">{maskedPhone}</span></div>
          <form
            className="flex gap-2 justify-center mb-2"
            onSubmit={e => { e.preventDefault(); verifyOTP(); }}
            autoComplete="off"
          >
            {otpValues.map((v, idx) => (
              <input
                key={idx}
                id={`otp-input-${idx}`}
                type="text"
                inputMode="numeric"
                pattern="[0-9]*"
                maxLength={1}
                className={`w-10 h-12 text-center text-xl border rounded focus:outline-none transition-all ${
                  v ? "border-[#1E88E5]" : "border-[#ccc]"
                }`}
                value={v}
                onChange={e => handleChange(idx, e.target.value)}
                onPaste={idx === 0 ? handlePaste : undefined}
                autoFocus={idx === 0}
                disabled={isVerifying}
              />
            ))}
          </form>
          {otpError && <div className="text-[#EF4444] text-sm mb-2">{otpError}</div>}
          <div className="flex gap-2 mt-4">
            <button
              className={`flex-1 bg-[#1E88E5] text-white font-semibold py-2 rounded disabled:opacity-60`}
              disabled={otpValues.join("").length !== 6 || isVerifying}
              onClick={verifyOTP}
              type="button"
            >
              {isVerifying ? "Verifying..." : "Verify OTP"}
            </button>
            <button
              className="flex-1 bg-[#F5F5F5] text-[#1E88E5] font-semibold py-2 rounded border border-[#1E88E5] disabled:opacity-60"
              disabled={resendDisabled}
              onClick={resendOTP}
              type="button"
            >
              Resend OTP
            </button>
          </div>
          <div className="flex justify-between items-center mt-3">
            <button
              className="text-[#666] px-3 py-1 rounded hover:bg-[#eee]"
              onClick={onClose}
              type="button"
            >
              Cancel
            </button>
            <span className="text-xs text-[#666]">
              Resend OTP in 0:{timeRemaining.toString().padStart(2, "0")}
            </span>
          </div>
        </div>
      </div>
    </div>
  );
}

// InfoField helper
function InfoField({ label, value }) {
  return (
    <div className="min-w-0">
      <div className="text-[#666] text-xs font-medium mb-1">{label}</div>
      <div className="text-[#333] font-medium text-sm leading-relaxed break-words">{value}</div>
    </div>
  );
}

// NEW PRESCRIPTION MANAGER COMPONENT
function PrescriptionManager({ prescriptions, setPrescriptions }) {
  const [newMedicine, setNewMedicine] = useState({
    name: '',
    instructions: '',
    morning: 0,
    afternoon: 0,
    night: 0
  });

  const addMedicine = () => {
    if (newMedicine.name.trim()) {
      setPrescriptions([...prescriptions, { ...newMedicine, id: Date.now() }]);
      setNewMedicine({ name: '', instructions: '', morning: 0, afternoon: 0, night: 0 });
    }
  };

  const removeMedicine = (id) => {
    setPrescriptions(prescriptions.filter(med => med.id !== id));
  };

  const updateMedicine = (id, field, value) => {
    setPrescriptions(prescriptions.map(med => 
      med.id === id ? { ...med, [field]: value } : med
    ));
  };

  return (
    <div className="mb-4">
      <label className="block text-xs text-[#666] font-semibold mb-3">Prescribed Medications</label>
      
      {/* Medicines Table */}
      {prescriptions.length > 0 && (
        <div className="border border-gray-300 rounded-lg mb-4 overflow-hidden">
          {/* Table Header */}
          <div className="bg-gray-100 border-b border-gray-300">
            <div className="px-4 py-2">
              <h3 className="font-bold text-[#333] text-lg">Medicines</h3>
            </div>
          </div>
          
          {/* Column Headers */}
          <div className="bg-gray-50 border-b border-gray-300 grid grid-cols-12 gap-2 px-4 py-2 text-sm font-semibold text-[#333]">
            <div className="col-span-4">Name</div>
            <div className="col-span-4">Instructions</div>
            <div className="col-span-3">Frequency</div>
            <div className="col-span-1">Action</div>
          </div>
          
          {/* Medicine Rows */}
          {prescriptions.map((med, index) => (
            <div key={med.id} className="border-b border-gray-200 grid grid-cols-12 gap-2 px-4 py-3 items-center">
              {/* Medicine Name */}
              <div className="col-span-4">
                <input
                  type="text"
                  value={med.name}
                  onChange={(e) => updateMedicine(med.id, 'name', e.target.value)}
                  className="w-full border border-gray-300 rounded px-2 py-1 text-sm"
                  placeholder="Medicine name"
                />
              </div>
              
              {/* Instructions */}
              <div className="col-span-4">
                <textarea
                  value={med.instructions}
                  onChange={(e) => updateMedicine(med.id, 'instructions', e.target.value)}
                  className="w-full border border-gray-300 rounded px-2 py-1 text-sm resize-none"
                  rows="2"
                  placeholder="Instructions for use"
                />
              </div>
              
              {/* Frequency */}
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
              
              {/* Remove Button */}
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
      
      {/* Add New Medicine Form */}
      <div className="bg-[#F8F9FA] border border-gray-300 rounded-lg p-4">
        <h4 className="text-sm font-semibold text-[#333] mb-3">Add New Medicine</h4>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-3">
          <div>
            <input
              type="text"
              value={newMedicine.name}
              onChange={(e) => setNewMedicine({...newMedicine, name: e.target.value})}
              className="w-full border border-gray-300 rounded px-3 py-2 text-sm"
              placeholder="Medicine name (e.g., Tab. Zerodol SP)"
            />
          </div>
          <div>
            <textarea
              value={newMedicine.instructions}
              onChange={(e) => setNewMedicine({...newMedicine, instructions: e.target.value})}
              className="w-full border border-gray-300 rounded px-3 py-2 text-sm resize-none"
              rows="2"
              placeholder="Instructions (e.g., 4 days • after meal)"
            />
          </div>
        </div>
        
        <div className="flex items-center gap-4 mb-3">
          <span className="text-sm text-[#666] font-medium">Frequency:</span>
          <div className="flex items-center gap-2">
            <div className="flex flex-col items-center">
              <input
                type="number"
                min="0"
                max="10"
                value={newMedicine.morning}
                onChange={(e) => setNewMedicine({...newMedicine, morning: parseInt(e.target.value) || 0})}
                className="w-16 h-8 border border-gray-300 rounded text-center text-sm"
              />
              <span className="text-xs text-[#666]">Morning</span>
            </div>
            <span>-</span>
            <div className="flex flex-col items-center">
              <input
                type="number"
                min="0"
                max="10"
                value={newMedicine.afternoon}
                onChange={(e) => setNewMedicine({...newMedicine, afternoon: parseInt(e.target.value) || 0})}
                className="w-16 h-8 border border-gray-300 rounded text-center text-sm"
              />
              <span className="text-xs text-[#666]">Afternoon</span>
            </div>
            <span>-</span>
            <div className="flex flex-col items-center">
              <input
                type="number"
                min="0"
                max="10"
                value={newMedicine.night}
                onChange={(e) => setNewMedicine({...newMedicine, night: parseInt(e.target.value) || 0})}
                className="w-16 h-8 border border-gray-300 rounded text-center text-sm"
              />
              <span className="text-xs text-[#666]">Night</span>
            </div>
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

// DOCTOR UPDATE FORM WITH PRESCRIPTION MANAGER
function DoctorUpdateForm({ patient, onClose }) {
  const [form, setForm] = useState({
    doctorName: "Dr. Priya Nair",
    licenseNumber: "KL/DOC/2020/12345",
    specialization: "General Medicine",
    hospitalName: "KERIS Medical Center Kochi",
    digitalSignature: "auto-generated",
    dateOfVisit: new Date().toISOString().slice(0, 10),
    timeOfVisit: new Date().toLocaleTimeString([], { hour: "2-digit", minute: "2-digit", hour12: false }),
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

  // NEW PRESCRIPTION STATE
  const [prescriptions, setPrescriptions] = useState([]);

  // FILE UPLOAD STATES
  const [uploadedFiles, setUploadedFiles] = useState([]);
  const [selectedCategory, setSelectedCategory] = useState("Lab Reports");
  const [isDragging, setIsDragging] = useState(false);
  const [uploadProgress, setUploadProgress] = useState({});
  const [previewFile, setPreviewFile] = useState(null);

  const handleChange = (e) => {
    const { name, value } = e.target;
    setForm((prev) => ({ ...prev, [name]: value }));
  };

  // FILE UPLOAD FUNCTIONS - KEEP ALL EXISTING FUNCTIONS
  const fileCategories = [
    { id: "lab-reports", label: "Lab Reports", icon: "🧪" },
    { id: "xrays-imaging", label: "X-rays/Imaging", icon: "🔬" },
    { id: "prescriptions", label: "Prescriptions", icon: "💊" },
    { id: "referrals", label: "Referrals", icon: "📋" },
    { id: "other", label: "Other", icon: "📄" }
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
        size: `${(file.size / 1024).toFixed(1)} KB`,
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
    return '📁';
  };

  // UPDATED SAVE REPORT FUNCTION TO INCLUDE PRESCRIPTIONS
  const handleSaveReport = () => {
    const reportData = {
      reportId: `RPT-${Date.now()}`,
      patientId: patient.id,
      patientName: patient.fullName,
      createdAt: new Date().toISOString(),
      ...form,
      prescriptions: prescriptions,  // NEW: Include prescriptions
      uploadedFiles: uploadedFiles
    };

    const existingReports = loadReportsFromStorage();
    
    if (!existingReports[patient.id]) {
      existingReports[patient.id] = [];
    }
    existingReports[patient.id].push(reportData);
    
    saveReportsToStorage(existingReports);
    
    alert('Patient report saved successfully!');
    console.log('Saved Report:', reportData);
    onClose();
  };

  return (
    <div className="bg-white rounded-xl shadow p-6 mt-6">
      <div className="font-bold text-lg mb-2 text-[#1E88E5]">Update Current Visit</div>
      
      {/* Existing form fields */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <InfoField label="Doctor's Full Name" value={form.doctorName} />
        <InfoField label="License Number" value={form.licenseNumber} />
        <InfoField label="Specialization" value={form.specialization} />
        <InfoField label="Hospital/Clinic" value={form.hospitalName} />
        <InfoField label="Digital Signature" value={form.digitalSignature} />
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

      {/* SOAP Assessment */}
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
          <label className="block text-xs text-[#666]">Pain Scale: {form.painScale}</label>
          <input type="range" min={1} max={10} name="painScale" value={form.painScale} onChange={handleChange} className="w-full" />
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

        {/* REPLACE OLD MEDICATIONS INPUT WITH NEW PRESCRIPTION MANAGER */}
        <PrescriptionManager prescriptions={prescriptions} setPrescriptions={setPrescriptions} />
      </div>

      {/* FILE UPLOAD SECTION - KEEP ALL EXISTING CODE */}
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

        {/* File Categories */}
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

        {/* Drag & Drop Zone */}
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

        {/* Uploaded Files List - KEEP ALL EXISTING */}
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

        {/* File Preview Modal - KEEP EXISTING */}
        {previewFile && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-75">
            <div className="bg-white rounded-xl max-w-4xl max-h-[90vh] w-full m-4 flex flex-col">
              <div className="flex items-center justify-between p-4 border-b">
                <h3 className="text-lg font-semibold text-[#333]">File Preview - {previewFile.name}</h3>
                <button
                  onClick={() => setPreviewFile(null)}
                  className="text-[#666] hover:text-[#333] text-2xl"
                >
                  ×
                </button>
              </div>
              <div className="flex-1 p-4 overflow-auto">
                {previewFile.type.includes('image') ? (
                  <img 
                    src={previewFile.url} 
                    alt={previewFile.name}
                    className="max-w-full max-h-full mx-auto"
                  />
                ) : previewFile.type.includes('pdf') ? (
                  <iframe
                    src={previewFile.url}
                    className="w-full h-96 border rounded"
                    title={previewFile.name}
                  />
                ) : (
                  <div className="text-center py-8">
                    <div className="text-4xl mb-4">{getFileIcon(previewFile.type)}</div>
                    <p className="text-[#666]">Preview not available for this file type</p>
                    <button
                      onClick={() => downloadFile(previewFile)}
                      className="mt-4 bg-[#1E88E5] text-white px-4 py-2 rounded-lg hover:bg-[#1565C0]"
                    >
                      Download to View
                    </button>
                  </div>
                )}
              </div>
            </div>
          </div>
        )}
      </div>

      {/* Save & Close Button */}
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
  );
}

export default function PatientDetails() {
  const location = useLocation();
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
      id: backendPatient.healthId, // Use healthId as display ID
      _id: backendPatient._id, // Keep original _id for API calls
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
      fileNames: backendPatient.fileUrls?.map(url => url.split('/').pop()) || [],
      createdAt: backendPatient.createdAt,
      updatedAt: backendPatient.updatedAt,
    };
  };

  // Fetch patients from backend
  const fetchPatients = async () => {
    try {
      setLoading(true);
      setError("");
      
      console.log("Fetching patients from backend...");
      
      const response = await axios.get("/patients");
      
      console.log("Backend response:", response.data);
      
      if (response.data && Array.isArray(response.data)) {
        const transformedPatients = response.data.map(transformPatientData);
        
        // Add new patient from registration if exists
        if (newPatient && !transformedPatients.find(p => p._id === newPatient._id)) {
          const transformedNewPatient = transformPatientData(newPatient);
          setPatients([transformedNewPatient, ...transformedPatients]);
          setSelectedPatient(transformedNewPatient);
        } else {
          setPatients(transformedPatients);
          setSelectedPatient(transformedPatients[0] || null);
        }
      } else {
        setPatients([]);
        setError("No patients found");
      }
    } catch (err) {
      console.error("Error fetching patients:", err);
      setError(
        err.response?.data?.message || 
        "Failed to fetch patients. Please check your connection."
      );
      
      // Fallback: if new patient exists, show it
      if (newPatient) {
        const transformedNewPatient = transformPatientData(newPatient);
        setPatients([transformedNewPatient]);
        setSelectedPatient(transformedNewPatient);
      }
    } finally {
      setLoading(false);
    }
  };

  // Load patients on component mount
  useEffect(() => {
    fetchPatients();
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
    fetchPatients();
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
                key={p._id || idx}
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

                {/* View Details Button */}
                <div className="flex items-center gap-2 mt-4">
                  <button
                    className="flex-1 bg-gradient-to-r from-[#1E88E5] to-[#1976D2] text-white font-semibold py-2 rounded-lg flex items-center justify-center gap-2 hover:from-[#1976D2] hover:to-[#1E88E5] transition"
                    onClick={e => { e.stopPropagation(); setSelectedPatient(p); }}
                  >
                    <svg width="20" height="20" fill="none">
                      <path d="M10 4a6 6 0 100 12A6 6 0 0010 4zm0 9a3 3 0 110-6 3 3 0 010 6z" stroke="#fff" strokeWidth="2"/>
                    </svg>
                    View Details
                  </button>
                  <button
                    className="p-2 border rounded-lg hover:bg-[#F5F5F5] transition"
                    title="Show QR Code"
                    onClick={e => e.stopPropagation()}
                  >
                    <svg width="20" height="20" fill="none">
                      <rect x="3" y="3" width="4" height="4" rx="1" stroke="#222" strokeWidth="2"/>
                      <rect x="13" y="3" width="4" height="4" rx="1" stroke="#222" strokeWidth="2"/>
                      <rect x="3" y="13" width="4" height="4" rx="1" stroke="#222" strokeWidth="2"/>
                      <rect x="13" y="13" width="4" height="4" rx="1" stroke="#222" strokeWidth="2"/>
                    </svg>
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

