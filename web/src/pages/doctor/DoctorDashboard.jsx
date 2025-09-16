import React from "react";
import { useNavigate } from "react-router-dom";

// --- SVG Outline Icons ---
const HeartIcon = ({ className }) => (
  <svg className={className} width="32" height="32" viewBox="0 0 40 40" fill="none" aria-hidden="true">
    <path
      d="M20 34s-9.5-7.7-13.2-12.1C3.1 19.1 2 16.7 2 14.1 2 9.1 6.1 5 11.1 5c2.6 0 5.1 1.2 6.7 3.2C19.9 6.2 22.4 5 25 5c5 0 9.1 4.1 9.1 9.1 0 2.6-1.1 5-4.8 7.8C29.5 26.3 20 34 20 34z"
      stroke="#fff"
      strokeWidth="2"
      fill="none"
      strokeLinejoin="round"
    />
  </svg>
);

const HamburgerIcon = ({ className }) => (
  <svg className={className} width="32" height="32" viewBox="0 0 32 32" fill="none" aria-hidden="true">
    <rect x="6" y="9" width="20" height="2.5" rx="1.25" fill="#fff" />
    <rect x="6" y="15" width="20" height="2.5" rx="1.25" fill="#fff" />
    <rect x="6" y="21" width="20" height="2.5" rx="1.25" fill="#fff" />
  </svg>
);

const UserIcon = ({ className }) => (
  <svg className={className} width="22" height="22" viewBox="0 0 22 22" fill="none" aria-hidden="true">
    <circle cx="11" cy="7" r="4" stroke="currentColor" strokeWidth="1.5" />
    <path d="M3.5 18c0-3.038 2.462-5.5 5.5-5.5h4c3.038 0 5.5 2.462 5.5 5.5" stroke="currentColor" strokeWidth="1.5" />
  </svg>
);

const CalendarIcon = ({ className }) => (
  <svg className={className} width="22" height="22" viewBox="0 0 22 22" fill="none" aria-hidden="true">
    <rect x="3" y="6" width="16" height="13" rx="3" stroke="#1E88E5" strokeWidth="1.5" />
    <path d="M7 3v3M15 3v3" stroke="#1E88E5" strokeWidth="1.5" strokeLinecap="round" />
  </svg>
);

const StethoscopeIcon = ({ className }) => (
  <svg className={className} width="22" height="22" viewBox="0 0 22 22" fill="none" aria-hidden="true">
    <path d="M6 4v5a5 5 0 0010 0V4" stroke="#1E88E5" strokeWidth="1.5" />
    <circle cx="17" cy="15" r="2" stroke="#1E88E5" strokeWidth="1.5" />
    <path d="M17 17v1a4 4 0 01-8 0v-1" stroke="#1E88E5" strokeWidth="1.5" />
  </svg>
);

const EyeIcon = ({ className }) => (
  <svg className={className} width="20" height="20" viewBox="0 0 22 22" fill="none" aria-hidden="true">
    <ellipse cx="11" cy="11" rx="7" ry="5" stroke="#333" strokeWidth="1.5" />
    <circle cx="11" cy="11" r="2" fill="#333" />
  </svg>
);

// --- Data ---
const patients = [
  {
    name: "Amit Kumar Singh",
    id: "KL-MIG-2024-001",
    lastVisit: "15/01/2024",
    age: 28,
    lang: "Hindi",
    complaint: "Routine checkup",
    status: "Stable",
    statusColor: "bg-green-600",
  },
  {
    name: "Ravi Shankar Das",
    id: "KL-MIG-2024-002",
    lastVisit: "10/01/2024",
    age: 35,
    lang: "Bengali",
    complaint: "Fever and cough",
    status: "Needs Attention",
    statusColor: "bg-yellow-400 text-[#333]",
  },
  {
    name: "Mohammed Ashraf",
    id: "KL-MIG-2024-003",
    lastVisit: "20/01/2024",
    age: 24,
    lang: "Malayalam",
    complaint: "Fever and cough",
    status: "Stable",
    statusColor: "bg-green-600",
  },
];

// --- Main Component ---
export default function DoctorDashboard() {
  const navigate = useNavigate();

  return (
    <div className="min-h-screen bg-[#F5F5F5]">
      {/* Top Navigation Bar */}
      <nav
        className="fixed top-0 left-0 w-full flex items-center px-6"
        style={{
          background: "linear-gradient(90deg, #1E88E5 60%, #2196F3 100%)",
          height: 72,
          zIndex: 10,
        }}
        aria-label="KERIS Navigation"
      >
        <button
          className="mr-6 focus:outline-none focus-visible:ring-2 focus-visible:ring-white rounded"
          aria-label="Open menu"
          tabIndex={0}
        >
          <HamburgerIcon className="w-8 h-8" />
        </button>
        <div className="flex items-center">
          <span className="mr-3" aria-hidden="true">
            <HeartIcon className="w-8 h-8" />
          </span>
          <div>
            <span className="block text-white font-bold text-2xl leading-tight" style={{ letterSpacing: 1 }}>KERIS</span>
            <span className="block text-white text-sm opacity-80 -mt-1">Kerala E-health</span>
          </div>
        </div>
        <div className="flex-1" />
        <div className="flex items-center gap-3">
          <div className="flex items-center gap-2">
            <UserIcon className="w-6 h-6 text-white" />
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
          >
            <svg width="22" height="22" fill="none" viewBox="0 0 22 22">
              <path d="M13 16l4-4m0 0l-4-4m4 4H7" stroke="#fff" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/>
              <path d="M11 19a8 8 0 100-16 8 8 0 000 16z" stroke="#fff" strokeWidth="1.5" opacity="0.5"/>
            </svg>
          </button>
        </div>
      </nav>

      {/* Main Content */}
      <div className="pt-[88px] px-4 max-w-5xl mx-auto">
        {/* Welcome */}
        <div className="mb-6">
          <h1 className="text-3xl font-bold text-[#1E88E5] mb-1">Welcome back, Dr. Priya Nair!</h1>
          <div className="text-[#666] text-base mb-1">Today is Tuesday 16 September, 2025</div>
          <div className="flex items-center text-[#666] text-sm gap-2">
            <svg width="18" height="18" fill="none" viewBox="0 0 24 24"><circle cx="12" cy="12" r="10" stroke="#666" strokeWidth="1.5"/><path d="M12 7v5l3 3" stroke="#666" strokeWidth="1.5" strokeLinecap="round"/></svg>
            <span>Last updated: 22:38:52</span>
          </div>
        </div>

        {/* Dashboard Cards */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-8">
          <div className="bg-white rounded-xl shadow-sm p-5 flex items-center justify-between">
            <div>
              <div className="text-[#333] font-semibold text-lg mb-1">Today's Appointments</div>
              <div className="text-3xl font-bold text-[#1E88E5]">8</div>
              <div className="text-[#666] text-sm">3 pending, 2 completed</div>
              <div className="text-green-600 text-xs font-medium mt-1">+2 from yesterday</div>
            </div>
            <CalendarIcon className="w-8 h-8 text-[#1E88E5]" />
          </div>
          <div className="bg-white rounded-xl shadow-sm p-5 flex items-center justify-between">
            <div>
              <div className="text-[#333] font-semibold text-lg mb-1">Total Patients</div>
              <div className="text-3xl font-bold text-[#1E88E5]">4</div>
              <div className="text-[#666] text-sm">Under my care</div>
              <div className="text-green-600 text-xs font-medium mt-1">+2 stable</div>
            </div>
            <UserIcon className="w-8 h-8 text-[#1E88E5]" />
          </div>
          <div className="bg-white rounded-xl shadow-sm p-5 flex items-center justify-between">
            <div>
              <div className="text-[#333] font-semibold text-lg mb-1">Pending Consultations</div>
              <div className="text-3xl font-bold text-[#1E88E5]">5</div>
              <div className="text-[#666] text-sm">Require follow-up</div>
              <div className="text-green-600 text-xs font-medium mt-1">2 urgent cases</div>
            </div>
            <StethoscopeIcon className="w-8 h-8 text-[#1E88E5]" />
          </div>
        </div>

        {/* Recent Patient Consultations */}
        <div className="mb-8">
          <div className="flex items-center justify-between mb-2">
            <div>
              <div className="text-xl font-bold text-[#222]">Recent Patient Consultations</div>
              <div className="text-[#666] text-base">Latest patient interactions requiring your attention</div>
            </div>
            <button className="flex items-center gap-2 px-4 py-2 border border-[#D1D5DB] rounded-lg text-[#333] hover:bg-[#F5F5F5] transition text-base font-medium"
            onClick={() => navigate("/doctor/patient-details")}
            >
              <EyeIcon className="w-5 h-5" />
              View All
            </button>
          </div>
          <div className="space-y-4">
            {patients.map((p, idx) => (
              <div key={p.id} className="bg-white rounded-xl shadow-sm p-4 flex items-center justify-between border border-[#eee]">
                <div className="flex items-center gap-4">
                  <div className="bg-[#F5F5F5] rounded-full p-2">
                    <UserIcon className="w-7 h-7 text-[#1E88E5]" />
                  </div>
                  <div>
                    <div className="flex items-center gap-2">
                      <span className="font-semibold text-[#222] text-lg">{p.name}</span>
                      <span className="bg-[#F5F5F5] rounded-full px-2 py-1 text-xs font-semibold text-[#333] border border-[#D1D5DB]">{p.id}</span>
                    </div>
                    <div className="text-[#666] text-sm">
                      Last Visit: {p.lastVisit} · Age: {p.age} · {p.lang}
                    </div>
                    <div className="text-[#666] text-sm">Chief Complaint: {p.complaint}</div>
                  </div>
                </div>
                <div className="flex flex-col items-end gap-2">
                  <span className={`rounded-full px-3 py-1 text-xs font-semibold ${p.statusColor}`}>
                    {p.status}
                  </span>
                  <button className="p-2 rounded-full hover:bg-[#F5F5F5] transition" aria-label="View patient">
                    <EyeIcon className="w-5 h-5" />
                  </button>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Quick Actions */}
        <div className="bg-white rounded-xl shadow-sm p-6 mb-8">
          <div className="font-bold text-lg text-[#222] mb-1">Quick Actions</div>
          <div className="text-[#666] mb-4">Common tasks and shortcuts</div>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
            <button
              className="flex items-center justify-center gap-2 bg-[#1E88E5] hover:bg-[#1565C0] transition text-white font-semibold rounded-lg h-14 text-base"
              onClick={() => navigate("/doctor/add-patient")}
            >
              <UserIcon className="w-5 h-5" />
              Add New Patient
            </button>
            <button className="flex items-center justify-center gap-2 bg-[#1E88E5] hover:bg-[#1565C0] transition text-white font-semibold rounded-lg h-14 text-base">
              <svg className="w-5 h-5" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><rect x="3" y="6" width="18" height="15" rx="3" stroke="currentColor" strokeWidth="1.5"/><path d="M8 2v4M16 2v4" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round"/></svg>
              Schedule Appointment
            </button>
            <button className="flex items-center justify-center gap-2 border border-[#D1D5DB] text-[#333] font-semibold rounded-lg h-14 text-base hover:bg-[#F5F5F5] transition">
              <EyeIcon className="w-5 h-5" />
              View Health Camps
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}