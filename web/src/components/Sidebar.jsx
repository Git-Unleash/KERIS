import React from "react";
import { NavLink } from "react-router-dom";

// SVG outline icons for sidebar
const DashboardIcon = () => (
  <svg width="22" height="22" fill="none" viewBox="0 0 22 22">
    <rect x="3" y="11" width="6" height="8" rx="2" stroke="#1E88E5" strokeWidth="1.5"/>
    <rect x="13" y="3" width="6" height="16" rx="2" stroke="#1E88E5" strokeWidth="1.5"/>
  </svg>
);
const UserIcon = () => (
  <svg width="22" height="22" fill="none" viewBox="0 0 22 22">
    <circle cx="11" cy="7" r="4" stroke="#666" strokeWidth="1.5" />
    <path d="M3.5 18c0-3.038 2.462-5.5 5.5-5.5h4c3.038 0 5.5 2.462 5.5 5.5" stroke="#666" strokeWidth="1.5" />
  </svg>
);
const CalendarIcon = () => (
  <svg width="22" height="22" fill="none" viewBox="0 0 22 22">
    <rect x="3" y="6" width="16" height="13" rx="3" stroke="#666" strokeWidth="1.5" />
    <path d="M7 3v3M15 3v3" stroke="#666" strokeWidth="1.5" strokeLinecap="round" />
  </svg>
);
const StethoscopeIcon = () => (
  <svg width="22" height="22" fill="none" viewBox="0 0 22 22">
    <path d="M6 4v5a5 5 0 0010 0V4" stroke="#666" strokeWidth="1.5" />
    <circle cx="17" cy="15" r="2" stroke="#666" strokeWidth="1.5" />
    <path d="M17 17v1a4 4 0 01-8 0v-1" stroke="#666" strokeWidth="1.5" />
  </svg>
);
const PrescriptionIcon = () => (
  <svg width="22" height="22" fill="none" viewBox="0 0 22 22">
    <rect x="4" y="4" width="14" height="14" rx="2" stroke="#666" strokeWidth="1.5"/>
    <path d="M8 8h6M8 12h4" stroke="#666" strokeWidth="1.5" strokeLinecap="round"/>
  </svg>
);
const RecordsIcon = () => (
  <svg width="22" height="22" fill="none" viewBox="0 0 22 22">
    <rect x="4" y="4" width="14" height="14" rx="2" stroke="#666" strokeWidth="1.5"/>
    <path d="M8 8h6M8 12h6" stroke="#666" strokeWidth="1.5" strokeLinecap="round"/>
  </svg>
);
const ProfileIcon = () => (
  <svg width="22" height="22" fill="none" viewBox="0 0 22 22">
    <circle cx="11" cy="7" r="4" stroke="#666" strokeWidth="1.5" />
    <path d="M3.5 18c0-3.038 2.462-5.5 5.5-5.5h4c3.038 0 5.5 2.462 5.5 5.5" stroke="#666" strokeWidth="1.5" />
  </svg>
);

export default function Sidebar({ open, onClose }) {
  return (
    <aside
      className={`fixed top-0 left-0 h-full w-[270px] bg-white shadow-lg z-50 transition-transform duration-300 ${
        open ? "translate-x-0" : "-translate-x-full"
      }`}
      style={{ minHeight: "100vh" }}
      aria-label="Sidebar"
    >
      <div className="flex items-center px-6 py-5 border-b border-[#eee]">
        <span className="mr-3">
          <svg width="40" height="40" viewBox="0 0 40 40" fill="none">
            <rect x="0" y="0" width="40" height="40" rx="12" fill="#2196F3" opacity="0.15"/>
            <path d="M20 34s-9.5-7.7-13.2-12.1C3.1 19.1 2 16.7 2 14.1 2 9.1 6.1 5 11.1 5c2.6 0 5.1 1.2 6.7 3.2C19.9 6.2 22.4 5 25 5c5 0 9.1 4.1 9.1 9.1 0 2.6-1.1 5-4.8 7.8C29.5 26.3 20 34 20 34z" stroke="#1E88E5" strokeWidth="2" fill="none" strokeLinejoin="round"/>
          </svg>
        </span>
        <div>
          <span className="block text-[#1E88E5] font-bold text-2xl leading-tight">KERIS</span>
          <span className="block text-[#666] text-sm -mt-1">Kerala E-health</span>
        </div>
        <button className="ml-auto text-2xl text-[#666] focus:outline-none" aria-label="Close sidebar" onClick={onClose}>
          ×
        </button>
      </div>
      <div className="px-4 py-6">
        <div className="text-[#222] font-bold text-lg mb-4">Navigation</div>
        <nav className="flex flex-col gap-2">
          <NavLink to="/doctor/dashboard" className={({ isActive }) =>
            `flex items-center gap-3 px-4 py-3 rounded-lg font-semibold text-base transition ${
              isActive ? "bg-[#1E88E5] text-white shadow" : "text-[#666] hover:bg-[#F5F5F5]"
            }`
          }>
            <DashboardIcon />
            Dashboard
          </NavLink>
          <NavLink to="/doctor/patient-details" className="flex items-center gap-3 px-4 py-3 rounded-lg text-[#666] hover:bg-[#F5F5F5] font-semibold text-base">
            <UserIcon />
            My Patients
          </NavLink>
          <NavLink to="/doctor/appointments" className="flex items-center gap-3 px-4 py-3 rounded-lg text-[#666] hover:bg-[#F5F5F5] font-semibold text-base">
            <CalendarIcon />
            Appointments
          </NavLink>
          <NavLink to="/doctor/consultations" className="flex items-center gap-3 px-4 py-3 rounded-lg text-[#666] hover:bg-[#F5F5F5] font-semibold text-base">
            <StethoscopeIcon />
            Consultations
          </NavLink>
          
          <NavLink to="/doctor/profile" className="flex items-center gap-3 px-4 py-3 rounded-lg text-[#666] hover:bg-[#F5F5F5] font-semibold text-base">
            <ProfileIcon />
            My Profile
          </NavLink>
        </nav>
      </div>
    </aside>
  );
}