import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";

export default function Verify() {
  const navigate = useNavigate();
  const [selectedFilter, setSelectedFilter] = useState("all");
  const [searchTerm, setSearchTerm] = useState("");
  const [showVerificationModal, setShowVerificationModal] = useState(false);
  const [selectedAmbassador, setSelectedAmbassador] = useState(null);
  
  // Form states for verification details
  const [verificationData, setVerificationData] = useState({
    peopleReached: "",
    actualAttendees: "",
    callsMade: "",
    successfulContacts: "",
    recoveredPatients: "",
    verifiedEvidence: []
  });

  // Mock data for task verification
  const [ambassadorTasks, setAmbassadorTasks] = useState([
    {
      id: "AMB-001",
      name: "Rajesh Kumar",
      phone: "+91-9876543210",
      district: "Kollam",
      taskType: "camp",
      taskId: "CAMP-001",
      taskName: "Kollam Health Camp",
      taskDescription: "Promote health camp and bring people for checkups",
      completedDate: "2025-09-19",
      submittedEvidence: ["Photo of camp promotion", "List of people contacted", "WhatsApp messages"],
      verificationStatus: "pending",
      submissionDate: "2025-09-19",
      priority: "high"
    },
    {
      id: "AMB-002",
      name: "Priya Nair", 
      phone: "+91-9876543211",
      district: "Thiruvananthapuram",
      taskType: "disease",
      taskId: "TASK-001",
      taskName: "Dengue Follow-up Survey",
      taskDescription: "Contact 5 dengue patients for recovery verification",
      completedDate: "2025-09-18",
      submittedEvidence: ["Call logs", "Survey responses", "Recovery status report"],
      verificationStatus: "verified",
      submissionDate: "2025-09-18",
      verifiedDate: "2025-09-19",
      verifiedBy: "Admin",
      priority: "high",
      peopleReached: 5,
      actualAttendees: 4,
      callsMade: 5,
      successfulContacts: 4,
      recoveredPatients: 3,
      estimatedPayment: "₹20"
    },
    {
      id: "AMB-003",
      name: "Suresh Pillai",
      phone: "+91-9876543212", 
      district: "Ernakulam",
      taskType: "camp",
      taskId: "CAMP-003",
      taskName: "Ernakulam Wellness Camp",
      taskDescription: "Bring migrant workers to wellness camp",
      completedDate: "2025-09-17",
      submittedEvidence: ["Camp attendance photos", "Registration forms", "Feedback forms"],
      verificationStatus: "pending",
      submissionDate: "2025-09-17",
      priority: "medium"
    },
    {
      id: "AMB-004",
      name: "Meera Devi",
      phone: "+91-9876543213",
      district: "Kollam", 
      taskType: "disease",
      taskId: "TASK-002",
      taskName: "Malaria Recovery Check",
      taskDescription: "Follow-up calls for malaria patients",
      completedDate: "2025-09-16",
      submittedEvidence: ["Call recordings", "Patient responses", "Medical status updates"],
      verificationStatus: "verified",
      submissionDate: "2025-09-16",
      verifiedDate: "2025-09-17",
      verifiedBy: "Admin",
      priority: "medium",
      callsMade: 3,
      successfulContacts: 3,
      recoveredPatients: 2,
      estimatedPayment: "₹20"
    },
    {
      id: "AMB-005",
      name: "Anil Jose",
      phone: "+91-9876543214",
      district: "Thiruvananthapuram",
      taskType: "camp",
      taskId: "CAMP-002", 
      taskName: "Thiruvananthapuram Medical Camp",
      taskDescription: "Health screening camp promotion",
      completedDate: "2025-09-19",
      submittedEvidence: ["Promotion materials", "Social media posts", "Contact list"],
      verificationStatus: "pending",
      submissionDate: "2025-09-19", 
      priority: "high"
    }
  ]);

  // Filter ambassadors based on search and filter criteria
  const filteredAmbassadors = ambassadorTasks.filter(ambassador => {
    const matchesFilter = selectedFilter === "all" || 
                         selectedFilter === ambassador.verificationStatus ||
                         selectedFilter === ambassador.taskType;
    
    const matchesSearch = ambassador.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
                         ambassador.id.toLowerCase().includes(searchTerm.toLowerCase()) ||
                         ambassador.taskName.toLowerCase().includes(searchTerm.toLowerCase());
    
    return matchesFilter && matchesSearch;
  });

  // Get statistics
  const getStats = () => {
    const total = ambassadorTasks.length;
    const pending = ambassadorTasks.filter(a => a.verificationStatus === 'pending').length;
    const verified = ambassadorTasks.filter(a => a.verificationStatus === 'verified').length;
    const camps = ambassadorTasks.filter(a => a.taskType === 'camp').length;
    const diseases = ambassadorTasks.filter(a => a.taskType === 'disease').length;
    
    return { total, pending, verified, camps, diseases };
  };

  const stats = getStats();

  const handleVerify = (ambassador) => {
    setSelectedAmbassador(ambassador);
    setShowVerificationModal(true);
    
    // Initialize form with existing data if available
    if (ambassador.taskType === 'camp') {
      setVerificationData({
        peopleReached: ambassador.peopleReached || "",
        actualAttendees: ambassador.actualAttendees || "",
        callsMade: "",
        successfulContacts: "",
        recoveredPatients: "",
        verifiedEvidence: ambassador.submittedEvidence.map(() => false)
      });
    } else {
      setVerificationData({
        peopleReached: "",
        actualAttendees: "",
        callsMade: ambassador.callsMade || "",
        successfulContacts: ambassador.successfulContacts || "",
        recoveredPatients: ambassador.recoveredPatients || "",
        verifiedEvidence: ambassador.submittedEvidence.map(() => false)
      });
    }
  };

  const handleEvidenceCheck = (index, checked) => {
    setVerificationData(prev => ({
      ...prev,
      verifiedEvidence: prev.verifiedEvidence.map((item, i) => i === index ? checked : item)
    }));
  };

  const calculatePayment = () => {
    if (!selectedAmbassador) return 0;
    
    if (selectedAmbassador.taskType === 'camp') {
      const attendees = parseInt(verificationData.actualAttendees) || 0;
      return attendees * 30;
    } else {
      // Fixed payment for disease surveys
      return 20;
    }
  };

  const calculateSuccessRate = () => {
    if (!selectedAmbassador) return 0;
    
    if (selectedAmbassador.taskType === 'camp') {
      const reached = parseInt(verificationData.peopleReached) || 0;
      const attendees = parseInt(verificationData.actualAttendees) || 0;
      return reached > 0 ? Math.round((attendees / reached) * 100) : 0;
    } else {
      const made = parseInt(verificationData.callsMade) || 0;
      const successful = parseInt(verificationData.successfulContacts) || 0;
      return made > 0 ? Math.round((successful / made) * 100) : 0;
    }
  };

  const confirmVerification = () => {
    if (!selectedAmbassador) return;

    // Validate required fields
    if (selectedAmbassador.taskType === 'camp') {
      if (!verificationData.peopleReached || !verificationData.actualAttendees) {
        alert('Please enter both People Reached and Actual Attendees');
        return;
      }
    } else {
      if (!verificationData.callsMade || !verificationData.successfulContacts) {
        alert('Please enter both Calls Made and Successful Contacts');
        return;
      }
    }

    const payment = calculatePayment();
    
    // Update the ambassador's verification status with admin-entered data
    setAmbassadorTasks(prev => prev.map(amb => 
      amb.id === selectedAmbassador.id 
        ? { 
            ...amb, 
            verificationStatus: 'verified',
            verifiedDate: new Date().toISOString().split('T')[0],
            verifiedBy: 'Admin',
            peopleReached: selectedAmbassador.taskType === 'camp' ? parseInt(verificationData.peopleReached) : undefined,
            actualAttendees: selectedAmbassador.taskType === 'camp' ? parseInt(verificationData.actualAttendees) : undefined,
            callsMade: selectedAmbassador.taskType === 'disease' ? parseInt(verificationData.callsMade) : undefined,
            successfulContacts: selectedAmbassador.taskType === 'disease' ? parseInt(verificationData.successfulContacts) : undefined,
            recoveredPatients: selectedAmbassador.taskType === 'disease' ? parseInt(verificationData.recoveredPatients) || 0 : undefined,
            estimatedPayment: `₹${payment.toLocaleString()}`,
            successRate: calculateSuccessRate()
          }
        : amb
    ));
    
    setShowVerificationModal(false);
    setSelectedAmbassador(null);
    setVerificationData({
      peopleReached: "",
      actualAttendees: "",
      callsMade: "",
      successfulContacts: "",
      recoveredPatients: "",
      verifiedEvidence: []
    });
  };

  const getStatusColor = (status) => {
    switch (status) {
      case 'pending': return 'bg-yellow-100 text-yellow-800 border-yellow-200';
      case 'verified': return 'bg-green-100 text-green-800 border-green-200';
      default: return 'bg-gray-100 text-gray-800 border-gray-200';
    }
  };

  const getPriorityColor = (priority) => {
    switch (priority) {
      case 'high': return 'bg-red-500';
      case 'medium': return 'bg-yellow-500';
      case 'low': return 'bg-green-500';
      default: return 'bg-gray-500';
    }
  };

  const getTaskTypeIcon = (taskType) => {
    if (taskType === 'camp') {
      return (
        <svg className="w-5 h-5" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
          <path strokeLinecap="round" strokeLinejoin="round" d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4" />
        </svg>
      );
    } else {
      return (
        <svg className="w-5 h-5" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
          <path strokeLinecap="round" strokeLinejoin="round" d="M3 5a2 2 0 012-2h3.28a1 1 0 01.948.684l1.498 4.493a1 1 0 01-.502 1.21l-2.257 1.13a11.042 11.042 0 005.516 5.516l1.13-2.257a1 1 0 011.21-.502l4.493 1.498a1 1 0 01.684.949V19a2 2 0 01-2 2h-1C9.716 21 3 14.284 3 6V5z" />
        </svg>
      );
    }
  };

  const StatCard = ({ title, value, color, icon }) => (
    <div className="bg-white rounded-xl shadow-md border border-gray-200 p-6 hover:shadow-lg transition-all duration-300">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-sm text-gray-600 font-medium">{title}</p>
          <p className={`text-3xl font-bold ${color} mt-1`}>{value}</p>
        </div>
        <div className={`p-3 ${color.replace('text-', 'bg-').replace('-600', '-100')} rounded-full`}>
          <div className={color}>
            {icon}
          </div>
        </div>
      </div>
    </div>
  );

  const VerificationModal = () => {
    if (!showVerificationModal || !selectedAmbassador) return null;

    return (
      <div className="fixed inset-0 bg-black bg-opacity-50 z-50 flex items-center justify-center p-4">
        <div className="bg-white rounded-lg max-w-6xl w-full max-h-[95vh] flex flex-col">
          {/* Fixed Header */}
          <div className="flex justify-between items-center p-6 border-b">
            <h2 className="text-2xl font-bold text-gray-800">Task Verification</h2>
            <button
              onClick={() => setShowVerificationModal(false)}
              className="text-gray-400 hover:text-gray-600 text-2xl flex-shrink-0"
            >
              ×
            </button>
          </div>

          {/* Scrollable Content */}
          <div className="flex-1 overflow-y-auto p-6">
            <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
              {/* Left Column - Ambassador & Task Info */}
              <div className="space-y-6">
                <div className="bg-gray-50 rounded-lg p-4">
                  <h3 className="text-lg font-semibold text-gray-800 mb-3">Ambassador Information</h3>
                  <div className="space-y-2 text-sm">
                    <div className="flex justify-between">
                      <span className="font-medium text-gray-600">Name:</span> 
                      <span className="text-gray-900">{selectedAmbassador.name}</span>
                    </div>
                    <div className="flex justify-between">
                      <span className="font-medium text-gray-600">ID:</span> 
                      <span className="text-gray-900">{selectedAmbassador.id}</span>
                    </div>
                    <div className="flex justify-between">
                      <span className="font-medium text-gray-600">Phone:</span> 
                      <span className="text-gray-900">{selectedAmbassador.phone}</span>
                    </div>
                    <div className="flex justify-between">
                      <span className="font-medium text-gray-600">District:</span> 
                      <span className="text-gray-900">{selectedAmbassador.district}</span>
                    </div>
                  </div>
                </div>

                <div className="bg-gray-50 rounded-lg p-4">
                  <h3 className="text-lg font-semibold text-gray-800 mb-3">Task Information</h3>
                  <div className="space-y-2 text-sm">
                    <div className="flex justify-between">
                      <span className="font-medium text-gray-600">Task:</span> 
                      <span className="text-gray-900 text-right">{selectedAmbassador.taskName}</span>
                    </div>
                    <div className="flex justify-between">
                      <span className="font-medium text-gray-600">Task ID:</span> 
                      <span className="text-gray-900">{selectedAmbassador.taskId}</span>
                    </div>
                    <div className="flex justify-between">
                      <span className="font-medium text-gray-600">Type:</span> 
                      <span className="text-gray-900 capitalize">{selectedAmbassador.taskType}</span>
                    </div>
                    <div className="flex justify-between">
                      <span className="font-medium text-gray-600">Completed:</span> 
                      <span className="text-gray-900">{new Date(selectedAmbassador.completedDate).toLocaleDateString('en-IN')}</span>
                    </div>
                    <div className="flex justify-between">
                      <span className="font-medium text-gray-600">Submitted:</span> 
                      <span className="text-gray-900">{new Date(selectedAmbassador.submissionDate).toLocaleDateString('en-IN')}</span>
                    </div>
                  </div>
                </div>

                {/* Submitted Evidence */}
                <div className="bg-gray-50 rounded-lg p-4">
                  <h3 className="text-lg font-semibold text-gray-800 mb-3">Submitted Evidence</h3>
                  <div className="space-y-3">
                    {selectedAmbassador.submittedEvidence.map((evidence, index) => (
                      <div key={index} className="flex items-center space-x-3">
                        <input
                          type="checkbox"
                          id={`evidence-${index}`}
                          checked={verificationData.verifiedEvidence[index] || false}
                          onChange={(e) => handleEvidenceCheck(index, e.target.checked)}
                          className="h-4 w-4 text-green-600 focus:ring-green-500 border-gray-300 rounded"
                        />
                        <label htmlFor={`evidence-${index}`} className="text-sm text-gray-700 flex items-center">
                          <svg className="w-4 h-4 text-green-500 mr-2" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                            <path strokeLinecap="round" strokeLinejoin="round" d="M9 12l2 2 4-4" />
                          </svg>
                          {evidence}
                        </label>
                      </div>
                    ))}
                  </div>
                </div>
              </div>

              {/* Right Column - Performance Entry */}
              <div className="space-y-6">
                <div className="bg-blue-50 rounded-lg p-4">
                  <h3 className="text-lg font-semibold text-gray-800 mb-4">Performance Summary</h3>
                  
                  {selectedAmbassador.taskType === 'camp' ? (
                    <div className="space-y-4">
                      <div>
                        <label className="block text-sm font-medium text-gray-700 mb-1">People Reached *</label>
                        <input
                          type="number"
                          value={verificationData.peopleReached}
                          onChange={(e) => setVerificationData(prev => ({...prev, peopleReached: e.target.value}))}
                          className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                          placeholder="Enter number of people reached"
                          required
                        />
                      </div>
                      
                      <div>
                        <label className="block text-sm font-medium text-gray-700 mb-1">Actual Attendees *</label>
                        <input
                          type="number"
                          value={verificationData.actualAttendees}
                          onChange={(e) => setVerificationData(prev => ({...prev, actualAttendees: e.target.value}))}
                          className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                          placeholder="Enter actual attendees"
                          required
                        />
                      </div>
                      
                      {verificationData.peopleReached && verificationData.actualAttendees && (
                        <div className="bg-white rounded-lg p-4 mt-4 border border-blue-200">
                          <h4 className="font-semibold text-gray-800 mb-3">Calculated Results</h4>
                          <div className="space-y-2">
                            <div className="flex justify-between">
                              <span className="font-medium">Success Rate:</span>
                              <span className="text-blue-600 font-semibold">
                                {calculateSuccessRate()}%
                              </span>
                            </div>
                            <div className="flex justify-between">
                              <span className="font-medium">Payment:</span>
                              <span className="text-green-600 font-bold text-lg">₹{calculatePayment().toLocaleString()}</span>
                            </div>
                          </div>
                        </div>
                      )}
                    </div>
                  ) : (
                    <div className="space-y-4">
                      <div>
                        <label className="block text-sm font-medium text-gray-700 mb-1">Calls Made *</label>
                        <input
                          type="number"
                          value={verificationData.callsMade}
                          onChange={(e) => setVerificationData(prev => ({...prev, callsMade: e.target.value}))}
                          className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                          placeholder="Enter number of calls made"
                          required
                        />
                      </div>
                      
                      <div>
                        <label className="block text-sm font-medium text-gray-700 mb-1">Successful Contacts *</label>
                        <input
                          type="number"
                          value={verificationData.successfulContacts}
                          onChange={(e) => setVerificationData(prev => ({...prev, successfulContacts: e.target.value}))}
                          className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                          placeholder="Enter successful contacts"
                          required
                        />
                      </div>
                      
                      <div>
                        <label className="block text-sm font-medium text-gray-700 mb-1">Recovered Patients</label>
                        <input
                          type="number"
                          value={verificationData.recoveredPatients}
                          onChange={(e) => setVerificationData(prev => ({...prev, recoveredPatients: e.target.value}))}
                          className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                          placeholder="Enter recovered patients"
                        />
                      </div>
                      
                      {verificationData.callsMade && verificationData.successfulContacts && (
                        <div className="bg-white rounded-lg p-4 mt-4 border border-blue-200">
                          <h4 className="font-semibold text-gray-800 mb-3">Calculated Results</h4>
                          <div className="space-y-2">
                            <div className="flex justify-between">
                              <span className="font-medium">Contact Rate:</span>
                              <span className="text-blue-600 font-semibold">
                                {calculateSuccessRate()}%
                              </span>
                            </div>
                            <div className="flex justify-between">
                              <span className="font-medium">Payment:</span>
                              <span className="text-green-600 font-bold text-lg">₹{calculatePayment()}</span>
                            </div>
                          </div>
                        </div>
                      )}
                    </div>
                  )}
                </div>
              </div>
            </div>
          </div>

          {/* Fixed Footer */}
          <div className="border-t p-6">
            <div className="flex justify-end space-x-3">
              <button
                onClick={() => setShowVerificationModal(false)}
                className="px-6 py-3 text-gray-600 border border-gray-300 rounded-lg hover:bg-gray-50 transition-colors"
              >
                Cancel
              </button>
              <button
                onClick={confirmVerification}
                className="px-6 py-3 bg-green-600 text-white rounded-lg hover:bg-green-700 transition-colors font-semibold"
              >
                Verify & Approve
              </button>
            </div>
          </div>
        </div>
      </div>
    );
  };

  return (
    <div className="min-h-screen bg-gray-50">
      <div className="p-6">
        <div className="max-w-7xl mx-auto">
          
          {/* Header */}
          <div className="mb-8">
            <button
              onClick={() => navigate(-1)}
              className="flex items-center text-blue-600 hover:text-blue-800 mb-4 transition-colors"
            >
              <svg className="w-5 h-5 mr-2" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" d="M15 19l-7-7 7-7" />
              </svg>
              Back to Dashboard
            </button>
            
            <div className="flex justify-between items-center">
              <div>
                <h1 className="text-3xl font-bold text-gray-800 mb-2">Task Verification</h1>
                <p className="text-lg text-gray-600">Verify completed tasks and approve payments</p>
              </div>
              
              <div className="bg-white rounded-xl p-4 shadow-md border border-gray-200">
                <div className="text-sm text-gray-500">Pending Verification</div>
                <div className="text-2xl font-bold text-yellow-600">{stats.pending}</div>
              </div>
            </div>
          </div>

          {/* Statistics Cards */}
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-5 gap-6 mb-8">
            <StatCard 
              title="Total Submissions" 
              value={stats.total} 
              color="text-blue-600"
              icon={<svg className="w-6 h-6" fill="currentColor" viewBox="0 0 24 24"><path d="M19 3H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2zm-5 14H7v-2h7v2zm3-4H7v-2h10v2zm0-4H7V7h10v2z"/></svg>}
            />
            <StatCard 
              title="Pending Review" 
              value={stats.pending} 
              color="text-yellow-600"
              icon={<svg className="w-6 h-6" fill="currentColor" viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-2h2v2zm0-4h-2V7h2v6z"/></svg>}
            />
            <StatCard 
              title="Verified" 
              value={stats.verified} 
              color="text-green-600"
              icon={<svg className="w-6 h-6" fill="currentColor" viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/></svg>}
            />
            <StatCard 
              title="Camp Tasks" 
              value={stats.camps} 
              color="text-purple-600"
              icon={<svg className="w-6 h-6" fill="currentColor" viewBox="0 0 24 24"><path d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4"/></svg>}
            />
            <StatCard 
              title="Disease Surveys" 
              value={stats.diseases} 
              color="text-orange-600"
              icon={<svg className="w-6 h-6" fill="currentColor" viewBox="0 0 24 24"><path d="M3 5a2 2 0 012-2h3.28a1 1 0 01.948.684l1.498 4.493a1 1 0 01-.502 1.21l-2.257 1.13a11.042 11.042 0 005.516 5.516l1.13-2.257a1 1 0 011.21-.502l4.493 1.498a1 1 0 01.684.949V19a2 2 0 01-2 2h-1C9.716 21 3 14.284 3 6V5z"/></svg>}
            />
          </div>

          {/* Search and Filters */}
          <div className="bg-white rounded-xl shadow-md border border-gray-200 p-6 mb-8">
            <div className="flex flex-col md:flex-row gap-4 items-center justify-between">
              <div className="flex-1 w-full md:w-auto">
                <div className="relative">
                  <svg className="absolute left-3 top-1/2 transform -translate-y-1/2 w-5 h-5 text-gray-400" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
                  </svg>
                  <input
                    type="text"
                    placeholder="Search by Ambassador ID, name, or task..."
                    value={searchTerm}
                    onChange={(e) => setSearchTerm(e.target.value)}
                    className="w-full pl-10 pr-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                  />
                </div>
              </div>
              
              <div className="flex gap-2 flex-wrap">
                {[
                  { key: 'all', label: 'All', color: 'bg-gray-100 text-gray-800' },
                  { key: 'pending', label: 'Pending', color: 'bg-yellow-100 text-yellow-800' },
                  { key: 'verified', label: 'Verified', color: 'bg-green-100 text-green-800' },
                  { key: 'camp', label: 'Camps', color: 'bg-purple-100 text-purple-800' },
                  { key: 'disease', label: 'Surveys', color: 'bg-orange-100 text-orange-800' }
                ].map((filter) => (
                  <button
                    key={filter.key}
                    onClick={() => setSelectedFilter(filter.key)}
                    className={`px-4 py-2 rounded-lg font-medium transition-all duration-200 ${
                      selectedFilter === filter.key 
                        ? `${filter.color} ring-2 ring-offset-2 ring-blue-300` 
                        : 'bg-gray-50 text-gray-600 hover:bg-gray-100'
                    }`}
                  >
                    {filter.label}
                  </button>
                ))}
              </div>
            </div>
          </div>

          {/* Tasks Grid */}
          <div className="grid grid-cols-1 lg:grid-cols-2 xl:grid-cols-3 gap-6">
            {filteredAmbassadors.map((ambassador) => (
              <div key={ambassador.id} className="bg-white rounded-xl shadow-md border border-gray-200 hover:shadow-xl transition-all duration-300 hover:-translate-y-1 overflow-hidden">
                
                {/* Card Header */}
                <div className="p-6 pb-4">
                  <div className="flex items-start justify-between mb-4">
                    <div className="flex items-center space-x-3">
                      <div className="w-12 h-12 bg-gradient-to-br from-blue-400 to-blue-600 rounded-full flex items-center justify-center text-white font-bold text-lg">
                        {ambassador.name.charAt(0)}
                      </div>
                      <div>
                        <h3 className="text-lg font-semibold text-gray-800">{ambassador.name}</h3>
                        <p className="text-sm text-gray-500">{ambassador.id}</p>
                      </div>
                    </div>
                    
                    <div className="flex items-center space-x-2">
                      <div className={`w-3 h-3 rounded-full ${getPriorityColor(ambassador.priority)}`} title={`${ambassador.priority} priority`}></div>
                      <span className={`px-3 py-1 rounded-full text-xs font-semibold border ${getStatusColor(ambassador.verificationStatus)}`}>
                        {ambassador.verificationStatus.charAt(0).toUpperCase() + ambassador.verificationStatus.slice(1)}
                      </span>
                    </div>
                  </div>

                  {/* Contact Info */}
                  <div className="flex items-center text-gray-600 mb-2">
                    <svg className="w-4 h-4 mr-2" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" d="M3 5a2 2 0 012-2h3.28a1 1 0 01.948.684l1.498 4.493a1 1 0 01-.502 1.21l-2.257 1.13a11.042 11.042 0 005.516 5.516l1.13-2.257a1 1 0 011.21-.502l4.493 1.498a1 1 0 01.684.949V19a2 2 0 01-2 2h-1C9.716 21 3 14.284 3 6V5z" />
                    </svg>
                    <span className="text-sm">{ambassador.phone}</span>
                  </div>

                  <div className="flex items-center text-gray-600 mb-4">
                    <svg className="w-4 h-4 mr-2" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z" />
                      <path strokeLinecap="round" strokeLinejoin="round" d="M15 11a3 3 0 11-6 0 3 3 0 016 0z" />
                    </svg>
                    <span className="text-sm">{ambassador.district}</span>
                  </div>
                </div>

                {/* Task Information */}
                <div className="px-6 pb-6">
                  <div className="bg-gray-50 rounded-lg p-4 mb-4">
                    <div className="flex items-center space-x-2 mb-3">
                      <div className={`p-2 rounded-lg ${ambassador.taskType === 'camp' ? 'bg-purple-100 text-purple-600' : 'bg-orange-100 text-orange-600'}`}>
                        {getTaskTypeIcon(ambassador.taskType)}
                      </div>
                      <div>
                        <h4 className="font-semibold text-gray-800">{ambassador.taskName}</h4>
                        <p className="text-xs text-gray-500">{ambassador.taskId}</p>
                      </div>
                    </div>
                    
                    <p className="text-sm text-gray-600 mb-3">{ambassador.taskDescription}</p>
                    
                    {/* Show performance if verified */}
                    {ambassador.verificationStatus === 'verified' && (
                      <div className="bg-white rounded-lg p-3 mt-3 border border-gray-200">
                        <h5 className="font-semibold text-gray-800 mb-2 text-sm">Verified Performance</h5>
                        {ambassador.taskType === 'camp' ? (
                          <div className="text-sm space-y-1">
                            <div className="flex justify-between">
                              <span className="text-gray-500">People Reached:</span>
                              <span className="font-medium">{ambassador.peopleReached}</span>
                            </div>
                            <div className="flex justify-between">
                              <span className="text-gray-500">Attendees:</span>
                              <span className="font-medium">{ambassador.actualAttendees}</span>
                            </div>
                            <div className="flex justify-between">
                              <span className="text-gray-500">Success Rate:</span>
                              <span className="font-medium text-blue-600">{ambassador.successRate}%</span>
                            </div>
                            <div className="flex justify-between border-t pt-1 mt-2">
                              <span className="text-gray-500 font-medium">Payment:</span>
                              <span className="font-bold text-green-600">{ambassador.estimatedPayment}</span>
                            </div>
                          </div>
                        ) : (
                          <div className="text-sm space-y-1">
                            <div className="flex justify-between">
                              <span className="text-gray-500">Calls Made:</span>
                              <span className="font-medium">{ambassador.callsMade}</span>
                            </div>
                            <div className="flex justify-between">
                              <span className="text-gray-500">Successful:</span>
                              <span className="font-medium">{ambassador.successfulContacts}</span>
                            </div>
                            <div className="flex justify-between">
                              <span className="text-gray-500">Recovered:</span>
                              <span className="font-medium">{ambassador.recoveredPatients || 0}</span>
                            </div>
                            <div className="flex justify-between">
                              <span className="text-gray-500">Contact Rate:</span>
                              <span className="font-medium text-blue-600">{ambassador.successRate}%</span>
                            </div>
                            <div className="flex justify-between border-t pt-1 mt-2">
                              <span className="text-gray-500 font-medium">Payment:</span>
                              <span className="font-bold text-green-600">{ambassador.estimatedPayment}</span>
                            </div>
                          </div>
                        )}
                      </div>
                    )}
                  </div>

                  {/* Dates */}
                  <div className="grid grid-cols-2 gap-4 text-sm mb-4">
                    <div>
                      <span className="text-gray-500">Completed:</span>
                      <div className="font-medium text-gray-800">
                        {new Date(ambassador.completedDate).toLocaleDateString('en-IN')}
                      </div>
                    </div>
                    <div>
                      <span className="text-gray-500">Submitted:</span>
                      <div className="font-medium text-gray-800">
                        {new Date(ambassador.submissionDate).toLocaleDateString('en-IN')}
                      </div>
                    </div>
                  </div>

                  {/* Action Button */}
                  {ambassador.verificationStatus === 'pending' ? (
                    <button
                      onClick={() => handleVerify(ambassador)}
                      className="w-full bg-green-600 hover:bg-green-700 text-white font-semibold py-3 px-4 rounded-lg transition-colors duration-300"
                    >
                      Verify Task
                    </button>
                  ) : (
                    <div className="w-full bg-green-100 text-green-800 font-semibold py-3 px-4 rounded-lg text-center">
                      ✓ Verified on {new Date(ambassador.verifiedDate).toLocaleDateString('en-IN')}
                    </div>
                  )}
                </div>
              </div>
            ))}
          </div>

          {/* Empty State */}
          {filteredAmbassadors.length === 0 && (
            <div className="text-center py-12">
              <div className="w-24 h-24 mx-auto mb-4 bg-gray-100 rounded-full flex items-center justify-center">
                <svg className="w-12 h-12 text-gray-400" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
                </svg>
              </div>
              <h3 className="text-lg font-medium text-gray-900 mb-2">No tasks found</h3>
              <p className="text-gray-500">Try adjusting your search or filter criteria.</p>
            </div>
          )}

          <VerificationModal />
        </div>
      </div>
    </div>
  );
}
