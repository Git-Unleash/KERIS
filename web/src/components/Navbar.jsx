import React, { useState } from "react";
import { useNavigate } from "react-router-dom";

// SVG Icons
const HeartIcon = () => (
  <svg width="32" height="32" viewBox="0 0 40 40" fill="none">
    <rect x="0" y="0" width="40" height="40" rx="12" fill="#2196F3" opacity="0.15"/>
    <path d="M20 34s-9.5-7.7-13.2-12.1C3.1 19.1 2 16.7 2 14.1 2 9.1 6.1 5 11.1 5c2.6 0 5.1 1.2 6.7 3.2C19.9 6.2 22.4 5 25 5c5 0 9.1 4.1 9.1 9.1 0 2.6-1.1 5-4.8 7.8C29.5 26.3 20 34 20 34z" stroke="#fff" strokeWidth="2" fill="none" strokeLinejoin="round"/>
  </svg>
);

const HamburgerIcon = () => (
  <svg width="32" height="32" viewBox="0 0 32 32" fill="none">
    <rect x="6" y="9" width="20" height="2.5" rx="1.25" fill="#fff" />
    <rect x="6" y="15" width="20" height="2.5" rx="1.25" fill="#fff" />
    <rect x="6" y="21" width="20" height="2.5" rx="1.25" fill="#fff" />
  </svg>
);

const UserIcon = ({ className }) => (
  <svg className={className} width="32" height="32" viewBox="0 0 32 32" fill="none">
    <circle cx="16" cy="12" r="6" stroke="#fff" strokeWidth="2" />
    <path d="M6 26c0-4 4-7 10-7s10 3 10 7" stroke="#fff" strokeWidth="2" />
  </svg>
);

export default function Navbar({ onMenuClick }) {
  const navigate = useNavigate();
  const [showProfile, setShowProfile] = useState(false);
  const profile = JSON.parse(localStorage.getItem("doctorProfile")) || {
    fullName: "Doctor",
    specialization: "",
    licenseNumber: "",
    hospital: ""
  };

  return (
    <nav
      className="fixed top-0 left-0 w-full flex items-center px-6"
      style={{
        background: "linear-gradient(90deg, #1E88E5 60%, #2196F3 100%)",
        height: 72,
        zIndex: 40,
      }}
      aria-label="KERIS Navigation"
    >
      <button
        className="mr-4 focus:outline-none focus-visible:ring-2 focus-visible:ring-white rounded"
        aria-label="Open menu"
        tabIndex={0}
        onClick={onMenuClick}
      >
        <HamburgerIcon />
      </button>
      <div className="flex items-center">
        <span className="mr-3" aria-hidden="true">
          <HeartIcon />
        </span>
        <div>
          <span className="block text-white font-bold text-2xl leading-tight" style={{ letterSpacing: 1 }}>KERIS</span>
          <span className="block text-white text-sm opacity-80 -mt-1">Kerala E-health</span>
        </div>
      </div>
      <div className="flex-1" />
      <div className="flex items-center gap-3">
        <div
          className="flex items-center gap-3 bg-[#3186d6] px-4 py-2 rounded-full shadow text-white cursor-pointer"
          onClick={() => setShowProfile(true)}
        >
          <span className="w-8 h-8 rounded-full bg-white/20 flex items-center justify-center">
            <UserIcon />
          </span>
          <div className="flex flex-col">
            <span className="font-semibold leading-tight">{profile.fullName}</span>
            <span className="flex items-center gap-2 text-xs opacity-80">
              <span className="bg-[#1E88E5] px-2 py-0.5 rounded-full font-bold text-white">DOCTOR</span>
              <span>·</span>
              <span>{profile.specialization}</span>
            </span>
          </div>
          <button
            className="ml-3 p-2 rounded-full hover:bg-white/10 transition"
            aria-label="Logout"
            onClick={e => {
              e.stopPropagation(); // Prevent modal from opening on logout click
              navigate("/");
            }}
          >
            <svg width="22" height="22" viewBox="0 0 22 22" fill="none">
              <path d="M12 7l4 4m0 0l-4 4m4-4H6" stroke="#fff" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
              <rect x="1" y="1" width="20" height="20" rx="4" stroke="#fff" strokeWidth="2"/>
            </svg>
          </button>
        </div>
        {showProfile && (
          <div className="fixed inset-0 bg-black bg-opacity-40 flex items-center justify-center z-50">
            <div className="bg-white rounded-xl shadow-lg p-8 max-w-md w-full relative">
              <button
                className="absolute top-3 right-4 text-[#1E88E5] text-2xl"
                onClick={() => setShowProfile(false)}
              >
                &times;
              </button>
              <h2 className="text-xl font-bold text-[#1E88E5] mb-4">Doctor Profile</h2>
              <div className="mb-2"><b>Full Name:</b> {profile.fullName}</div>
              <div className="mb-2"><b>License Number:</b> {profile.licenseNumber}</div>
              <div className="mb-2"><b>Specialization:</b> {profile.specialization}</div>
              <div className="mb-2"><b>Hospital:</b> {profile.hospital}</div>
            </div>
          </div>
        )}
      </div>
    </nav>
  );
}