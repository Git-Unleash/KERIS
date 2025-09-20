import React from "react";
import { useNavigate } from "react-router-dom";

// Dummy stats for quick overview cards
const stats = [
  {
    label: "Active Alerts",
    value: 3,
    icon: (
      <svg className="w-6 h-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 9v2m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
      </svg>
    ),
    change: "+2 from yesterday",
    changeType: "increase"
  },
  {
    label: "Camps Deployed",
    value: 5,
    icon: (
      <svg className="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4" />
      </svg>
    ),
    change: "2 new this week",
    changeType: "neutral"
  },
  {
    label: "Total Affected",
    value: 25,
    icon: (
      <svg className="w-6 h-6 text-amber-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z" />
      </svg>
    ),
    change: "-3 from last month",
    changeType: "decrease"
  },
];

// Updated alerts with location breakdown and dynamic priority calculation
const alertsData = [
  {
    disease: "COVID-19",
    locations: [
      { name: "Kochi Industrial Zone", affected: 12 },
      { name: "Ernakulam Port Area", affected: 8 },
      { name: "Kakkanad IT Hub", affected: 5 }
    ],
    tag: "investigating",
    tagColor: "bg-amber-600 text-white"
  },
  {
    disease: "Dengue",
    locations: [
      { name: "Thiruvananthapuram Port Area", affected: 15 },
      { name: "Vellayani Lake Area", affected: 7 },
      { name: "Technopark Campus", affected: 3 }
    ],
    tag: "new",
    tagColor: "bg-red-600 text-white"
  },
  {
    disease: "Tuberculosis",
    locations: [
      { name: "Kozhikode Construction Sites", affected: 6 },
      { name: "Beypore Industrial Area", affected: 4 },
      { name: "Calicut Medical College", affected: 2 }
    ],
    tag: "contained",
    tagColor: "bg-green-600 text-white"
  },
];

// Function to calculate priority and status based on total affected count
const calculateAlertStatus = (totalAffected) => {
  if (totalAffected >= 20) {
    return {
      status: "CRITICAL",
      statusColor: "text-red-700 bg-red-50 border-red-300",
      priority: "high",
      priorityColor: "bg-red-500"
    };
  } else if (totalAffected >= 10) {
    return {
      status: "WARNING",
      statusColor: "text-amber-700 bg-amber-50 border-amber-300",
      priority: "medium", 
      priorityColor: "bg-amber-500"
    };
  } else {
    return {
      status: "MONITORING",
      statusColor: "text-blue-700 bg-blue-50 border-blue-300",
      priority: "low",
      priorityColor: "bg-blue-500"
    };
  }
};

// Process alerts with calculated priorities
const alerts = alertsData.map(alert => {
  const totalAffected = alert.locations.reduce((sum, location) => sum + location.affected, 0);
  const statusData = calculateAlertStatus(totalAffected);
  
  return {
    ...alert,
    totalAffected,
    ...statusData
  };
}).sort((a, b) => b.totalAffected - a.totalAffected); // Sort by priority (highest affected first)

export default function Camp() {
  const navigate = useNavigate();

  return (
    <div className="min-h-screen bg-gray-50">
      <div className="max-w-7xl mx-auto px-4 py-6">
        
        {/* Enhanced Header */}
        <div className="mb-8">
          <div className="bg-white shadow-md border border-gray-200 rounded-lg">
            <div className="px-8 py-6">
              <div className="flex items-center justify-between">
                <div className="flex items-center">
                  <div className="bg-blue-600 p-4 rounded-lg mr-5 shadow-sm">
                    <svg className="w-8 h-8 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4" />
                    </svg>
                  </div>
                  <div>
                    <h1 className="text-3xl font-bold text-gray-900 mb-1">Camp Management System</h1>
                    <p className="text-gray-600">Health surveillance and emergency response coordination</p>
                  </div>
                </div>
                <div className="flex items-center space-x-3">
                  <div className="flex items-center text-sm text-gray-500">
                    <div className="w-2 h-2 bg-green-500 rounded-full mr-2 animate-pulse"></div>
                    <span>System Active</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* Enhanced Stats Cards */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
          {stats.map((stat, idx) => (
            <div key={idx} className="bg-white border border-gray-200 shadow-md hover:shadow-lg transition-all duration-200 rounded-lg">
              <div className="p-6">
                <div className="flex items-center justify-between mb-4">
                  <div className="p-3 bg-gray-50 border border-gray-200 rounded-lg">
                    {stat.icon}
                  </div>
                  <div className={`text-xs px-3 py-1 font-medium rounded-full ${
                    stat.changeType === 'increase' ? 'text-red-600 bg-red-50 border border-red-200' : 
                    stat.changeType === 'decrease' ? 'text-green-600 bg-green-50 border border-green-200' : 
                    'text-gray-600 bg-gray-50 border border-gray-200'
                  }`}>
                    {stat.change}
                  </div>
                </div>
                <div className="text-3xl font-bold text-gray-900 mb-2">{stat.value}</div>
                <div className="text-sm font-medium text-gray-700">{stat.label}</div>
              </div>
            </div>
          ))}
        </div>

        {/* Enhanced Alerts Section */}
        <div className="bg-white border border-gray-200 shadow-md rounded-lg">
          <div className="border-b border-gray-200 px-8 py-5">
            <div className="flex items-center justify-between">
              <div>
                <h2 className="text-2xl font-bold text-gray-900">Active Disease Alerts</h2>
                <p className="text-sm text-gray-600 mt-1">Surveillance notifications sorted by severity and affected count</p>
              </div>
              <div className="flex items-center space-x-2 text-sm text-gray-500">
                <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15" />
                </svg>
                <span>Auto-refreshed • Last updated: 2 minutes ago</span>
              </div>
            </div>
          </div>
          
          <div className="divide-y divide-gray-200">
            {alerts.map((alert, idx) => (
              <div key={idx} className="p-8 hover:bg-gray-50 transition-colors duration-150">
                <div className="flex items-start justify-between">
                  {/* Alert Content */}
                  <div className="flex-1 min-w-0">
                    <div className="flex items-center mb-4">
                      <div className={`w-4 h-4 rounded-full mr-4 ${alert.priorityColor}`}></div>
                      <h3 className="text-2xl font-bold text-gray-900 mr-4">{alert.disease}</h3>
                      <span className={`inline-flex items-center px-3 py-1 text-sm font-semibold border rounded-md ${alert.statusColor}`}>
                        {alert.status}
                      </span>
                      <div className="ml-4 text-lg font-semibold text-gray-700">
                        Total: {alert.totalAffected} affected
                      </div>
                    </div>
                    
                    {/* Location Breakdown */}
                    <div className="mb-6">
                      <h4 className="text-sm font-semibold text-gray-700 mb-3 flex items-center">
                        <svg className="w-4 h-4 mr-2 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z" />
                          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 11a3 3 0 11-6 0 3 3 0 016 0z" />
                        </svg>
                        Affected Locations:
                      </h4>
                      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-3">
                        {alert.locations
                          .sort((a, b) => b.affected - a.affected) // Sort locations by affected count
                          .map((location, locIdx) => (
                          <div key={locIdx} className="bg-gray-50 border border-gray-200 rounded-lg p-4">
                            <div className="flex items-center justify-between">
                              <div className="flex-1 min-w-0">
                                <p className="text-sm font-medium text-gray-900 truncate">{location.name}</p>
                                <p className="text-xs text-gray-500 mt-1">Affected individuals</p>
                              </div>
                              <div className="ml-3 flex items-center">
                                <span className={`inline-flex items-center px-2.5 py-1 text-xs font-bold rounded-full ${
                                  location.affected >= 10 ? 'bg-red-100 text-red-800' :
                                  location.affected >= 5 ? 'bg-amber-100 text-amber-800' :
                                  'bg-blue-100 text-blue-800'
                                }`}>
                                  {location.affected}
                                </span>
                              </div>
                            </div>
                          </div>
                        ))}
                      </div>
                    </div>
                  </div>
                  
                  {/* Alert Actions */}
                  <div className="flex flex-col items-end space-y-3 ml-8">
                    <span className={`inline-flex items-center px-3 py-1 text-xs font-semibold rounded-md ${alert.tagColor}`}>
                      {alert.tag}
                    </span>
                    <button
                      onClick={() => navigate("/admin/deploycamp")}
                      className="inline-flex items-center px-6 py-3 border border-transparent text-sm font-semibold text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500 transition-all duration-200 rounded-lg shadow-sm hover:shadow-md"
                    >
                      <svg className="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                      </svg>
                      Deploy Camp
                    </button>
                  </div>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Enhanced Footer */}
        <footer className="mt-8 py-4 border-t border-gray-200">
          <div className="text-center text-sm text-gray-500">
            © 2024 KERIS Health Surveillance System. Government of Kerala Health Department.
          </div>
        </footer>
      </div>
    </div>
  );
}
