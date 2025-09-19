import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";

export default function TaskDetails() {
  const navigate = useNavigate();
  const [currentTime, setCurrentTime] = useState(new Date());

  // Mock statistics data - can be replaced with real API calls
  const [stats, setStats] = useState({
    totalTasks: 24,
    activeTasks: 8,
    completedThisWeek: 12,
    activeAmbassadors: 15,
    pendingVerification: 5,
    totalAmbassadors: 32
  });

  // Update time every second for real-time display
  useEffect(() => {
    const timer = setInterval(() => {
      setCurrentTime(new Date());
    }, 1000);
    return () => clearInterval(timer);
  }, []);

  // Get Indian Standard Time
  const getIndianTime = () => {
    const now = new Date();
    return new Date(now.toLocaleString("en-US", {timeZone: "Asia/Kolkata"}));
  };

  const indianTime = getIndianTime();

  const options = [
    {
      name: "Available Tasks",
      description: "View and manage all available tasks for ambassadors.",
      icon: (
        <svg className="w-16 h-16 text-gray-600 group-hover:text-blue-600 transition-colors duration-300" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
          <rect x="3" y="5" width="18" height="14" rx="2" />
          <path strokeLinecap="round" strokeLinejoin="round" d="M8 3v4M16 3v4" />
        </svg>
      ),
      onClick: () => navigate("/admin/tasks/available")
    },
    {
      name: "Enrolled Ambassadors",
      description: "See all ambassadors enrolled for tasks and their status.",
      icon: (
        <svg className="w-16 h-16 text-gray-600 group-hover:text-green-600 transition-colors duration-300" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
          <circle cx="12" cy="7" r="4" />
          <path strokeLinecap="round" strokeLinejoin="round" d="M6 21v-2a4 4 0 014-4h0a4 4 0 014 4v2" />
        </svg>
      ),
      onClick: () => navigate("/admin/tasks/ambassadors")
    },
    {
      name: "Task Verification",
      description: "Verify completed tasks submitted by ambassadors.",
      icon: (
        <svg className="w-16 h-16 text-gray-600 group-hover:text-purple-600 transition-colors duration-300" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
          <path strokeLinecap="round" strokeLinejoin="round" d="M9 12l2 2 4-4" />
          <rect x="4" y="4" width="16" height="16" rx="2" />
        </svg>
      ),
      onClick: () => navigate("/admin/tasks/verification")
    },
  ];

  const StatCard = ({ title, value, icon, color, change }) => (
    <div className="bg-white rounded-xl shadow-md border border-gray-200 p-6 hover:shadow-lg hover:-translate-y-1 transition-all duration-300 group">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-sm text-gray-600 font-medium">{title}</p>
          <p className={`text-3xl font-bold text-${color}-600 mt-1 group-hover:text-${color}-700 transition-colors duration-300`}>{value}</p>
          {change && (
            <p className={`text-sm mt-1 ${change > 0 ? 'text-green-500' : 'text-red-500'}`}>
              {change > 0 ? '↗' : '↘'} {Math.abs(change)}% from last week
            </p>
          )}
        </div>
        <div className={`p-3 bg-${color}-50 rounded-full group-hover:bg-${color}-100 transition-colors duration-300`}>
          <div className={`text-${color}-600`}>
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
          
          {/* Header Section */}
          <div className="mb-8">
            <div className="flex justify-between items-center mb-4">
              <div>
                <h1 className="text-4xl font-bold text-gray-800 mb-2">
                  Task Management Center
                </h1>
                <p className="text-lg text-gray-600">
                  Comprehensive control panel for managing ambassador tasks and activities
                </p>
              </div>
              <div className="text-right bg-white rounded-xl p-4 shadow-md border border-gray-200">
                <div className="text-sm text-gray-500">Indian Standard Time (IST)</div>
                <div className="text-lg font-semibold text-blue-600">
                  {indianTime.toLocaleTimeString('en-IN', {
                    hour: '2-digit',
                    minute: '2-digit',
                    second: '2-digit',
                    hour12: true
                  })}
                </div>
                <div className="text-sm text-gray-500">
                  {indianTime.toLocaleDateString('en-IN', { 
                    weekday: 'long', 
                    year: 'numeric', 
                    month: 'long', 
                    day: 'numeric' 
                  })}
                </div>
              </div>
            </div>
            
            {/* Quick Stats Overview */}
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
              <StatCard 
                title="Total Tasks" 
                value={stats.totalTasks} 
                color="blue"
                change={8}
                icon={<svg className="w-6 h-6" fill="currentColor" viewBox="0 0 24 24"><path d="M19 3H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2zm-5 14H7v-2h7v2zm3-4H7v-2h10v2zm0-4H7V7h10v2z"/></svg>}
              />
              <StatCard 
                title="Active Tasks" 
                value={stats.activeTasks} 
                color="green"
                change={12}
                icon={<svg className="w-6 h-6" fill="currentColor" viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/></svg>}
              />
              <StatCard 
                title="Active Ambassadors" 
                value={stats.activeAmbassadors} 
                color="purple"
                change={3}
                icon={<svg className="w-6 h-6" fill="currentColor" viewBox="0 0 24 24"><path d="M16 4c0-1.11.89-2 2-2s2 .89 2 2-.89 2-2 2-2-.89-2-2zm4 18v-6h2.5l-2.54-7.63A1.999 1.999 0 0 0 18 7c-1.11 0-2 .89-2 2 0 .74.4 1.38 1 1.72V22h3zM12.5 11.5c.83 0 1.5-.67 1.5-1.5s-.67-1.5-1.5-1.5S11 9.17 11 10s.67 1.5 1.5 1.5zM5.5 6c1.11 0 2-.89 2-2s-.89-2-2-2-2 .89-2 2 .89 2 2 2zm2.5 16v-7H6V9.5C6 8.12 7.12 7 8.5 7h2c1.38 0 2.5 1.12 2.5 2.5V15H11v7H8z"/></svg>}
              />
              <StatCard 
                title="Pending Verifications" 
                value={stats.pendingVerification} 
                color="orange"
                change={-5}
                icon={<svg className="w-6 h-6" fill="currentColor" viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-2h2v2zm0-4h-2V7h2v6z"/></svg>}
              />
            </div>
          </div>

          {/* Quick Actions - Clean White Boxes */}
          <div>
            <h2 className="text-3xl font-semibold text-gray-800 mb-8 text-center">Quick Actions</h2>
            <div className="grid grid-cols-1 lg:grid-cols-3 gap-10">
              {options.map((opt) => (
                <button
                  key={opt.name}
                  onClick={opt.onClick}
                  className="bg-white hover:bg-gray-50 rounded-2xl shadow-lg hover:shadow-xl border border-gray-200 hover:border-gray-300 p-10 flex flex-col items-center transition-all duration-300 hover:-translate-y-2 focus:outline-none focus:ring-4 focus:ring-blue-300 group min-h-[300px]"
                >
                  {/* Icon */}
                  <div className="mb-8 group-hover:scale-110 transition-transform duration-300">
                    {opt.icon}
                  </div>
                  
                  {/* Title */}
                  <div className="text-2xl font-semibold text-gray-800 group-hover:text-gray-900 mb-6 text-center transition-colors duration-300">
                    {opt.name}
                  </div>
                  
                  {/* Description */}
                  <div className="text-gray-600 group-hover:text-gray-700 text-lg text-center leading-relaxed transition-colors duration-300">
                    {opt.description}
                  </div>
                  
                  {/* Action Arrow */}
                  <div className="mt-8 opacity-0 group-hover:opacity-100 transition-all duration-300">
                    <svg className="w-6 h-6 text-blue-500" fill="none" stroke="currentColor" strokeWidth={2} viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" d="M13 7l5 5m0 0l-5 5m5-5H6" />
                    </svg>
                  </div>
                </button>
              ))}
            </div>
          </div>

        </div>
      </div>
    </div>
  );
}
