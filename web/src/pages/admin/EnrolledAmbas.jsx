import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";

export default function EnrolledAmbas() {
  const navigate = useNavigate();
  const [selectedFilter, setSelectedFilter] = useState("all");
  const [searchTerm, setSearchTerm] = useState("");
  const [currentDate, setCurrentDate] = useState(new Date());

  // Update current time every minute for real-time status updates
  useEffect(() => {
    const timer = setInterval(() => {
      setCurrentDate(new Date());
    }, 60000); // Update every minute
    return () => clearInterval(timer);
  }, []);

  // Function to calculate status based on current date vs due date
  const getTaskStatus = (dueDate) => {
    const today = new Date();
    const due = new Date(dueDate);
    
    // Set time to start of day for accurate comparison
    today.setHours(0, 0, 0, 0);
    due.setHours(0, 0, 0, 0);
    
    if (due < today) {
      return 'expired';
    } else {
      return 'active';
    }
  };

  // Mock data for enrolled ambassadors with calculated status
  const [enrolledAmbassadors] = useState([
    {
      id: "AMB-001",
      name: "Rajesh Kumar",
      phone: "+91-9876543210",
      profileImage: null,
      district: "Kollam",
      taskType: "camp",
      taskId: "CAMP-001",
      taskName: "Kollam Health Camp",
      taskDescription: "Promote health camp and bring people for checkups",
      enrolledDate: "2025-09-18",
      dueDate: "2025-09-22",
      priority: "high"
    },
    {
      id: "AMB-002", 
      name: "Priya Nair",
      phone: "+91-9876543211",
      profileImage: null,
      district: "Thiruvananthapuram",
      taskType: "disease",
      taskId: "TASK-001",
      taskName: "Dengue Follow-up Survey",
      taskDescription: "Contact 5 dengue patients for recovery verification",
      enrolledDate: "2025-09-17",
      dueDate: "2025-09-25",
      priority: "high"
    },
    {
      id: "AMB-003",
      name: "Suresh Pillai",
      phone: "+91-9876543212",
      profileImage: null,
      district: "Ernakulam",
      taskType: "camp",
      taskId: "CAMP-003",
      taskName: "Ernakulam Wellness Camp", 
      taskDescription: "Bring migrant workers to wellness camp",
      enrolledDate: "2025-09-16",
      dueDate: "2025-09-30",
      priority: "medium"
    },
    {
      id: "AMB-004",
      name: "Meera Devi",
      phone: "+91-9876543213",
      profileImage: null,
      district: "Kollam",
      taskType: "disease",
      taskId: "TASK-002",
      taskName: "Malaria Recovery Check",
      taskDescription: "Follow-up calls for malaria patients",
      enrolledDate: "2025-09-15",
      dueDate: "2025-09-18", // This will be expired
      priority: "medium"
    },
    {
      id: "AMB-005",
      name: "Anil Jose",
      phone: "+91-9876543214",
      profileImage: null,
      district: "Thiruvananthapuram",
      taskType: "camp", 
      taskId: "CAMP-002",
      taskName: "Thiruvananthapuram Medical Camp",
      taskDescription: "Health screening camp promotion",
      enrolledDate: "2025-09-19",
      dueDate: "2025-09-27",
      priority: "high"
    },
    {
      id: "AMB-006",
      name: "Kavitha Menon",
      phone: "+91-9876543215",
      profileImage: null,
      district: "Ernakulam",
      taskType: "disease",
      taskId: "TASK-003",
      taskName: "Typhoid Recovery Survey",
      taskDescription: "Contact typhoid patients for recovery status",
      enrolledDate: "2025-09-18",
      dueDate: "2025-09-26",
      priority: "medium"
    },
    {
      id: "AMB-007",
      name: "Ravi Kumar",
      phone: "+91-9876543216",
      profileImage: null,
      district: "Kollam",
      taskType: "camp",
      taskId: "CAMP-001",
      taskName: "Kollam Health Camp",
      taskDescription: "Promote health camp and bring people for checkups",
      enrolledDate: "2025-09-10",
      dueDate: "2025-09-15", // This will be expired
      priority: "low"
    }
  ]);

  // Add calculated status to each ambassador
  const ambassadorsWithStatus = enrolledAmbassadors.map(ambassador => ({
    ...ambassador,
    status: getTaskStatus(ambassador.dueDate)
  }));

  // Filter ambassadors based on selected filter and search term
  const filteredAmbassadors = ambassadorsWithStatus.filter(ambassador => {
    const matchesFilter = selectedFilter === "all" || 
                         selectedFilter === ambassador.status ||
                         selectedFilter === ambassador.taskType;
    
    const matchesSearch = ambassador.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
                         ambassador.id.toLowerCase().includes(searchTerm.toLowerCase()) ||
                         ambassador.taskName.toLowerCase().includes(searchTerm.toLowerCase());
    
    return matchesFilter && matchesSearch;
  });

  // Get statistics with real-time calculations
  const getStats = () => {
    const total = ambassadorsWithStatus.length;
    const active = ambassadorsWithStatus.filter(a => a.status === 'active').length;
    const expired = ambassadorsWithStatus.filter(a => a.status === 'expired').length;
    const camps = ambassadorsWithStatus.filter(a => a.taskType === 'camp').length;
    const diseases = ambassadorsWithStatus.filter(a => a.taskType === 'disease').length;
    
    return { total, active, expired, camps, diseases };
  };

  const stats = getStats();

  const getStatusColor = (status) => {
    switch (status) {
      case 'active': return 'bg-green-100 text-green-800 border-green-200';
      case 'expired': return 'bg-red-100 text-red-800 border-red-200';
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

  const getDaysUntilDue = (dueDate) => {
    const today = new Date();
    const due = new Date(dueDate);
    const diffTime = due - today;
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
    
    if (diffDays < 0) return { text: `${Math.abs(diffDays)} days ago`, color: 'text-red-600' };
    if (diffDays === 0) return { text: 'Due today', color: 'text-orange-600' };
    if (diffDays === 1) return { text: 'Due tomorrow', color: 'text-yellow-600' };
    return { text: `${diffDays} days left`, color: 'text-green-600' };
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
                <h1 className="text-3xl font-bold text-gray-800 mb-2">Enrolled Ambassadors</h1>
                <p className="text-lg text-gray-600">Track ambassadors who have enrolled for tasks</p>
              </div>
              
              <div className="bg-white rounded-xl p-4 shadow-md border border-gray-200">
                <div className="text-sm text-gray-500">Total Enrolled</div>
                <div className="text-2xl font-bold text-blue-600">{stats.total}</div>
              </div>
            </div>
          </div>

          {/* Statistics Cards */}
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-5 gap-6 mb-8">
            <StatCard 
              title="Total Enrolled" 
              value={stats.total} 
              color="text-blue-600"
              icon={<svg className="w-6 h-6" fill="currentColor" viewBox="0 0 24 24"><path d="M12 4.5C7 4.5 2.73 7.61 1 12c1.73 4.39 6 7.5 11 7.5s9.27-3.11 11-7.5c-1.73-4.39-6-7.5-11-7.5zM12 17c-2.76 0-5-2.24-5-5s2.24-5 5-5 5 2.24 5 5-2.24 5-5 5zm0-8c-1.66 0-3 1.34-3 3s1.34 3 3 3 3-1.34 3-3-1.34-3-3-3z"/></svg>}
            />
            <StatCard 
              title="Active Tasks" 
              value={stats.active} 
              color="text-green-600"
              icon={<svg className="w-6 h-6" fill="currentColor" viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/></svg>}
            />
            <StatCard 
              title="Expired Tasks" 
              value={stats.expired} 
              color="text-red-600"
              icon={<svg className="w-6 h-6" fill="currentColor" viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-2h2v2zm0-4h-2V7h2v6z"/></svg>}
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
                    placeholder="Search by name, ID, or task..."
                    value={searchTerm}
                    onChange={(e) => setSearchTerm(e.target.value)}
                    className="w-full pl-10 pr-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                  />
                </div>
              </div>
              
              <div className="flex gap-2 flex-wrap">
                {[
                  { key: 'all', label: 'All', color: 'bg-gray-100 text-gray-800' },
                  { key: 'active', label: 'Active', color: 'bg-green-100 text-green-800' },
                  { key: 'expired', label: 'Expired', color: 'bg-red-100 text-red-800' },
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

          {/* Ambassadors Grid */}
          <div className="grid grid-cols-1 lg:grid-cols-2 xl:grid-cols-3 gap-6">
            {filteredAmbassadors.map((ambassador) => {
              const dueInfo = getDaysUntilDue(ambassador.dueDate);
              
              return (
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
                        <span className={`px-3 py-1 rounded-full text-xs font-semibold border ${getStatusColor(ambassador.status)}`}>
                          {ambassador.status.charAt(0).toUpperCase() + ambassador.status.slice(1)}
                        </span>
                      </div>
                    </div>

                    {/* Contact Info */}
                    <div className="flex items-center text-gray-600 mb-4">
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
                      <div className="flex items-center justify-between mb-3">
                        <div className="flex items-center space-x-2">
                          <div className={`p-2 rounded-lg ${ambassador.taskType === 'camp' ? 'bg-purple-100 text-purple-600' : 'bg-orange-100 text-orange-600'}`}>
                            {getTaskTypeIcon(ambassador.taskType)}
                          </div>
                          <div>
                            <h4 className="font-semibold text-gray-800">{ambassador.taskName}</h4>
                            <p className="text-xs text-gray-500">{ambassador.taskId}</p>
                          </div>
                        </div>
                      </div>
                      
                      <p className="text-sm text-gray-600">{ambassador.taskDescription}</p>
                    </div>

                    {/* Dates */}
                    <div className="grid grid-cols-2 gap-4 text-sm">
                      <div>
                        <span className="text-gray-500">Enrolled:</span>
                        <div className="font-medium text-gray-800">
                          {new Date(ambassador.enrolledDate).toLocaleDateString('en-IN')}
                        </div>
                      </div>
                      <div>
                        <span className="text-gray-500">Due Date:</span>
                        <div className={`font-medium ${dueInfo.color}`}>
                          {new Date(ambassador.dueDate).toLocaleDateString('en-IN')}
                        </div>
                        <div className={`text-xs ${dueInfo.color}`}>
                          {dueInfo.text}
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              );
            })}
          </div>

          {/* Empty State */}
          {filteredAmbassadors.length === 0 && (
            <div className="text-center py-12">
              <div className="w-24 h-24 mx-auto mb-4 bg-gray-100 rounded-full flex items-center justify-center">
                <svg className="w-12 h-12 text-gray-400" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" d="M12 4.5C7 4.5 2.73 7.61 1 12c1.73 4.39 6 7.5 11 7.5s9.27-3.11 11-7.5c-1.73-4.39-6-7.5-11-7.5zM12 17c-2.76 0-5-2.24-5-5s2.24-5 5-5 5 2.24 5 5-2.24 5-5 5zm0-8c-1.66 0-3 1.34-3 3s1.34 3 3 3 3-1.34 3-3-1.34-3-3-3z" />
                </svg>
              </div>
              <h3 className="text-lg font-medium text-gray-900 mb-2">No ambassadors found</h3>
              <p className="text-gray-500">Try adjusting your search or filter criteria.</p>
            </div>
          )}

        </div>
      </div>
    </div>
  );
}
