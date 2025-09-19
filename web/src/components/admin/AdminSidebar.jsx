import React from "react";
import { NavLink } from "react-router-dom";

// Professional icons with updated colors for light sidebar
function DashboardIcon({ active }) {
  return (
    <svg
      className="w-6 h-6"
      fill="none"
      viewBox="0 0 24 24"
      stroke={active ? "#2563eb" : "#6b7280"}
      strokeWidth={2}
    >
      <path
        strokeLinecap="round"
        strokeLinejoin="round"
        d="M3 13h8V3H3v10zm0 8h8v-6H3v6zm10 0h8v-10h-8v10zm0-18v6h8V3h-8z"
      />
    </svg>
  );
}

function HeatmapIcon({ active }) {
  return (
    <svg
      className="w-6 h-6"
      fill="none"
      viewBox="0 0 24 24"
      stroke={active ? "#2563eb" : "#6b7280"}
      strokeWidth={2}
    >
      <path
        strokeLinecap="round"
        strokeLinejoin="round"
        d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"
      />
    </svg>
  );
}

function CampIcon({ active }) {
  return (
    <svg
      className="w-6 h-6"
      fill="none"
      viewBox="0 0 24 24"
      stroke={active ? "#2563eb" : "#6b7280"}
      strokeWidth={2}
    >
      <path
        strokeLinecap="round"
        strokeLinejoin="round"
        d="M19 14l-7 7m0 0l-7-7m7 7V3"
      />
      <path
        strokeLinecap="round"
        strokeLinejoin="round"
        d="M9 12l2 2 4-4"
      />
      <rect x="4" y="4" width="16" height="12" rx="2" />
    </svg>
  );
}

function TaskIcon({ active }) {
  return (
    <svg
      className="w-6 h-6"
      fill="none"
      viewBox="0 0 24 24"
      stroke={active ? "#2563eb" : "#6b7280"}
      strokeWidth={2}
    >
      <path
        strokeLinecap="round"
        strokeLinejoin="round"
        d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-6 9l2 2 4-4"
      />
    </svg>
  );
}

// Add Dashboard as the first nav item
const navItems = [
  { name: "Dashboard", path: "/admindash", icon: DashboardIcon },
  { name: "Heatmap", path: "/admin/heatmap", icon: HeatmapIcon },
  { name: "Camp", path: "/admin/camps", icon: CampIcon },
  { name: "Task Details", path: "/admin/tasks", icon: TaskIcon },
];

export default function AdminSidebar({ show, onClose, bgColor = "bg-gray-50" }) {
  if (!show) return null;

  return (
    <>
      {/* Overlay for mobile */}
      <div
        className="fixed inset-0 bg-black bg-opacity-40 z-40"
        onClick={onClose}
      ></div>
      <aside
        className={`fixed z-50 top-0 left-0 w-64 ${bgColor} h-full flex flex-col pt-8 transition-transform duration-200 shadow-lg border-r border-gray-200`}
        style={{ minHeight: "100vh" }}
      >
        <nav className="flex-1 px-6">
          <div className="flex justify-between items-center mb-8">
            <h2 className="text-lg font-semibold text-gray-700">Navigation</h2>
            <button
              className="text-gray-400 hover:text-gray-600 text-2xl transition-colors duration-200 hover:bg-gray-400 rounded-full w-8 h-8 flex items-center justify-center"
              onClick={onClose}
              aria-label="Close sidebar"
            >
              &times;
            </button>
          </div>
          
          <ul className="space-y-3">
            {navItems.map((item) => (
              <li key={item.path}>
                <NavLink
                  to={item.path}
                  className={({ isActive }) =>
                    `group flex items-center px-4 py-3 rounded-lg transition-all duration-200 font-medium ${
                      isActive
                        ? "bg-blue-100 text-blue-700 border-l-4 border-blue-500 shadow-sm"
                        : "text-gray-600 hover:bg-blue-50 hover:text-blue-600 hover:shadow-md"
                    }`
                  }
                  onClick={onClose}
                >
                  <span className={`mr-4 transition-all duration-200 group-hover:scale-110 group-hover:text-blue-500`}>
                    <item.icon active={window.location.pathname === item.path} />
                  </span>
                  <span className="transition-all duration-200 group-hover:font-semibold">
                    {item.name}
                  </span>
                </NavLink>
              </li>
            ))}
          </ul>
        </nav>
        
        {/* Footer Section with enhanced styling */}
        <div className="px-6 py-6 border-t border-gray-200 bg-white">
          <div className="text-xs text-gray-400 text-center font-medium">
            KERIS Admin Panel
          </div>
          <div className="text-xs text-gray-300 text-center mt-1">
            v2.0.1
          </div>
        </div>
      </aside>
    </>
  );
}