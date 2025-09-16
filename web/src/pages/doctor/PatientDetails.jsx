import React, { useState } from "react";
import { useLocation } from "react-router-dom";

// Dummy patients data
const dummyPatients = [
  {
    fullName: "Amit Kumar Singh",
    age: 28,
    gender: "Male",
    id: "KL-MIG-2024-001",
    language: "Hindi",
    languageFlag: "🇮🇳",
    bloodGroup: "B+",
    phone: "+91 9876543210",
    address: "Kochi, Ernakulam",
    lastVisit: "15/01/2024",
    complaint: "Routine checkup",
    allergies: "",
    medications: "",
    status: "Stable",
    emergencyName: "Ravi Kumar",
    emergencyPhone: "+91 9876543211",
    fileNames: ["report1.pdf", "scan2.jpg"],
  },
  {
    fullName: "Ravi Shankar Das",
    age: 35,
    gender: "Male",
    id: "KL-MIG-2024-002",
    language: "Bengali",
    languageFlag: "🇧🇩",
    bloodGroup: "O+",
    phone: "+91 9876543220",
    address: "Thiruvananthapuram",
    lastVisit: "10/01/2024",
    complaint: "Fever and cough",
    allergies: "Penicillin",
    medications: "",
    status: "Needs Attention",
    emergencyName: "Suresh Patel",
    emergencyPhone: "+91 9876543221",
    fileNames: [],
  },
  {
    fullName: "Mohammed Ashraf",
    age: 24,
    gender: "Male",
    id: "KL-MIG-2024-003",
    language: "Malayalam",
    languageFlag: "🇮🇳",
    bloodGroup: "A+",
    phone: "+91 9876543230",
    address: "Kozhikode",
    lastVisit: "20/01/2024",
    complaint: "Routine checkup",
    allergies: "",
    medications: "",
    status: "Stable",
    emergencyName: "Akhil P",
    emergencyPhone: "+91 9876543231",
    fileNames: ["xray.png"],
  },
];

const bloodGroups = ["All Blood Groups", "A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"];

export default function PatientDetails() {
  const location = useLocation();
  const newPatient = location.state?.patient;

  // Add languageFlag for new patient if not present
  const getLanguageFlag = (lang) => {
    if (lang === "Hindi" || lang === "Malayalam" || lang === "Tamil") return "🇮🇳";
    if (lang === "Bengali") return "🇧🇩";
    return "🌐";
  };

  // Combine dummy patients and new patient (if any)
  const allPatients = React.useMemo(() => {
    if (newPatient) {
      return [
        {
          ...newPatient,
          languageFlag: getLanguageFlag(newPatient.language),
        },
        ...dummyPatients,
      ];
    }
    return dummyPatients;
  }, [newPatient]);

  const [search, setSearch] = useState("");
  const [selectedPatient, setSelectedPatient] = useState(allPatients[0]);
  const [bloodGroup, setBloodGroup] = useState("All Blood Groups");

  // Filter patients
  const filteredPatients = allPatients.filter((p) =>
    (p.fullName?.toLowerCase().includes(search.toLowerCase()) ||
      p.id?.toLowerCase().includes(search.toLowerCase()) ||
      p.phone?.includes(search)) &&
    (bloodGroup === "All Blood Groups" || p.bloodGroup === bloodGroup)
  );

  // If the selected patient is not in the filtered list, select the first one
  React.useEffect(() => {
    if (!filteredPatients.find(p => p.id === selectedPatient.id)) {
      setSelectedPatient(filteredPatients[0] || null);
    }
    // eslint-disable-next-line
  }, [search, bloodGroup, allPatients]);

  return (
    <div className="min-h-screen bg-[#F5F5F5] py-8 px-4">
      <div className="max-w-6xl mx-auto">
        {/* Search and Filter Bar */}
        <div className="mb-6 flex flex-col md:flex-row gap-4">
          <input
            type="text"
            placeholder="Search by name, ID, or phone..."
            value={search}
            onChange={e => setSearch(e.target.value)}
            className="w-full md:w-1/2 border rounded px-3 py-2"
          />
          <select
            value={bloodGroup}
            onChange={e => setBloodGroup(e.target.value)}
            className="w-full md:w-1/4 border rounded px-3 py-2"
          >
            {bloodGroups.map(bg => (
              <option key={bg} value={bg}>{bg}</option>
            ))}
          </select>
        </div>
        {/* Patient Cards Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {filteredPatients.map((p, idx) => (
            <div
              key={p.id || idx}
              className={`bg-white rounded-xl shadow border transition-all duration-200 hover:shadow-lg hover:border-[#1E88E5] hover:-translate-y-1 cursor-pointer p-6 relative`}
              onClick={() => setSelectedPatient(p)}
              style={{ minWidth: 320 }}
            >
              {/* Avatar and Name */}
              <div className="flex items-center mb-2">
                <div className="bg-[#E3F2FD] rounded-full w-12 h-12 flex items-center justify-center text-2xl font-bold text-[#1E88E5] mr-4">
                  {p.fullName?.[0]?.toUpperCase() || "P"}
                </div>
                <div>
                  <div className="font-bold text-lg text-[#222]">{p.fullName}</div>
                  <div className="text-[#666] text-sm">
                    Age: {p.age}, {p.gender?.toLowerCase()}
                  </div>
                </div>
                <div className="ml-auto">
                  <span className={`px-3 py-1 rounded-full text-xs font-semibold ${p.status === "Critical" ? "bg-red-500 text-white" : p.status === "Needs Attention" ? "bg-yellow-400 text-[#333]" : "bg-green-600 text-white"}`}>
                    {p.status || "Stable"}
                  </span>
                </div>
              </div>
              {/* Patient ID */}
              <div className="flex items-center bg-[#F5F5F5] rounded px-3 py-2 mb-2 w-fit">
                <svg width="18" height="18" fill="none" className="mr-2"><rect x="2" y="2" width="14" height="14" rx="3" stroke="#1E88E5" strokeWidth="1.5"/></svg>
                <span className="font-mono text-sm">{p.id}</span>
              </div>
              {/* Language & Blood Group */}
              <div className="flex items-center gap-2 mb-1">
                <span className="flex items-center gap-1 text-sm">
                  <svg width="16" height="16" fill="none" className="inline"><path d="M2 8a6 6 0 1112 0A6 6 0 012 8zm6 2.5a2.5 2.5 0 100-5 2.5 2.5 0 000 5z" stroke="#1E88E5" strokeWidth="1.2"/></svg>
                  {p.languageFlag} {p.language}
                </span>
                <span className="bg-[#F5F5F5] rounded px-2 py-1 text-xs font-semibold">{p.bloodGroup}</span>
              </div>
              {/* Phone */}
              <div className="flex items-center gap-1 text-sm mb-1">
                <svg width="16" height="16" fill="none" className="inline"><path d="M3 5a7 7 0 0110 0M8 13v.01" stroke="#1E88E5" strokeWidth="1.2"/></svg>
                {p.phone}
              </div>
              {/* Address */}
              <div className="flex items-center gap-1 text-sm mb-1">
                <svg width="16" height="16" fill="none" className="inline"><path d="M8 14s6-4.5 6-8A6 6 0 002 6c0 3.5 6 8 6 8z" stroke="#1E88E5" strokeWidth="1.2"/></svg>
                {p.address}
              </div>
              {/* Last Visit */}
              <div className="flex items-center gap-1 text-sm mb-2">
                <svg width="16" height="16" fill="none" className="inline"><rect x="2" y="4" width="12" height="10" rx="2" stroke="#1E88E5" strokeWidth="1.2"/><path d="M6 2v2M10 2v2" stroke="#1E88E5" strokeWidth="1.2" strokeLinecap="round"/></svg>
                Last visit: {p.lastVisit}
              </div>
              {/* Chief Complaint */}
              <div className="border-l-4 border-[#1E88E5] pl-2 mb-2">
                <span className="font-semibold text-[#1E88E5]">Chief Complaint:</span>{" "}
                <span>{p.complaint}</span>
              </div>
              {/* Allergies */}
              {p.allergies && (
                <div className="mb-2">
                  <span className="font-semibold text-red-600 bg-red-50 rounded px-2 py-1">Allergies:</span>{" "}
                  <span className="text-red-700">{p.allergies}</span>
                </div>
              )}
              {/* Medications */}
              {p.medications && (
                <div className="mb-2">
                  <span className="font-semibold text-[#222]">Current Medications:</span>{" "}
                  <span>{p.medications}</span>
                </div>
              )}
              {/* Uploaded Files */}
              {p.fileNames && p.fileNames.length > 0 && (
                <div className="mb-2">
                  <span className="font-semibold text-[#222]">Uploaded Documents:</span>
                  <ul className="list-disc ml-6 mt-1">
                    {p.fileNames.map((name, idx) => (
                      <li key={idx}>{name}</li>
                    ))}
                  </ul>
                </div>
              )}
              {/* Emergency Contact */}
              <div className="mt-2">
                <div className="font-semibold text-[#222] mb-1">Emergency Contact</div>
                <div className="flex items-center gap-2 text-sm">
                  <svg width="16" height="16" fill="none" className="inline"><path d="M8 2a6 6 0 100 12A6 6 0 008 2zm0 8a2 2 0 110-4 2 2 0 010 4z" stroke="#1E88E5" strokeWidth="1.2"/></svg>
                  {p.emergencyName}
                  <svg width="16" height="16" fill="none" className="inline"><path d="M3 5a7 7 0 0110 0M8 13v.01" stroke="#1E88E5" strokeWidth="1.2"/></svg>
                  {p.emergencyPhone}
                </div>
              </div>
              {/* View Details Button */}
              <div className="flex items-center gap-2 mt-4">
                <button
                  className="flex-1 bg-gradient-to-r from-[#1E88E5] to-[#1976D2] text-white font-semibold py-2 rounded-lg flex items-center justify-center gap-2 hover:from-[#1976D2] hover:to-[#1E88E5] transition"
                  onClick={e => { e.stopPropagation(); setSelectedPatient(p); }}
                >
                  <svg width="20" height="20" fill="none"><path d="M10 4a6 6 0 100 12A6 6 0 0010 4zm0 9a3 3 0 110-6 3 3 0 010 6z" stroke="#fff" strokeWidth="2"/></svg>
                  View Details
                </button>
                <button
                  className="p-2 border rounded-lg"
                  title="Show QR"
                  onClick={e => e.stopPropagation()}
                >
                  <svg width="20" height="20" fill="none"><rect x="3" y="3" width="4" height="4" rx="1" stroke="#222" strokeWidth="2"/><rect x="13" y="3" width="4" height="4" rx="1" stroke="#222" strokeWidth="2"/><rect x="3" y="13" width="4" height="4" rx="1" stroke="#222" strokeWidth="2"/><rect x="13" y="13" width="4" height="4" rx="1" stroke="#222" strokeWidth="2"/></svg>
                </button>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}