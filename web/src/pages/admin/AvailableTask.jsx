import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";

export default function AvailableTasks() {
  const navigate = useNavigate();
  const [selectedTab, setSelectedTab] = useState("camps");
  
  // Mock data for active camps
  const [activeCamps, setActiveCamps] = useState([
    {
      id: "CAMP-001",
      name: "Kollam Health Camp",
      location: "Government Higher Secondary School, Chinnakada, Kollam",
      startDate: "2025-09-20",
      endDate: "2025-09-22",
      startTime: "09:00 AM",
      endTime: "05:00 PM",
      services: ["General Checkup", "Blood Test", "Vaccination"],
      targetParticipants: 200,
      paymentPerPerson: 30,
      district: "Kollam",
      coordinator: "Dr. Priya Nair",
      coordinatorPhone: "+91-9876543210",
      requirements: ["Bring valid ID proof", "Fasting required for blood test", "Wear mask and maintain distance"],
      specialInstructions: "Help promote this camp in construction sites and residential areas. For each person you successfully bring to the camp, you will receive ₹30."
    },
    {
      id: "CAMP-002", 
      name: "Thiruvananthapuram Medical Camp",
      location: "Community Hall, Pattom, Thiruvananthapuram",
      startDate: "2025-09-25",
      endDate: "2025-09-27",
      startTime: "08:30 AM", 
      endTime: "04:30 PM",
      services: ["Health Screening", "Diabetes Check", "Eye Test"],
      targetParticipants: 150,
      paymentPerPerson: 30,
      district: "Thiruvananthapuram",
      coordinator: "Dr. Rajesh Kumar",
      coordinatorPhone: "+91-9876543211",
      requirements: ["Carry previous medical reports if any", "Bring reading glasses for eye test"],
      specialInstructions: "Focus on migrant workers in nearby industrial areas. Payment of ₹30 per person will be made after camp completion."
    },
    {
      id: "CAMP-003",
      name: "Ernakulam Wellness Camp",
      location: "Ernakulam Public Library Hall, MG Road",
      startDate: "2025-09-28",
      endDate: "2025-09-30",
      startTime: "09:30 AM",
      endTime: "05:30 PM", 
      services: ["General Checkup", "Mental Health", "Nutrition Counseling"],
      targetParticipants: 300,
      paymentPerPerson: 30,
      district: "Ernakulam",
      coordinator: "Dr. Sunitha Menon",
      coordinatorPhone: "+91-9876543212",
      requirements: ["Fill registration form completely", "Carry water bottle"],
      specialInstructions: "Target migrant workers from construction sites and factories. Ensure they understand all services are free."
    }
  ]);

  // Mock data for disease follow-up tasks
  const [diseaseTasks, setDiseaseTasks] = useState([
    {
      id: "TASK-001",
      diseaseName: "Dengue Fever",
      description: "Follow-up with patients who were treated for Dengue fever in the last month to check their recovery status",
      affectedPeople: [
        { name: "Rajesh Kumar", phone: "+91-9876543210", location: "Kollam", reportedDate: "2025-08-15", age: 32, address: "TC 25/1456, Chinnakada, Kollam" },
        { name: "Priya Nair", phone: "+91-9876543211", location: "Kollam", reportedDate: "2025-08-18", age: 28, address: "House No. 42, Asramam, Kollam" },
        { name: "Suresh Pillai", phone: "+91-9876543212", location: "Kollam", reportedDate: "2025-08-20", age: 45, address: "Flat 3B, Sakthikulangara, Kollam" },
        { name: "Meera Devi", phone: "+91-9876543213", location: "Kollam", reportedDate: "2025-08-22", age: 35, address: "Vila 12, Mundakkal, Kollam" },
        { name: "Arun Jose", phone: "+91-9876543222", location: "Kollam", reportedDate: "2025-08-25", age: 29, address: "TC 15/245, Karunagappally, Kollam" }
      ],
      priority: "High",
      paymentInfo: "₹20 for completing 5 calls",
      district: "Kollam",
      callScript: "Hello, this is from KERIS Health System. We are following up on your dengue treatment. How are you feeling now? Any fever, headache, or other symptoms?",
      reportingInstructions: "Report the number of people who have fully recovered, partially recovered, or still have symptoms."
    },
    {
      id: "TASK-002", 
      diseaseName: "Malaria",
      description: "Contact patients who received malaria treatment to verify complete recovery and check for any complications",
      affectedPeople: [
        { name: "Anil Jose", phone: "+91-9876543214", location: "Thiruvananthapuram", reportedDate: "2025-08-10", age: 38, address: "TC 45/2341, Pattom, Thiruvananthapuram" },
        { name: "Latha Kumari", phone: "+91-9876543215", location: "Thiruvananthapuram", reportedDate: "2025-08-14", age: 42, address: "House 67, Ulloor, Thiruvananthapuram" },
        { name: "Vinod Kumar", phone: "+91-9876543216", location: "Thiruvananthapuram", reportedDate: "2025-08-16", age: 31, address: "Flat 2A, Kesavadasapuram, Thiruvananthapuram" }
      ],
      priority: "Medium",
      paymentInfo: "₹20 for completing 5 calls",
      district: "Thiruvananthapuram",
      callScript: "Hello, this is KERIS Health follow-up. We want to check your recovery from malaria treatment. Are you completely free from fever and chills?",
      reportingInstructions: "Document recovery status and any ongoing symptoms. Report if medical attention is still needed."
    },
    {
      id: "TASK-003",
      diseaseName: "Typhoid",
      description: "Follow-up calls to verify complete recovery from typhoid infection and ensure proper medication compliance", 
      affectedPeople: [
        { name: "Ravi Menon", phone: "+91-9876543217", location: "Ernakulam", reportedDate: "2025-08-12", age: 27, address: "TC 12/456, MG Road, Ernakulam" },
        { name: "Sunita Rao", phone: "+91-9876543218", location: "Ernakulam", reportedDate: "2025-08-19", age: 33, address: "Apartment 4C, Kadavanthra, Ernakulam" },
        { name: "Mohanan Nair", phone: "+91-9876543219", location: "Ernakulam", reportedDate: "2025-08-21", age: 48, address: "House 89, Kaloor, Ernakulam" },
        { name: "Kavitha Pillai", phone: "+91-9876543220", location: "Ernakulam", reportedDate: "2025-08-23", age: 26, address: "TC 67/890, Palarivattom, Ernakulam" },
        { name: "Deepak Kumar", phone: "+91-9876543221", location: "Ernakulam", reportedDate: "2025-08-25", age: 36, address: "Villa 23, Edappally, Ernakulam" }
      ],
      priority: "Medium", 
      paymentInfo: "₹20 for completing 5 calls",
      district: "Ernakulam",
      callScript: "Hello, this is from KERIS Health. We are following up on your typhoid treatment. Have you completed the full course of antibiotics? Any stomach pain or weakness?",
      reportingInstructions: "Check if patients completed medication course. Report recovery status and any complications."
    }
  ]);

  const [showDetailsModal, setShowDetailsModal] = useState(false);
  const [selectedTask, setSelectedTask] = useState(null);
  const [modalType, setModalType] = useState(null);

  // Calculate total tasks dynamically
  const getTotalTasks = () => {
    return activeCamps.length + diseaseTasks.length;
  };

  const handleViewDetails = (task, taskType) => {
    setSelectedTask(task);
    setModalType(taskType);
    setShowDetailsModal(true);
  };

  const CampCard = ({ camp }) => (
    <div className="bg-white rounded-xl shadow-md border border-gray-200 p-6 hover:shadow-lg transition-all duration-300 hover:-translate-y-1">
      <div className="flex justify-between items-start mb-4">
        <div className="flex-1">
          <h3 className="text-xl font-semibold text-gray-800 mb-2">{camp.name}</h3>
          <div className="flex items-center text-gray-600 mb-2">
            <svg className="w-4 h-4 mr-2" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z" />
              <path strokeLinecap="round" strokeLinejoin="round" d="M15 11a3 3 0 11-6 0 3 3 0 016 0z" />
            </svg>
            <span className="text-sm">{camp.location}</span>
          </div>
          <div className="text-sm text-gray-600 space-y-1">
            <div className="flex items-center">
              <svg className="w-4 h-4 mr-2" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                <rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect>
                <line x1="16" y1="2" x2="16" y2="6"></line>
                <line x1="8" y1="2" x2="8" y2="6"></line>
                <line x1="3" y1="10" x2="21" y2="10"></line>
              </svg>
              <span>{new Date(camp.startDate).toLocaleDateString('en-IN')} - {new Date(camp.endDate).toLocaleDateString('en-IN')}</span>
            </div>
            <div className="flex items-center">
              <svg className="w-4 h-4 mr-2" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                <circle cx="12" cy="12" r="10"></circle>
                <polyline points="12,6 12,12 16,14"></polyline>
              </svg>
              <span>{camp.startTime} - {camp.endTime}</span>
            </div>
          </div>
        </div>
        <div className="text-right">
          <div className="bg-green-100 text-green-800 px-3 py-1 rounded-full text-sm font-semibold">
            Active
          </div>
        </div>
      </div>

      <div className="border-t pt-4">
        <div className="flex items-center justify-between mb-4">
          <div>
            <div className="text-sm text-gray-600 mb-1">Services Available:</div>
            <div className="flex flex-wrap gap-1">
              {camp.services.map((service, index) => (
                <span key={index} className="bg-blue-100 text-blue-800 px-2 py-1 rounded text-xs">
                  {service}
                </span>
              ))}
            </div>
          </div>
          <div className="text-right">
            <div className="text-lg font-bold text-green-600">₹{camp.paymentPerPerson}</div>
            <div className="text-xs text-gray-500">per person brought</div>
          </div>
        </div>
        
        <button
          onClick={() => handleViewDetails(camp, 'camp')}
          className="w-full bg-blue-600 hover:bg-blue-700 text-white font-semibold py-3 px-4 rounded-lg transition-colors duration-300"
        >
          View Details
        </button>
      </div>
    </div>
  );

  const DiseaseTaskCard = ({ task }) => (
    <div className="bg-white rounded-xl shadow-md border border-gray-200 p-6 hover:shadow-lg transition-all duration-300 hover:-translate-y-1">
      <div className="flex justify-between items-start mb-4">
        <div className="flex-1">
          <div className="flex items-center gap-3 mb-2">
            <h3 className="text-xl font-semibold text-gray-800">{task.diseaseName}</h3>
            <span className={`px-2 py-1 rounded text-xs font-semibold ${
              task.priority === 'High' ? 'bg-red-100 text-red-800' :
              task.priority === 'Medium' ? 'bg-yellow-100 text-yellow-800' :
              'bg-green-100 text-green-800'
            }`}>
              {task.priority} Priority
            </span>
          </div>
          <p className="text-sm text-gray-600 mb-3">{task.description}</p>
          <div className="text-sm text-gray-600">
            <span className="font-medium">District: </span>{task.district}
          </div>
        </div>
        <div className="text-right">
          <div className="text-lg font-bold text-green-600">{task.paymentInfo}</div>
          <div className="text-xs text-gray-500">payment structure</div>
        </div>
      </div>

      <div className="border-t pt-4">
        <div className="mb-4">
          <div className="text-sm font-medium text-gray-700 mb-2">
            People to Contact ({task.affectedPeople.length}):
          </div>
          <div className="bg-gray-50 rounded-lg p-3 max-h-40 overflow-y-auto">
            {task.affectedPeople.slice(0, 3).map((person, index) => (
              <div key={index} className="flex justify-between items-center py-2 border-b border-gray-200 last:border-b-0">
                <div>
                  <div className="text-sm font-medium text-gray-800">{person.name}</div>
                  <div className="text-xs text-gray-600">{person.location}</div>
                </div>
                <div className="text-sm text-blue-600 font-medium">+91-****-**{person.phone.slice(-4)}</div>
              </div>
            ))}
            {task.affectedPeople.length > 3 && (
              <div className="text-center text-sm text-gray-500 py-2">
                +{task.affectedPeople.length - 3} more contacts
              </div>
            )}
          </div>
        </div>
        
        <button
          onClick={() => handleViewDetails(task, 'disease')}
          className="w-full bg-purple-600 hover:bg-purple-700 text-white font-semibold py-3 px-4 rounded-lg transition-colors duration-300"
        >
          View Details
        </button>
      </div>
    </div>
  );

  const CampDetailsModal = ({ camp }) => (
    <div className="w-full max-h-[90vh] overflow-y-auto">
      <div className="flex items-center mb-6 sticky top-0 bg-white pb-4 border-b">
        <h2 className="text-2xl font-bold text-gray-800 flex-1 pr-4">{camp.name}</h2>
        <button
          onClick={() => setShowDetailsModal(false)}
          className="text-gray-400 hover:text-gray-600 text-2xl flex-shrink-0 w-8 h-8 flex items-center justify-center"
        >
          ×
        </button>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        {/* Left Column */}
        <div className="space-y-6">
          <div>
            <h3 className="text-lg font-semibold text-gray-800 mb-3">Camp Information</h3>
            <div className="bg-gray-50 rounded-lg p-4 space-y-3">
              <div className="flex items-start">
                <svg className="w-5 h-5 text-gray-500 mr-3 mt-0.5" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z" />
                </svg>
                <div>
                  <div className="font-medium">Location</div>
                  <div className="text-sm text-gray-600">{camp.location}</div>
                </div>
              </div>
              
              <div className="flex items-start">
                <svg className="w-5 h-5 text-gray-500 mr-3 mt-0.5" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                  <rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect>
                  <line x1="16" y1="2" x2="16" y2="6"></line>
                  <line x1="8" y1="2" x2="8" y2="6"></line>
                </svg>
                <div>
                  <div className="font-medium">Dates</div>
                  <div className="text-sm text-gray-600">
                    {new Date(camp.startDate).toLocaleDateString('en-IN')} to {new Date(camp.endDate).toLocaleDateString('en-IN')}
                  </div>
                </div>
              </div>
              
              <div className="flex items-start">
                <svg className="w-5 h-5 text-gray-500 mr-3 mt-0.5" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                  <circle cx="12" cy="12" r="10"></circle>
                  <polyline points="12,6 12,12 16,14"></polyline>
                </svg>
                <div>
                  <div className="font-medium">Timings</div>
                  <div className="text-sm text-gray-600">{camp.startTime} - {camp.endTime}</div>
                </div>
              </div>
            </div>
          </div>

          <div>
            <h3 className="text-lg font-semibold text-gray-800 mb-3">Contact Information</h3>
            <div className="bg-gray-50 rounded-lg p-4">
              <div className="font-medium">Camp Coordinator</div>
              <div className="text-sm text-gray-600">{camp.coordinator}</div>
              <div className="text-sm text-blue-600 font-medium mt-1">{camp.coordinatorPhone}</div>
            </div>
          </div>
        </div>

        {/* Right Column */}
        <div className="space-y-6">
          <div>
            <h3 className="text-lg font-semibold text-gray-800 mb-3">Services Available</h3>
            <div className="flex flex-wrap gap-2">
              {camp.services.map((service, index) => (
                <span key={index} className="bg-blue-100 text-blue-800 px-3 py-2 rounded-lg text-sm font-medium">
                  {service}
                </span>
              ))}
            </div>
          </div>

          <div>
            <h3 className="text-lg font-semibold text-gray-800 mb-3">Requirements</h3>
            <ul className="bg-gray-50 rounded-lg p-4 space-y-2">
              {camp.requirements.map((req, index) => (
                <li key={index} className="flex items-start text-sm">
                  <span className="text-green-500 mr-2 mt-1">•</span>
                  {req}
                </li>
              ))}
            </ul>
          </div>

          <div>
            <h3 className="text-lg font-semibold text-gray-800 mb-3">Payment Information</h3>
            <div className="bg-green-50 border border-green-200 rounded-lg p-4">
              <div className="text-center">
                <div className="text-3xl font-bold text-green-600">₹{camp.paymentPerPerson}</div>
                <div className="text-green-800 font-medium">per person brought</div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <div className="mt-6 pt-4 border-t">
        <h3 className="text-lg font-semibold text-gray-800 mb-3">Special Instructions</h3>
        <div className="bg-yellow-50 border border-yellow-200 rounded-lg p-4">
          <p className="text-gray-700">{camp.specialInstructions}</p>
        </div>
      </div>
    </div>
  );

  const DiseaseDetailsModal = ({ task }) => (
    <div className="w-full max-h-[90vh] overflow-y-auto">
      <div className="flex items-center mb-6 sticky top-0 bg-white pb-4 border-b">
        <h2 className="text-2xl font-bold text-gray-800 flex-1 pr-4">{task.diseaseName} Follow-up</h2>
        <button
          onClick={() => setShowDetailsModal(false)}
          className="text-gray-400 hover:text-gray-600 text-2xl flex-shrink-0 w-8 h-8 flex items-center justify-center"
        >
          ×
        </button>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Left Column - Task Info */}
        <div className="lg:col-span-1 space-y-6">
          <div>
            <h3 className="text-lg font-semibold text-gray-800 mb-3">Task Information</h3>
            <div className="bg-gray-50 rounded-lg p-4 space-y-3">
              <div>
                <div className="font-medium">Disease</div>
                <div className="text-sm text-gray-600">{task.diseaseName}</div>
              </div>
              <div>
                <div className="font-medium">Priority</div>
                <span className={`px-2 py-1 rounded text-xs font-semibold ${
                  task.priority === 'High' ? 'bg-red-100 text-red-800' :
                  task.priority === 'Medium' ? 'bg-yellow-100 text-yellow-800' :
                  'bg-green-100 text-green-800'
                }`}>
                  {task.priority}
                </span>
              </div>
              <div>
                <div className="font-medium">District</div>
                <div className="text-sm text-gray-600">{task.district}</div>
              </div>
            </div>
          </div>

          <div>
            <h3 className="text-lg font-semibold text-gray-800 mb-3">Payment Information</h3>
            <div className="bg-green-50 border border-green-200 rounded-lg p-4 text-center">
              <div className="text-2xl font-bold text-green-600">{task.paymentInfo}</div>
            </div>
          </div>

          <div>
            <h3 className="text-lg font-semibold text-gray-800 mb-3">Call Script</h3>
            <div className="bg-blue-50 border border-blue-200 rounded-lg p-4">
              <p className="text-sm text-gray-700 italic">"{task.callScript}"</p>
            </div>
          </div>

          <div>
            <h3 className="text-lg font-semibold text-gray-800 mb-3">Reporting Instructions</h3>
            <div className="bg-yellow-50 border border-yellow-200 rounded-lg p-4">
              <p className="text-sm text-gray-700">{task.reportingInstructions}</p>
            </div>
          </div>
        </div>

        {/* Right Column - Contact List */}
        <div className="lg:col-span-2">
          <h3 className="text-lg font-semibold text-gray-800 mb-3">
            People to Contact ({task.affectedPeople.length})
          </h3>
          <div className="bg-white border border-gray-200 rounded-lg overflow-hidden">
            <div className="max-h-96 overflow-y-auto">
              <table className="w-full">
                <thead className="bg-gray-50 sticky top-0">
                  <tr>
                    <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Name</th>
                    <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Phone</th>
                    <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Age</th>
                    <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Address</th>
                    <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Reported</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-gray-200">
                  {task.affectedPeople.map((person, index) => (
                    <tr key={index} className="hover:bg-gray-50">
                      <td className="px-4 py-3 text-sm font-medium text-gray-900">{person.name}</td>
                      <td className="px-4 py-3 text-sm text-blue-600 font-mono">{person.phone}</td>
                      <td className="px-4 py-3 text-sm text-gray-600">{person.age}</td>
                      <td className="px-4 py-3 text-sm text-gray-600">{person.address}</td>
                      <td className="px-4 py-3 text-sm text-gray-500">{new Date(person.reportedDate).toLocaleDateString('en-IN')}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </div>
      </div>
    </div>
  );

  const DetailsModal = () => {
    if (!showDetailsModal || !selectedTask) return null;

    return (
      <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
        <div className="bg-white rounded-lg p-6 w-full max-w-6xl mx-auto">
          {modalType === 'camp' ? (
            <CampDetailsModal camp={selectedTask} />
          ) : (
            <DiseaseDetailsModal task={selectedTask} />
          )}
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
            <div className="flex items-center justify-between">
              <div>
                <button
                  onClick={() => navigate(-1)}
                  className="flex items-center text-blue-600 hover:text-blue-800 mb-4 transition-colors"
                >
                  <svg className="w-5 h-5 mr-2" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" d="M15 19l-7-7 7-7" />
                  </svg>
                  Back to Dashboard
                </button>
                <h1 className="text-3xl font-bold text-gray-800 mb-2">Available Tasks</h1>
                <p className="text-lg text-gray-600">Choose from available tasks to start earning</p>
              </div>
              <div className="bg-white rounded-xl p-4 shadow-md border border-gray-200">
                <div className="text-sm text-gray-500">Total Tasks Available</div>
                <div className="text-2xl font-bold text-blue-600">
                  {getTotalTasks()}
                </div>
              </div>
            </div>
          </div>

          {/* Tab Navigation */}
          <div className="mb-8">
            <div className="border-b border-gray-200">
              <nav className="-mb-px flex space-x-8">
                <button
                  onClick={() => setSelectedTab('camps')}
                  className={`py-4 px-1 border-b-2 font-medium text-sm transition-colors ${
                    selectedTab === 'camps'
                      ? 'border-blue-500 text-blue-600'
                      : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
                  }`}
                >
                  <div className="flex items-center">
                    <svg className="w-5 h-5 mr-2" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4" />
                    </svg>
                    Camp Volunteering ({activeCamps.length})
                  </div>
                </button>
                <button
                  onClick={() => setSelectedTab('diseases')}
                  className={`py-4 px-1 border-b-2 font-medium text-sm transition-colors ${
                    selectedTab === 'diseases'
                      ? 'border-purple-500 text-purple-600'
                      : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
                  }`}
                >
                  <div className="flex items-center">
                    <svg className="w-5 h-5 mr-2" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" d="M3 5a2 2 0 012-2h3.28a1 1 0 01.948.684l1.498 4.493a1 1 0 01-.502 1.21l-2.257 1.13a11.042 11.042 0 005.516 5.516l1.13-2.257a1 1 0 011.21-.502l4.493 1.498a1 1 0 01.684.949V19a2 2 0 01-2 2h-1C9.716 21 3 14.284 3 6V5z" />
                    </svg>
                    Disease Follow-up ({diseaseTasks.length})
                  </div>
                </button>
              </nav>
            </div>
          </div>

          {/* Content based on selected tab */}
          {selectedTab === 'camps' ? (
            <div>
              <div className="mb-6 bg-blue-50 border border-blue-200 rounded-lg p-4">
                <div className="flex items-center">
                  <svg className="w-5 h-5 text-blue-600 mr-3" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
                  </svg>
                  <div className="text-blue-800">
                    <div className="font-medium">Camp Volunteering Tasks</div>
                    <div className="text-sm">Help promote health camps and bring people for medical checkups. Earn ₹30 for each person you successfully bring to the camp.</div>
                  </div>
                </div>
              </div>
              
              <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
                {activeCamps.map((camp) => (
                  <CampCard key={camp.id} camp={camp} />
                ))}
              </div>
            </div>
          ) : (
            <div>
              <div className="mb-6 bg-purple-50 border border-purple-200 rounded-lg p-4">
                <div className="flex items-center">
                  <svg className="w-5 h-5 text-purple-600 mr-3" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
                  </svg>
                  <div className="text-purple-800">
                    <div className="font-medium">Disease Follow-up Survey Tasks</div>
                    <div className="text-sm">Contact patients who were treated for diseases to verify their recovery status. Earn ₹20 for completing 5 calls.</div>
                  </div>
                </div>
              </div>
              
              <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
                {diseaseTasks.map((task) => (
                  <DiseaseTaskCard key={task.id} task={task} />
                ))}
              </div>
            </div>
          )}

          <DetailsModal />
        </div>
      </div>
    </div>
  );
}
