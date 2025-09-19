import React from "react";
import { useNavigate } from "react-router-dom";

// Dummy stats for quick overview cards
const stats = [
  {
    label: "Active Alerts",
    value: 3,
    icon: (
      <svg className="w-6 h-6 text-red-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <circle cx="12" cy="12" r="10" strokeWidth={2} />
        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 8v4l2 2" />
      </svg>
    ),
    bg: "bg-red-50",
  },
  {
    label: "Camps Deployed",
    value: 5,
    icon: (
      <svg className="w-6 h-6 text-blue-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 14l-7 7m0 0l-7-7m7 7V3" />
      </svg>
    ),
    bg: "bg-blue-50",
  },
  {
    label: "Total Affected",
    value: 25,
    icon: (
      <svg className="w-6 h-6 text-yellow-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M13 16h-1v-4h-1m1-4h.01" />
        <circle cx="12" cy="12" r="10" strokeWidth={2} />
      </svg>
    ),
    bg: "bg-yellow-50",
  },
];

const alerts = [
  {
    disease: "COVID-19",
    status: "WARNING",
    statusColor: "bg-yellow-400 text-yellow-900",
    tag: "investigating",
    tagColor: "bg-yellow-400 text-yellow-900",
    location: "Kochi Industrial Zone, Ernakulam",
    affected: 12,
    reported: "20/01/2024",
  },
  {
    disease: "Dengue",
    status: "CRITICAL",
    statusColor: "bg-red-500 text-white",
    tag: "new",
    tagColor: "bg-red-500 text-white",
    location: "Thiruvananthapuram Port Area, Thiruvananthapuram",
    affected: 8,
    reported: "18/01/2024",
  },
  {
    disease: "Tuberculosis",
    status: "WARNING",
    statusColor: "bg-yellow-400 text-yellow-900",
    tag: "contained",
    tagColor: "bg-green-500 text-white",
    location: "Kozhikode Construction Sites, Kozhikode",
    affected: 5,
    reported: "22/01/2024",
  },
];

export default function Camp() {
  const navigate = useNavigate();

  return (
    <div className="max-w-4xl mx-auto mt-8 p-4">
      {/* Welcome Banner */}
      <div className="mb-8 bg-gradient-to-r from-blue-500 to-blue-700 rounded-xl p-6 flex items-center shadow">
        <svg className="w-14 h-14 text-white mr-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M16.5 3.75A5.25 5.25 0 0122 9c0 7-10 11-10 11S2 16 2 9a5.25 5.25 0 015.5-5.25c1.61 0 3.04.76 4 1.97A5.25 5.25 0 0116.5 3.75z" />
        </svg>
        <div>
          <div className="text-white text-2xl font-bold">Camp Management</div>
          <div className="text-blue-100 mt-1">Monitor, deploy, and track disease response camps in real time.</div>
        </div>
      </div>

      {/* Quick Stats */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
        {stats.map((stat, idx) => (
          <div key={idx} className={`rounded-xl shadow flex items-center p-5 ${stat.bg}`}>
            <div className="mr-4">{stat.icon}</div>
            <div>
              <div className="text-lg font-bold">{stat.value}</div>
              <div className="text-gray-500 text-sm">{stat.label}</div>
            </div>
          </div>
        ))}
      </div>

      {/* Alerts */}
      <div className="bg-white rounded-xl border border-gray-200 p-6">
        <div className="mb-6">
          <div className="text-2xl font-bold text-gray-800 mb-1">
            Real-time Disease Alerts
          </div>
          <div className="text-gray-500 text-base">
            Recent disease surveillance notifications
          </div>
        </div>
        <div className="space-y-6">
          {alerts.map((alert, idx) => (
            <div
              key={idx}
              className="bg-white rounded-xl border border-gray-200 px-6 py-5 flex flex-col md:flex-row md:items-center md:justify-between shadow-sm hover:shadow-lg transition-shadow duration-200"
            >
              <div className="flex-1">
                <div className="flex items-center gap-3 mb-2">
                  <span className="text-lg font-bold text-gray-900">{alert.disease}</span>
                  <span className={`text-xs font-semibold px-3 py-1 rounded-full ${alert.statusColor}`}>
                    {alert.status}
                  </span>
                </div>
                <div className="flex items-center gap-2 mb-1">
                  <span className="w-3 h-3 rounded-full bg-red-500 inline-block"></span>
                  <span className="text-gray-700">{alert.location} • {alert.affected} affected</span>
                </div>
                <div className="text-gray-400 text-sm">
                  Reported: {alert.reported}
                </div>
              </div>
              <div className="flex flex-row md:flex-col gap-3 mt-4 md:mt-0 md:ml-6 items-end md:items-end">
                <span className={`text-xs font-semibold px-3 py-1 rounded-full ${alert.tagColor} capitalize`}>
                  {alert.tag}
                </span>
                <button
                  className="bg-blue-500 hover:bg-blue-600 text-white font-semibold px-5 py-2 rounded-lg transition-colors text-sm shadow"
                  onClick={() => navigate("/admin/deploycamp")}
                >
                  Deploy Camp
                </button>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* Footer */}
      <footer className="mt-12 text-center text-gray-400 text-xs">
        &copy; 2024 KERIS Health Surveillance. All rights reserved.
      </footer>
    </div>
  );
}