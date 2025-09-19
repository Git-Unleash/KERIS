import React, { useState, useEffect } from "react";
import { useLocation, useNavigate } from "react-router-dom";
import axios from "axios";


// Configure axios base URL
const API_BASE_URL = "http://localhost:3000";
axios.defaults.baseURL = API_BASE_URL;


// Storage utilities
const STORAGE_KEY = 'keris_patient_reports';
const saveReportsToStorage = (reports) => localStorage.setItem(STORAGE_KEY, JSON.stringify(reports));
const loadReportsFromStorage = () => JSON.parse(localStorage.getItem(STORAGE_KEY) || '{}');


// Prescription Manager Component (unchanged)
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


// Main Update Visit Form Component
export default function UpdateVisitForm() {
  const location = useLocation();
  const navigate = useNavigate();
  const patient = location.state?.patient;


  // NEW STATE FOR DOCTOR LOADING
  const [doctorLoading, setDoctorLoading] = useState(true);
  const [doctorError, setDoctorError] = useState(null);
  const [doctorData, setDoctorData] = useState(null); // Store complete doctor data


  const [form, setForm] = useState({
    doctorName: "",
    licenseNumber: "",
    specialization: "",
    hospitalName: "",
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


  const [prescriptions, setPrescriptions] = useState([]);
  const [uploadedFiles, setUploadedFiles] = useState([]);
  const [selectedCategory, setSelectedCategory] = useState("Lab Reports");
  const [isDragging, setIsDragging] = useState(false);
  const [uploadProgress, setUploadProgress] = useState({});
  const [previewFile, setPreviewFile] = useState(null);
  const [isSaving, setIsSaving] = useState(false);


  // DOCTOR PROFILE FETCH FUNCTION
  const fetchDoctorProfile = async () => {
    try {
      setDoctorLoading(true);
      setDoctorError(null);
      
      // Get token from sessionStorage
      const token = sessionStorage.getItem('access_token');
      
      if (!token) {
        throw new Error('No access token found. Please log in again.');
      }


      const response = await fetch('http://localhost:3000/doctors/me', {
        method: 'GET',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${token}`
        }
      });


      if (!response.ok) {
        if (response.status === 401) {
          // Token expired or invalid
          sessionStorage.clear();
          navigate('/login');
          throw new Error('Session expired. Please log in again.');
        } else if (response.status === 403) {
          throw new Error('Access denied. Insufficient permissions.');
        } else {
          throw new Error(`Failed to fetch doctor profile: ${response.status}`);
        }
      }


      const fetchedDoctorData = await response.json();
      console.log('Doctor profile fetched successfully:', fetchedDoctorData);
      
      // Store complete doctor data
      setDoctorData(fetchedDoctorData);
      
      // Update form with doctor information
      setForm(prev => ({
        ...prev,
        doctorName: fetchedDoctorData.fullName || "",
        licenseNumber: fetchedDoctorData.licenseNumber || "",
        specialization: fetchedDoctorData.specialization || "",
        hospitalName: fetchedDoctorData.hospitalClinic || ""
      }));


      // Also store in localStorage for backup
      const doctorProfile = {
        fullName: fetchedDoctorData.fullName || "",
        licenseNumber: fetchedDoctorData.licenseNumber || "",
        specialization: fetchedDoctorData.specialization || "",
        hospital: fetchedDoctorData.hospitalClinic || ""
      };
      localStorage.setItem("doctorProfile", JSON.stringify(doctorProfile));
      
    } catch (error) {
      console.error('Error fetching doctor profile:', error);
      setDoctorError(error.message);
      
      // Fallback to localStorage if API fails
      const localDoctorProfile = JSON.parse(localStorage.getItem("doctorProfile")) || {};
      setForm(prev => ({
        ...prev,
        doctorName: localDoctorProfile.fullName || "",
        licenseNumber: localDoctorProfile.licenseNumber || "",
        specialization: localDoctorProfile.specialization || "",
        hospitalName: localDoctorProfile.hospital || ""
      }));
    } finally {
      setDoctorLoading(false);
    }
  };


  // MODIFIED useEffect TO FETCH DOCTOR PROFILE
  useEffect(() => {
    if (!patient) {
      navigate('/doctor/patient-details');
      return;
    }


    // Fetch doctor profile when component mounts
    fetchDoctorProfile();
  }, [patient, navigate]);


  const handleChange = (e) => {
    const { name, value } = e.target;
    setForm(prev => ({ ...prev, [name]: value }));
  };


  // FILE UPLOAD FUNCTIONALITY (unchanged)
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


  // UPDATED Save report to backend - CHANGED NAVIGATION
  const handleSaveReport = async () => {
    try {
      setIsSaving(true);


      // Get token from sessionStorage
      const token = sessionStorage.getItem('access_token');
      
      if (!token) {
        alert('Please log in again.');
        navigate('/login');
        return;
      }


      // Prepare visit data exactly as your backend expects
      const visitData = {
        patientId: patient._id,
        patientName: patient.fullName,
        doctor: {
          doctorId: doctorData._id,
          fullName: form.doctorName,
          licenseNumber: form.licenseNumber,
          specialization: form.specialization,
          hospital: form.hospitalName,
          district: doctorData.district
        },
        visitDate: form.dateOfVisit,
        visitTime: form.timeOfVisit,
        visitType: form.visitType,
        soap: {
          chiefComplaint: form.chiefComplaint,
          historyOfPresentIllness: form.history,
          painScale: `${form.painScale}/10`,
          reviewOfSystems: form.reviewOfSystems
        },
        vitals: {
          bloodPressure: form.bloodPressure,
          heartRate: parseInt(form.heartRate) || 0,
          temperature: form.temperature,
          respiratoryRate: parseInt(form.respiratoryRate) || 0,
          oxygenSaturation: parseInt(form.oxygenSaturation) || 0,
          weight: form.weight
        },
        diagnosis: form.diagnosis,
        treatmentPlan: form.treatment,
        medications: prescriptions.map(med => ({
          name: med.name,
          instructions: med.instructions,
          frequency: {
            morning: med.morning,
            afternoon: med.afternoon,
            night: med.night
          }
        })),
        documents: uploadedFiles.map(file => ({
          fileId: file.id,
          category: file.category,
          fileName: file.name,
          originalName: file.name,
          fileSize: file.size,
          mimeType: file.type,
          url: `/files/${patient._id}_${file.id}_${file.name}`
        }))
      };


      console.log('Sending visit data:', visitData); // Debug log


      // Send as JSON request (no file upload for now)
      const response = await axios.post('/visits', visitData, {
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${token}`
        }
      });


      console.log("Visit saved to backend:", response.data);


      // Store in localStorage as backup
      const existingReports = loadReportsFromStorage();
      if (!existingReports[patient._id]) {
        existingReports[patient._id] = [];
      }
      existingReports[patient._id].push(response.data);
      saveReportsToStorage(existingReports);


      alert("Patient visit saved successfully!");
      // CHANGED: Navigate to patient list instead of patient details
      navigate('/doctor/patient-details');


    } catch (error) {
      console.error("Failed to save visit:", error);
      
      // Log the actual error response for debugging
      if (error.response) {
        console.error("Error response:", error.response);
        console.error("Error data:", error.response.data);
        console.error("Error status:", error.response.status);
      }
      
      if (error.response?.status === 401) {
        alert('Session expired. Please log in again.');
        navigate('/login');
        return;
      }


      if (error.response?.status === 400) {
        alert(`Validation error: ${error.response?.data?.message || 'Invalid data format'}`);
        return;
      }
      
      // Store locally as fallback
      const fallbackData = {
        _id: `local_${Date.now()}`,
        patientId: patient._id,
        patientName: patient.fullName,
        visitDate: form.dateOfVisit,
        visitTime: form.timeOfVisit,
        doctor: {
          fullName: form.doctorName
        },
        soap: {
          chiefComplaint: form.chiefComplaint
        },
        diagnosis: form.diagnosis,
        createdAt: new Date().toISOString()
      };


      const existingReports = loadReportsFromStorage();
      if (!existingReports[patient._id]) {
        existingReports[patient._id] = [];
      }
      existingReports[patient._id].push(fallbackData);
      saveReportsToStorage(existingReports);


      alert("Failed to save to server. Visit saved locally.");
      // CHANGED: Navigate to patient list instead of patient details
      navigate('/doctor/patient-details');
    } finally {
      setIsSaving(false);
    }
  };



  const handleCancel = () => {
    // CHANGED: Navigate to patient list instead of patient details
    navigate('/doctor/patient-details');
  };


  if (!patient) return <div>Loading...</div>;


  // LOADING STATE FOR DOCTOR PROFILE
  if (doctorLoading) {
    return (
      <div className="min-h-screen bg-[#F5F5F5] flex items-center justify-center">
        <div className="bg-white rounded-xl shadow-lg p-8 text-center">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-[#1E88E5] mx-auto mb-4"></div>
          <p className="text-[#666] text-lg">Loading doctor information...</p>
        </div>
      </div>
    );
  }


  return (
    <div className="min-h-screen bg-[#F5F5F5] py-8 px-4">
      <div className="max-w-4xl mx-auto">
        {/* Header */}
        <div className="flex items-center gap-4 mb-6">
          <button 
            onClick={handleCancel}
            className="flex items-center gap-2 text-[#1E88E5] hover:text-[#1565C0] font-semibold"
          >
            <svg width="20" height="20" fill="none"><path d="M19 12H5M12 19l-7-7 7-7" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/></svg>
            Back to Patient List
          </button>
        </div>


        <div className="bg-white rounded-xl shadow-lg p-6">
          <div className="border-b border-gray-200 pb-4 mb-6">
            <div className="font-bold text-2xl mb-2 text-[#1E88E5]">Update Visit - {patient.fullName}</div>
            <div className="text-[#666] text-sm">Health ID: {patient.healthId} • Patient ID: {patient._id}</div>
            
            {/* ERROR MESSAGE IF DOCTOR FETCH FAILED */}
            {doctorError && (
              <div className="mt-2 p-3 bg-yellow-50 border border-yellow-200 rounded-lg flex items-center gap-2">
                <svg width="20" height="20" fill="none" className="text-yellow-600">
                  <path d="M10 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L11.732 4c-.77-1.333-2.694-1.333-3.464 0L1.34 16c-.77 1.333.192 3 1.732 3z" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                </svg>
                <span className="text-yellow-800 text-sm">
                  Warning: Could not fetch latest doctor profile. Using cached data. ({doctorError})
                </span>
              </div>
            )}
          </div>
          
          {/* Doctor Information */}
          <div className="mb-6">
            <h3 className="text-[#1E88E5] font-semibold text-lg mb-4 flex items-center gap-2">
              <svg width="20" height="20" fill="none" className="text-[#1E88E5]">
                <circle cx="10" cy="7" r="4" stroke="currentColor" strokeWidth="2"/>
                <path d="M3 21v-2a4 4 0 0 1 4-4h6a4 4 0 0 1 4 4v2" stroke="currentColor" strokeWidth="2"/>
              </svg>
              Doctor Information
              {!doctorError && (
                <span className="text-green-600 text-sm flex items-center gap-1">
                  <svg width="16" height="16" fill="none">
                    <path d="M20 6L9 17l-5-5" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                  </svg>
                  Auto-populated
                </span>
              )}
            </h3>
            
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-xs text-[#666] font-medium mb-1">Doctor's Full Name</label>
                <input 
                  name="doctorName" 
                  value={form.doctorName} 
                  onChange={handleChange} 
                  className="w-full border rounded px-3 py-2"
                  placeholder="Enter doctor's full name"
                />
              </div>
              <div>
                <label className="block text-xs text-[#666] font-medium mb-1">License Number</label>
                <input 
                  name="licenseNumber" 
                  value={form.licenseNumber} 
                  onChange={handleChange} 
                  className="w-full border rounded px-3 py-2"
                  placeholder="Enter license number"
                />
              </div>
              <div>
                <label className="block text-xs text-[#666] font-medium mb-1">Specialization</label>
                <input 
                  name="specialization" 
                  value={form.specialization} 
                  onChange={handleChange} 
                  className="w-full border rounded px-3 py-2"
                  placeholder="Enter specialization"
                />
              </div>
              <div>
                <label className="block text-xs text-[#666] font-medium mb-1">Hospital/Clinic</label>
                <input 
                  name="hospitalName" 
                  value={form.hospitalName} 
                  onChange={handleChange} 
                  className="w-full border rounded px-3 py-2"
                  placeholder="Enter hospital/clinic name"
                />
              </div>
              <div>
                <label className="block text-xs text-[#666] font-medium mb-1">Date of Visit</label>
                <input name="dateOfVisit" type="date" value={form.dateOfVisit} onChange={handleChange} className="w-full border rounded px-3 py-2" />
              </div>
              <div>
                <label className="block text-xs text-[#666] font-medium mb-1">Time of Visit</label>
                <input name="timeOfVisit" type="time" value={form.timeOfVisit} onChange={handleChange} className="w-full border rounded px-3 py-2" />
              </div>
              <div>
                <label className="block text-xs text-[#666] font-medium mb-1">Visit Type</label>
                <select name="visitType" value={form.visitType} onChange={handleChange} className="w-full border rounded px-3 py-2">
                  <option>Follow-up</option>
                  <option>Routine checkup</option>
                  <option>Emergency</option>
                  <option>New patient</option>
                </select>
              </div>
            </div>
          </div>


          {/* SOAP Assessment */}
          <div className="mb-6">
            <div className="text-[#1E88E5] font-semibold text-lg mb-4">SOAP Assessment</div>
            
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-4">
              <div>
                <label className="block text-xs text-[#666] font-medium mb-1">Chief Complaint</label>
                <textarea name="chiefComplaint" value={form.chiefComplaint} onChange={handleChange} className="w-full border rounded px-3 py-2" rows="3" />
              </div>
              <div>
                <label className="block text-xs text-[#666] font-medium mb-1">History of Present Illness</label>
                <textarea name="history" value={form.history} onChange={handleChange} className="w-full border rounded px-3 py-2" rows="3" />
              </div>
            </div>
            
            <div className="mb-4">
              <label className="block text-xs text-[#666] font-medium mb-1">Pain Scale ({form.painScale}/10)</label>
              <input type="range" min="1" max="10" name="painScale" value={form.painScale} onChange={handleChange} className="w-full" />
            </div>
            
            <div className="mb-4">
              <label className="block text-xs text-[#666] font-medium mb-1">Review of Systems</label>
              <input name="reviewOfSystems" value={form.reviewOfSystems} onChange={handleChange} className="w-full border rounded px-3 py-2" />
            </div>
            
            {/* Vital Signs */}
            <div className="text-[#1E88E5] font-semibold mb-3">Vital Signs</div>
            <div className="grid grid-cols-2 md:grid-cols-3 gap-4 mb-4">
              <input name="bloodPressure" value={form.bloodPressure} onChange={handleChange} placeholder="Blood Pressure" className="border rounded px-3 py-2" />
              <input name="heartRate" value={form.heartRate} onChange={handleChange} placeholder="Heart Rate" className="border rounded px-3 py-2" />
              <input name="temperature" value={form.temperature} onChange={handleChange} placeholder="Temperature" className="border rounded px-3 py-2" />
              <input name="respiratoryRate" value={form.respiratoryRate} onChange={handleChange} placeholder="Respiratory Rate" className="border rounded px-3 py-2" />
              <input name="oxygenSaturation" value={form.oxygenSaturation} onChange={handleChange} placeholder="Oxygen Saturation" className="border rounded px-3 py-2" />
              <input name="weight" value={form.weight} onChange={handleChange} placeholder="Weight" className="border rounded px-3 py-2" />
            </div>
            
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-4">
              <div>
                <label className="block text-xs text-[#666] font-medium mb-1">Diagnosis</label>
                <textarea name="diagnosis" value={form.diagnosis} onChange={handleChange} className="w-full border rounded px-3 py-2" rows="3" />
              </div>
              <div>
                <label className="block text-xs text-[#666] font-medium mb-1">Treatment Plan</label>
                <textarea name="treatment" value={form.treatment} onChange={handleChange} className="w-full border rounded px-3 py-2" rows="3" />
              </div>
            </div>
          </div>


          {/* Prescriptions */}
          <PrescriptionManager prescriptions={prescriptions} setPrescriptions={setPrescriptions} />


          {/* FILE UPLOAD SECTION - Keep existing UI but will be handled in save */}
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


          {/* Action Buttons */}
          <div className="flex justify-end gap-3 mt-6 pt-4 border-t">
            <button
              type="button"
              className="bg-[#F5F5F5] text-[#666] px-6 py-2 rounded-lg hover:bg-[#E5E5E5] transition-colors"
              onClick={handleCancel}
              disabled={isSaving}
            >
              Cancel
            </button>
            <button
              type="button"
              className="bg-[#1E88E5] text-white px-6 py-2 rounded-lg hover:bg-[#1565C0] transition-colors disabled:opacity-50"
              onClick={handleSaveReport}
              disabled={isSaving}
            >
              {isSaving ? "Saving..." : "Save Visit"}
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
