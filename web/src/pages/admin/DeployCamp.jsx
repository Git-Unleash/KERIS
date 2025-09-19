import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";

// SVG icon for all camps
const calendarIcon = (
  <svg className="w-6 h-6 text-blue-500 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
    <rect x="3" y="4" width="18" height="18" rx="2" strokeWidth={2} />
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M16 2v4M8 2v4M3 10h18" />
  </svg>
);

// Helper to get status based on date
function getCampStatus(start, end) {
  const today = new Date();
  const startDate = new Date(start);
  const endDate = new Date(end);

  if (today < startDate) {
    return { status: "UPCOMING", statusColor: "bg-blue-500" };
  } else if (today >= startDate && today <= endDate) {
    return { status: "ACTIVE", statusColor: "bg-green-500" };
  } else {
    return { status: "COMPLETED", statusColor: "bg-gray-400" };
  }
}

// Modal component for viewing camp details
function CampModal({ open, onClose, camp }) {
  if (!open || !camp) return null;

  return (
    <div className="fixed inset-0 z-[2000] flex items-center justify-center bg-black bg-opacity-40">
      <div className="bg-white rounded-xl shadow-xl max-w-lg w-full p-6 relative animate-fade-in">
        <button
          className="absolute top-3 right-3 text-gray-400 hover:text-gray-700 text-2xl"
          onClick={onClose}
          aria-label="Close"
        >
          &times;
        </button>
        <div className="mb-4 flex items-center gap-2">
          {camp.icon}
          <span className="text-xl font-bold text-gray-900">{camp.name}</span>
          <span className={`text-xs font-semibold px-3 py-1 rounded-full ${camp.statusColor} text-white`}>
            {camp.status}
          </span>
        </div>
        <div className="space-y-3">
          <div>
            <label className="block text-xs font-semibold text-gray-500">Camp Name</label>
            <div className="text-gray-800">{camp.name}</div>
          </div>
          <div>
            <label className="block text-xs font-semibold text-gray-500">Location</label>
            <div className="text-gray-800">{camp.location}</div>
          </div>
          <div>
            <label className="block text-xs font-semibold text-gray-500">Date</label>
            <div className="text-gray-800">{camp.startDate} to {camp.endDate}</div>
          </div>
          <div>
            <label className="block text-xs font-semibold text-gray-500">Registered</label>
            <div className="text-gray-800">{camp.registered}</div>
          </div>
          <div>
            <label className="block text-xs font-semibold text-gray-500">Doctors</label>
            <div className="text-gray-800">{camp.doctors}</div>
          </div>
          <div>
            <label className="block text-xs font-semibold text-gray-500">Diseases Targeted</label>
            <div className="flex flex-wrap gap-2 mt-1">
              {camp.diseases.map((d, i) => (
                <span
                  key={i}
                  className="inline-block bg-gray-100 text-gray-700 px-2 py-1 rounded-full text-xs font-medium"
                >
                  {d}
                </span>
              ))}
            </div>
          </div>
          <div>
            <label className="block text-xs font-semibold text-gray-500">Medical Supplies</label>
            <div className="flex flex-wrap gap-2 mt-1">
              {camp.supplies.map((s, i) => (
                <span
                  key={i}
                  className="inline-block bg-teal-100 text-teal-700 px-2 py-1 rounded-full text-xs font-medium"
                >
                  {s}
                </span>
              ))}
            </div>
          </div>
        </div>
        <div className="mt-6 flex justify-end gap-3">
          <button
            type="button"
            className="px-4 py-2 rounded-lg border border-gray-300 text-gray-700 hover:bg-gray-100 transition"
            onClick={onClose}
          >
            Close
          </button>
        </div>
      </div>
    </div>
  );
}

export default function DeployCamp() {
  const [camps, setCamps] = useState([]);
  const [modal, setModal] = useState({ open: false, camp: null });
  const navigate = useNavigate();

  useEffect(() => {
    const localCamps = JSON.parse(localStorage.getItem("keris_camps") || "[]");
    // Add icon property to each camp
    const campsWithIcon = localCamps.map(camp => ({
      ...camp,
      icon: calendarIcon,
    }));
    setCamps(campsWithIcon);
  }, []);

  const handleView = (camp, status, statusColor) => {
    setModal({ open: true, camp: { ...camp, status, statusColor } });
  };

  const handleDelete = (campId) => {
    if (window.confirm("Are you sure you want to delete this camp?")) {
      const updated = camps.filter((c) => c.id !== campId);
      setCamps(updated);
      localStorage.setItem("keris_camps", JSON.stringify(updated));
    }
  };

  return (
    <div className="max-w-5xl mx-auto mt-8 p-4">
      <div className="text-3xl font-bold text-blue-600 mb-1">Health Camps Management</div>
      <div className="text-gray-500 mb-6">
        Organize and manage health camps across Kerala districts
      </div>
      <button
        className="bg-blue-600 hover:bg-blue-700 text-white font-semibold px-6 py-3 rounded-lg mb-8 flex items-center text-lg transition-colors"
        onClick={() => navigate("/admin/createcamp")}
      >
        <span className="text-2xl mr-2">+</span> Create New Health Camp
      </button>
      <div className="bg-white rounded-xl border border-gray-200 p-6">
        <div className="text-xl font-bold text-gray-800 mb-1">Active Health Camps</div>
        <div className="text-gray-500 mb-6">
          Overview of all health camps and their current status
        </div>
        <div className="space-y-6">
          {camps.map((camp) => {
            const { status, statusColor } = getCampStatus(camp.startDate, camp.endDate);
            return (
              <div
                key={camp.id}
                className="bg-white rounded-2xl border border-gray-200 px-8 py-6 flex flex-col md:flex-row md:items-center md:justify-between shadow-sm hover:shadow-lg transition-shadow duration-200"
              >
                <div className="flex-1">
                  <div className="flex items-center gap-3 mb-2">
                    {calendarIcon}
                    <span className="text-2xl font-bold text-gray-900">{camp.name}</span>
                    <span className={`text-sm font-semibold px-3 py-1 rounded-full ${statusColor} text-white`}>
                      {status}
                    </span>
                  </div>
                  <div className="flex flex-wrap gap-x-10 gap-y-2 mb-3 mt-3 text-gray-600 text-base">
                    <div className="flex items-center min-w-[220px]">
                      <svg className="w-5 h-5 mr-2 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M17.657 16.657L13.414 12.414a4 4 0 10-1.414 1.414l4.243 4.243a1 1 0 001.414-1.414z" />
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 11a3 3 0 11-6 0 3 3 0 016 0z" />
                      </svg>
                      {camp.location}
                    </div>
                    <div className="flex items-center min-w-[220px]">
                      <svg className="w-5 h-5 mr-2 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <rect x="3" y="4" width="18" height="18" rx="2" strokeWidth={2} />
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M16 2v4M8 2v4M3 10h18" />
                      </svg>
                      {camp.startDate} to {camp.endDate}
                    </div>
                    <div className="flex items-center min-w-[180px]">
                      <svg className="w-5 h-5 mr-2 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M17 20h5v-2a4 4 0 00-4-4H6a4 4 0 00-4 4v2h5" />
                        <circle cx="9" cy="7" r="4" strokeWidth={2} />
                      </svg>
                      {camp.registered} registered
                    </div>
                    <div className="flex items-center min-w-[180px]">
                      <svg className="w-5 h-5 mr-2 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 7a2 2 0 11-4 0 2 2 0 014 0z" />
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M17 21v-2a4 4 0 00-3-3.87" />
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M7 21v-2a4 4 0 013-3.87" />
                      </svg>
                      {camp.doctors} doctors
                    </div>
                  </div>
                  <div className="mt-2 text-base font-semibold text-gray-800">Diseases Targeted:</div>
                  <div className="flex flex-wrap gap-2 mt-1 mb-2">
                    {camp.diseases.map((d, i) => (
                      <span
                        key={i}
                        className="inline-block bg-gray-100 text-gray-800 px-3 py-1 rounded-full text-base font-medium"
                      >
                        {d}
                      </span>
                    ))}
                  </div>
                  <div className="mt-2 text-base font-semibold text-gray-800">Medical Supplies:</div>
                  <div className="flex flex-wrap gap-3 mt-1">
                    {camp.supplies.map((s, i) => (
                      <span
                        key={i}
                        className="inline-block bg-teal-500 text-white px-4 py-1 rounded-full text-base font-semibold"
                      >
                        {s}
                      </span>
                    ))}
                  </div>
                </div>
                <div className="flex flex-row gap-3 mt-4 md:mt-0 md:ml-6 items-end">
                  <button
                    className="flex items-center gap-1 px-5 py-2 rounded-lg border border-gray-300 text-gray-700 hover:bg-blue-50 hover:text-blue-700 transition text-base font-semibold"
                    onClick={() => handleView(camp, status, statusColor)}
                  >
                    <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M2.458 12C3.732 7.943 7.523 5 12 5c4.477 0 8.268 2.943 9.542 7-1.274 4.057-5.065 7-9.542 7-4.477 0-8.268-2.943-9.542-7z" />
                    </svg>
                    View
                  </button>
                  <button
                    className="flex items-center gap-1 px-5 py-2 rounded-lg border border-red-200 text-red-600 hover:bg-red-50 transition text-base font-semibold"
                    onClick={() => handleDelete(camp.id)}
                  >
                    <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
                    </svg>
                    Delete
                  </button>
                </div>
              </div>
            );
          })}
          {camps.length === 0 && (
            <div className="text-center text-gray-400 py-8">No active health camps.</div>
          )}
        </div>
      </div>
      <CampModal
        open={modal.open}
        onClose={() => setModal({ open: false, camp: null })}
        camp={modal.camp}
      />
    </div>
  );
}