import React from "react";
import { useNavigate } from "react-router-dom";

// SVG icons (outline style)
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

const UserIcon = () => (
  <svg width="22" height="22" viewBox="0 0 22 22" fill="none">
    <circle cx="11" cy="7" r="4" stroke="#fff" strokeWidth="1.5" />
    <path d="M3.5 18c0-3.038 2.462-5.5 5.5-5.5h4c3.038 0 5.5 2.462 5.5 5.5" stroke="#fff" strokeWidth="1.5" />
  </svg>
);

export default function Navbar({ onMenuClick }) {
  const navigate = useNavigate();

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
        <div className="flex items-center gap-2 bg-white/10 rounded-full px-3 py-1">
          <UserIcon />
          <div className="text-white text-right">
            <div className="font-semibold leading-tight">Dr. Priya Nair</div>
            <div className="text-xs opacity-80">
              <span className="font-bold">DOCTOR</span>
              <span className="mx-1">·</span>
              General Medicine
            </div>
          </div>
        </div>
        <button
          className="ml-4 p-2 rounded-full hover:bg-white/10 transition"
          aria-label="Logout"
          onClick={() => navigate("/")}
        >
          <svg width="32" height="32" viewBox="0 0 32 32" fill="none">
  <path d="M18 10l4 4m0 0l-4 4m4-4H10" stroke="#fff" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
  <rect x="6" y="6" width="20" height="20" rx="4" stroke="#fff" strokeWidth="2"/>
</svg>
        </button>
      </div>
    </nav>
  );
}