import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";

function HeartIcon() {
  return (
    <svg width="28" height="28" fill="none" viewBox="0 0 24 24" stroke="white" strokeWidth={2}>
      <path
        strokeLinecap="round"
        strokeLinejoin="round"
        d="M16.5 3.75A5.25 5.25 0 0122 9c0 7-10 11-10 11S2 16 2 9a5.25 5.25 0 015.5-5.25c1.61 0 3.04.76 4 1.97A5.25 5.25 0 0116.5 3.75z"
      />
    </svg>
  );
}

function UserIcon() {
  return (
    <svg width="24" height="24" fill="none" viewBox="0 0 24 24" stroke="white" strokeWidth={2}>
      <path
        strokeLinecap="round"
        strokeLinejoin="round"
        d="M15.75 7.5a3.75 3.75 0 11-7.5 0 3.75 3.75 0 017.5 0zM4.5 19.5a7.5 7.5 0 1115 0v.75a.75.75 0 01-.75.75h-13.5a.75.75 0 01-.75-.75v-.75z"
      />
    </svg>
  );
}

function LogoutIcon() {
  return (
    <svg width="24" height="24" fill="none" viewBox="0 0 24 24" stroke="white" strokeWidth={2}>
      <path
        strokeLinecap="round"
        strokeLinejoin="round"
        d="M15.75 9V5.25A2.25 2.25 0 0013.5 3h-6A2.25 2.25 0 005.25 5.25v13.5A2.25 2.25 0 007.5 21h6a2.25 2.25 0 002.25-2.25V15M18 12h-9m0 0l3-3m-3 3l3 3"
      />
    </svg>
  );
}

function MenuIcon() {
  return (
    <svg width="28" height="28" fill="none" viewBox="0 0 24 24" stroke="white" strokeWidth={2}>
      <path strokeLinecap="round" strokeLinejoin="round" d="M4 6h16M4 12h16M4 18h16" />
    </svg>
  );
}

function ChevronDownIcon() {
  return (
    <svg width="16" height="16" fill="none" viewBox="0 0 24 24" stroke="white" strokeWidth={2}>
      <path strokeLinecap="round" strokeLinejoin="round" d="M19.5 8.25l-7.5 7.5-7.5-7.5" />
    </svg>
  );
}

export default function AdminNavbar({ onMenuClick }) {
  const [showUserDropdown, setShowUserDropdown] = useState(false);
  const navigate = useNavigate();

  // Get user info from sessionStorage
  const userEmail = sessionStorage.getItem('user_email') || 'admin@keris.gov.in';
  const userRole = sessionStorage.getItem('user_role') || 'admin';

  // Extract first name from email or use default
  const userName = userEmail.split('@')[0] || 'Admin';
  const displayName = userName.charAt(0).toUpperCase() + userName.slice(1);

  const handleLogout = () => {
    // Clear session data
    sessionStorage.removeItem('access_token');
    sessionStorage.removeItem('user_email');
    sessionStorage.removeItem('user_role');
    sessionStorage.removeItem('user_district');
    navigate('/');
  };

  const toggleUserDropdown = () => {
    setShowUserDropdown(!showUserDropdown);
  };

  // Close dropdown when clicking outside
  useEffect(() => {
    const handleClickOutside = (event) => {
      if (showUserDropdown && !event.target.closest('.user-dropdown')) {
        setShowUserDropdown(false);
      }
    };
    document.addEventListener('mousedown', handleClickOutside);
    return () => {
      document.removeEventListener('mousedown', handleClickOutside);
    };
  }, [showUserDropdown]);

  return (
    <header className="w-full h-16 bg-blue-600 flex items-center px-6 shadow text-white relative z-50">
      {/* Hamburger menu always visible */}
      <button
        className="mr-4 hover:bg-blue-700 p-2 rounded-lg transition-colors"
        onClick={onMenuClick}
        aria-label="Open sidebar"
      >
        <MenuIcon />
      </button>
      
      {/* Logo and Brand */}
      <div className="flex items-center flex-1">
        <span className="flex items-center">
          <span className="mr-2">
            <HeartIcon />
          </span>
          <span className="text-2xl font-bold">KERIS</span>
        </span>
        <span className="ml-3 text-sm opacity-80 hidden sm:block">Kerala E-health</span>
      </div>
      
      {/* User Info and Actions */}
      <div className="flex items-center gap-4">
        {/* User Profile Section */}
        <div className="relative user-dropdown">
          <button
            onClick={toggleUserDropdown}
            className="flex items-center gap-2 hover:bg-blue-700 p-2 rounded-lg transition-colors"
          >
            <span className="bg-blue-700 rounded-full w-8 h-8 flex items-center justify-center text-lg">
              <UserIcon />
            </span>
            <span className="hidden md:block">{displayName}</span>
            <span className="bg-green-200 text-green-800 px-3 py-1 rounded-full text-xs ml-2 hidden sm:block">
              {userRole.toUpperCase()}
            </span>
            <ChevronDownIcon />
          </button>

          {/* User Dropdown Menu */}
          {showUserDropdown && (
            <div className="absolute right-0 mt-2 w-64 bg-white rounded-lg shadow-lg border border-gray-200 py-2">
              {/* User Info */}
              <div className="px-4 py-3 border-b border-gray-100">
                <div className="text-sm font-medium text-gray-900">{displayName}</div>
                <div className="text-sm text-gray-500">{userEmail}</div>
                <div className="text-xs text-blue-600 font-medium mt-1">{userRole.toUpperCase()} PANEL</div>
              </div>
              
              {/* Menu Items */}
              <div className="py-1">
                <button
                  onClick={() => {
                    setShowUserDropdown(false);
                    navigate('/admin/profile');
                  }}
                  className="w-full text-left px-4 py-2 text-sm text-gray-700 hover:bg-gray-100 flex items-center gap-2"
                >
                  <UserIcon />
                  <span>Profile Settings</span>
                </button>
                
                <button
                  onClick={() => {
                    setShowUserDropdown(false);
                    navigate('/admin/settings');
                  }}
                  className="w-full text-left px-4 py-2 text-sm text-gray-700 hover:bg-gray-100 flex items-center gap-2"
                >
                  <svg width="16" height="16" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.065 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.572 1.065c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.065-2.572c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065z" />
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
                  </svg>
                  <span>System Settings</span>
                </button>
                
                <div className="border-t border-gray-100 my-1"></div>
                
                <button
                  onClick={handleLogout}
                  className="w-full text-left px-4 py-2 text-sm text-red-600 hover:bg-red-50 flex items-center gap-2"
                >
                  <LogoutIcon />
                  <span>Logout</span>
                </button>
              </div>
            </div>
          )}
        </div>

        {/* Quick Logout Button (Hidden on Mobile) */}
        <button 
          className="ml-4 hover:bg-blue-700 p-2 rounded-lg transition-colors hidden lg:block" 
          onClick={handleLogout}
          title="Logout"
        >
          <LogoutIcon />
        </button>
      </div>
    </header>
  );
}