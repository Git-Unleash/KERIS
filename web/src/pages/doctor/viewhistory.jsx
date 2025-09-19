import React, { useState, useEffect } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import axios from 'axios';

const API_BASE_URL = "http://localhost:3000";
axios.defaults.baseURL = API_BASE_URL;

export default function PatientHistory() {
  const location = useLocation();
  const navigate = useNavigate();
  const patient = location.state?.patient;

  const [visits, setVisits] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [expandedVisit, setExpandedVisit] = useState(null);

  useEffect(() => {
    if (!patient) {
      navigate('/doctor/patient-details');
      return;
    }
    fetchPatientHistory();
  }, [patient, navigate]);

  const fetchPatientHistory = async () => {
    try {
      setLoading(true);
      setError(null);

      const token = sessionStorage.getItem('access_token');
      if (!token) {
        navigate('/login');
        return;
      }

      const response = await axios.get(`/visits/patient/${patient._id}`, {
        headers: {
          'Authorization': `Bearer ${token}`
        }
      });

      // Sort visits by date (newest first)
      const sortedVisits = response.data.sort((a, b) => 
        new Date(b.createdAt) - new Date(a.createdAt)
      );

      setVisits(sortedVisits);
    } catch (err) {
      console.error('Error fetching patient history:', err);
      setError('Failed to load patient history');
    } finally {
      setLoading(false);
    }
  };

  const formatDate = (dateString) => {
    const date = new Date(dateString);
    return date.toLocaleDateString('en-GB', {
      day: '2-digit',
      month: 'short',
      year: 'numeric'
    });
  };

  const formatTime = (timeString) => {
    if (!timeString) return '';
    return timeString;
  };

  const getFileIcon = (mimeType) => {
    if (mimeType.includes('pdf')) return '📄';
    if (mimeType.includes('image')) return '🖼️';
    if (mimeType.includes('document')) return '📝';
    return '📎';
  };

  const getVisitTypeColor = (type) => {
    switch (type) {
      case 'Emergency': return 'bg-red-100 text-red-800 border-red-200';
      case 'Follow-up': return 'bg-blue-100 text-blue-800 border-blue-200';
      case 'Routine checkup': return 'bg-green-100 text-green-800 border-green-200';
      case 'New patient': return 'bg-purple-100 text-purple-800 border-purple-200';
      default: return 'bg-gray-100 text-gray-800 border-gray-200';
    }
  };

  const handleDownloadFile = (fileUrl, fileName) => {
    const link = document.createElement('a');
    link.href = `${API_BASE_URL}${fileUrl}`;
    link.download = fileName;
    link.target = '_blank';
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  if (!patient) {
    return <div>Loading...</div>;
  }

  if (loading) {
    return (
      <div className="min-h-screen bg-[#F5F5F5] flex items-center justify-center">
        <div className="bg-white rounded-xl shadow-lg p-8 text-center">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-[#1E88E5] mx-auto mb-4"></div>
          <p className="text-[#666] text-lg">Loading medical history...</p>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-[#F5F5F5] py-8 px-4">
      <div className="max-w-6xl mx-auto">
        {/* Header */}
        <div className="flex items-center gap-4 mb-6">
          <button 
            onClick={() => navigate('/doctor/patient-details')}
            className="flex items-center gap-2 text-[#1E88E5] hover:text-[#1565C0] font-semibold"
          >
            <svg width="20" height="20" fill="none" viewBox="0 0 24 24">
              <path d="M19 12H5M12 19l-7-7 7-7" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
            </svg>
            Back to Patient List
          </button>
        </div>

        {/* Patient Info Header */}
        <div className="bg-white rounded-xl shadow-lg p-6 mb-6">
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-4">
              <div className="bg-[#1E88E5] rounded-full w-16 h-16 flex items-center justify-center text-2xl font-bold text-white">
                {patient.fullName?.[0]?.toUpperCase() || "P"}
              </div>
              <div>
                <h1 className="text-3xl font-bold text-[#1E88E5]">{patient.fullName}</h1>
                <div className="flex items-center gap-4 text-[#666] mt-1">
                  <span>Health ID: {patient.id}</span>
                  <span>•</span>
                  <span>Age: {patient.age}</span>
                  <span>•</span>
                  <span>{patient.gender}</span>
                  <span>•</span>
                  <span>{patient.bloodGroup}</span>
                </div>
              </div>
            </div>
            <div className="text-right">
              <div className="text-[#666] text-sm">Total Visits</div>
              <div className="text-3xl font-bold text-[#1E88E5]">{visits.length}</div>
            </div>
          </div>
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
          </div>
        )}

        {/* Medical History Timeline */}
        <div className="space-y-6">
          <h2 className="text-2xl font-bold text-[#333] mb-4">Medical History</h2>
          
          {visits.length === 0 ? (
            <div className="bg-white rounded-xl shadow p-8 text-center">
              <svg width="64" height="64" fill="none" className="mx-auto mb-4 text-[#ccc]">
                <path d="M32 2a30 30 0 100 60A30 30 0 0032 2zm0 54a24 24 0 110-48 24 24 0 010 48z" fill="currentColor"/>
                <path d="M32 18v12M32 42v6" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
              </svg>
              <h3 className="text-lg font-semibold text-[#666] mb-2">No visit history found</h3>
              <p className="text-[#666]">This patient has no recorded visits yet.</p>
            </div>
          ) : (
            visits.map((visit, index) => (
              <div key={visit._id} className="bg-white rounded-xl shadow-lg border-l-4 border-[#1E88E5] overflow-hidden">
                {/* Visit Header */}
                <div className="p-6 border-b border-gray-100">
                  <div className="flex items-center justify-between">
                    <div className="flex items-center gap-4">
                      <div className="bg-[#E3F2FD] rounded-full w-12 h-12 flex items-center justify-center font-bold text-[#1E88E5]">
                        {index + 1}
                      </div>
                      <div>
                        <h3 className="text-xl font-bold text-[#333]">
                          Visit on {formatDate(visit.visitDate)}
                        </h3>
                        <div className="flex items-center gap-4 text-[#666] mt-1">
                          <span>Time: {formatTime(visit.visitTime)}</span>
                          <span className={`px-3 py-1 rounded-full text-xs font-semibold border ${getVisitTypeColor(visit.visitType)}`}>
                            {visit.visitType}
                          </span>
                        </div>
                      </div>
                    </div>
                    <button
                      onClick={() => setExpandedVisit(expandedVisit === visit._id ? null : visit._id)}
                      className="flex items-center gap-2 px-4 py-2 bg-[#1E88E5] text-white rounded-lg hover:bg-[#1565C0] transition"
                    >
                      {expandedVisit === visit._id ? 'Collapse' : 'Expand'} Details
                      <svg width="16" height="16" fill="none" className={`transform transition-transform ${expandedVisit === visit._id ? 'rotate-180' : ''}`}>
                        <path d="M4 6l4 4 4-4" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                      </svg>
                    </button>
                  </div>
                </div>

                {/* Doctor Information */}
                <div className="p-6 bg-gray-50 border-b border-gray-100">
                  <h4 className="font-semibold text-[#333] mb-2 flex items-center gap-2">
                    <svg width="20" height="20" fill="none" viewBox="0 0 24 24">
                      <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2" stroke="currentColor" strokeWidth="2"/>
                      <circle cx="12" cy="7" r="4" stroke="currentColor" strokeWidth="2"/>
                    </svg>
                    Consulting Doctor
                  </h4>
                  <div className="grid grid-cols-1 md:grid-cols-3 gap-4 text-sm">
                    <div><strong>Name:</strong> {visit.doctor.fullName}</div>
                    <div><strong>Specialization:</strong> {visit.doctor.specialization}</div>
                    <div><strong>Hospital:</strong> {visit.doctor.hospital}</div>
                  </div>
                </div>

                {/* Quick Summary */}
                <div className="p-6">
                  <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                      <h4 className="font-semibold text-[#333] mb-2">Chief Complaint</h4>
                      <p className="text-[#666] bg-[#F8F9FA] p-3 rounded-lg">{visit.soap.chiefComplaint}</p>
                    </div>
                    <div>
                      <h4 className="font-semibold text-[#333] mb-2">Diagnosis</h4>
                      <p className="text-[#666] bg-[#F8F9FA] p-3 rounded-lg">{visit.diagnosis}</p>
                    </div>
                  </div>
                </div>

                {/* Expanded Details */}
                {expandedVisit === visit._id && (
                  <div className="border-t border-gray-100">
                    {/* SOAP Assessment */}
                    <div className="p-6 border-b border-gray-100">
                      <h4 className="font-semibold text-[#1E88E5] mb-4 text-lg">SOAP Assessment</h4>
                      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                        <div>
                          <h5 className="font-semibold text-[#333] mb-2">History of Present Illness</h5>
                          <p className="text-[#666] bg-[#F8F9FA] p-3 rounded-lg">{visit.soap.historyOfPresentIllness}</p>
                        </div>
                        <div>
                          <h5 className="font-semibold text-[#333] mb-2">Review of Systems</h5>
                          <p className="text-[#666] bg-[#F8F9FA] p-3 rounded-lg">{visit.soap.reviewOfSystems}</p>
                        </div>
                      </div>
                      <div className="mt-4">
                        <h5 className="font-semibold text-[#333] mb-2">Pain Scale</h5>
                        <div className="flex items-center gap-2">
                          <span className="bg-red-100 text-red-800 px-3 py-1 rounded-full font-semibold">
                            {visit.soap.painScale}
                          </span>
                        </div>
                      </div>
                    </div>

                    {/* Vital Signs */}
                    <div className="p-6 border-b border-gray-100">
                      <h4 className="font-semibold text-[#1E88E5] mb-4 text-lg">Vital Signs</h4>
                      <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-6 gap-4">
                        <div className="bg-[#F8F9FA] p-3 rounded-lg text-center">
                          <div className="text-sm text-[#666]">Blood Pressure</div>
                          <div className="font-semibold text-[#333]">{visit.vitals.bloodPressure || 'N/A'}</div>
                        </div>
                        <div className="bg-[#F8F9FA] p-3 rounded-lg text-center">
                          <div className="text-sm text-[#666]">Heart Rate</div>
                          <div className="font-semibold text-[#333]">{visit.vitals.heartRate || 'N/A'}</div>
                        </div>
                        <div className="bg-[#F8F9FA] p-3 rounded-lg text-center">
                          <div className="text-sm text-[#666]">Temperature</div>
                          <div className="font-semibold text-[#333]">{visit.vitals.temperature || 'N/A'}</div>
                        </div>
                        <div className="bg-[#F8F9FA] p-3 rounded-lg text-center">
                          <div className="text-sm text-[#666]">Respiratory Rate</div>
                          <div className="font-semibold text-[#333]">{visit.vitals.respiratoryRate || 'N/A'}</div>
                        </div>
                        <div className="bg-[#F8F9FA] p-3 rounded-lg text-center">
                          <div className="text-sm text-[#666]">O₂ Saturation</div>
                          <div className="font-semibold text-[#333]">{visit.vitals.oxygenSaturation || 'N/A'}</div>
                        </div>
                        <div className="bg-[#F8F9FA] p-3 rounded-lg text-center">
                          <div className="text-sm text-[#666]">Weight</div>
                          <div className="font-semibold text-[#333]">{visit.vitals.weight || 'N/A'}</div>
                        </div>
                      </div>
                    </div>

                    {/* Treatment Plan */}
                    <div className="p-6 border-b border-gray-100">
                      <h4 className="font-semibold text-[#1E88E5] mb-4 text-lg">Treatment Plan</h4>
                      <p className="text-[#666] bg-[#F8F9FA] p-4 rounded-lg">{visit.treatmentPlan}</p>
                    </div>

                    {/* Medications */}
                    {visit.medications && visit.medications.length > 0 && (
                      <div className="p-6 border-b border-gray-100">
                        <h4 className="font-semibold text-[#1E88E5] mb-4 text-lg">Prescribed Medications</h4>
                        <div className="space-y-4">
                          {visit.medications.map((med, medIndex) => (
                            <div key={med._id || medIndex} className="bg-[#F8F9FA] p-4 rounded-lg">
                              <div className="flex items-start justify-between">
                                <div className="flex-1">
                                  <h5 className="font-semibold text-[#333] text-lg">{med.name}</h5>
                                  <p className="text-[#666] mt-1">{med.instructions}</p>
                                </div>
                                <div className="ml-4">
                                  <div className="text-sm text-[#666] mb-1">Daily Frequency</div>
                                  <div className="flex items-center gap-2">
                                    <span className="bg-yellow-100 text-yellow-800 px-2 py-1 rounded text-xs">
                                      Morning: {med.frequency.morning}
                                    </span>
                                    <span className="bg-orange-100 text-orange-800 px-2 py-1 rounded text-xs">
                                      Afternoon: {med.frequency.afternoon}
                                    </span>
                                    <span className="bg-purple-100 text-purple-800 px-2 py-1 rounded text-xs">
                                      Night: {med.frequency.night}
                                    </span>
                                  </div>
                                </div>
                              </div>
                            </div>
                          ))}
                        </div>
                      </div>
                    )}

                    {/* Documents */}
                    {visit.documents && visit.documents.length > 0 && (
                      <div className="p-6">
                        <h4 className="font-semibold text-[#1E88E5] mb-4 text-lg">Medical Documents</h4>
                        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
                          {visit.documents.map((doc, docIndex) => (
                            <div key={doc._id || docIndex} className="bg-[#F8F9FA] p-4 rounded-lg border border-gray-200">
                              <div className="flex items-center gap-3">
                                <div className="text-2xl">{getFileIcon(doc.mimeType)}</div>
                                <div className="flex-1 min-w-0">
                                  <div className="font-medium text-[#333] truncate">{doc.fileName}</div>
                                  <div className="text-xs text-[#666] flex items-center gap-2 mt-1">
                                    <span className="bg-[#1E88E5] text-white px-2 py-1 rounded text-xs">
                                      {doc.category}
                                    </span>
                                    <span>{doc.fileSize}</span>
                                  </div>
                                </div>
                                <button
                                  onClick={() => handleDownloadFile(doc.url, doc.fileName)}
                                  className="p-2 text-[#1E88E5] hover:bg-[#E3F2FD] rounded-lg transition-colors"
                                  title="Download file"
                                >
                                  <svg width="18" height="18" fill="none" viewBox="0 0 24 24">
                                    <path d="M21 15v4a2 2 0 01-2 2H5a2 2 0 01-2-2v-4M7 10l5 5 5-5M12 15V3" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                                  </svg>
                                </button>
                              </div>
                            </div>
                          ))}
                        </div>
                      </div>
                    )}
                  </div>
                )}
              </div>
            ))
          )}
        </div>

        {/* Summary Statistics */}
        {visits.length > 0 && (
          <div className="mt-8 bg-white rounded-xl shadow-lg p-6">
            <h3 className="text-xl font-bold text-[#333] mb-4">Visit Summary</h3>
            <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
              <div className="text-center p-4 bg-[#E3F2FD] rounded-lg">
                <div className="text-2xl font-bold text-[#1E88E5]">{visits.length}</div>
                <div className="text-sm text-[#666]">Total Visits</div>
              </div>
              <div className="text-center p-4 bg-[#E8F5E8] rounded-lg">
                <div className="text-2xl font-bold text-[#10B981]">
                  {visits.filter(v => v.visitType === 'Routine checkup').length}
                </div>
                <div className="text-sm text-[#666]">Routine Checkups</div>
              </div>
              <div className="text-center p-4 bg-[#FFF3E0] rounded-lg">
                <div className="text-2xl font-bold text-[#FF9800]">
                  {visits.filter(v => v.visitType === 'Follow-up').length}
                </div>
                <div className="text-sm text-[#666]">Follow-ups</div>
              </div>
              <div className="text-center p-4 bg-[#FFEBEE] rounded-lg">
                <div className="text-2xl font-bold text-[#F44336]">
                  {visits.filter(v => v.visitType === 'Emergency').length}
                </div>
                <div className="text-sm text-[#666]">Emergency Visits</div>
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
