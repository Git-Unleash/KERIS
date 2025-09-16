import React, { useState } from "react";
import { useNavigate } from "react-router-dom";

const steps = [
  { label: "Basic Information" },
  { label: "Health Information" },
  { label: "Current Visit & Consent" },
];

const bloodGroups = ["A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"];
const languages = ["Hindi", "Bengali", "Tamil", "Malayalam", "Other"];
const genders = ["Male", "Female", "Other"];

export default function AddPatient({ onBack }) {
  const [step, setStep] = useState(0);
  const [form, setForm] = useState({
    fullName: "",
    age: "",
    dob: "",
    gender: "",
    phone: "",
    otp: "",
    address: "",
    language: "",
    bloodGroup: "",
    height: "",
    weight: "",
    allergies: "",
    medications: "",
    complaint: "",
    symptoms: "",
    emergencyName: "",
    emergencyPhone: "",
    consent1: true,
    consent2: true,
  });

  const [files, setFiles] = useState([]);
  const [otpSent, setOtpSent] = useState(false);
  const [otpVerified, setOtpVerified] = useState(false);
  const [generatedOtp, setGeneratedOtp] = useState("");
  const [otpError, setOtpError] = useState("");

  const navigate = useNavigate();

  // Calculate age from dob
  const getAge = (dob) => {
    if (!dob) return "";
    const birth = new Date(dob.split("-").reverse().join("-"));
    const today = new Date();
    let age = today.getFullYear() - birth.getFullYear();
    const m = today.getMonth() - birth.getMonth();
    if (m < 0 || (m === 0 && today.getDate() < birth.getDate())) age--;
    return age;
  };

  // Step navigation
  const next = () => {
    if (step === 0 && !otpVerified) return;
    setStep((s) => Math.min(s + 1, steps.length - 1));
  };
  const prev = () => setStep((s) => Math.max(s - 1, 0));

  // Form change handler
  const handleChange = (e) => {
    const { name, value, type, checked } = e.target;
    setForm((f) => ({
      ...f,
      [name]: type === "checkbox" ? checked : value,
    }));
    if (name === "otp") setOtpError("");
  };

  // OTP logic
  const handleSendOtp = () => {
    if (!form.phone || form.phone.length < 10) {
      setOtpError("Enter a valid phone number.");
      return;
    }
    // Generate a 6-digit OTP
    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    setGeneratedOtp(otp);
    setOtpSent(true);
    setOtpVerified(false);
    setOtpError("");
    alert(`OTP sent to ${form.phone}: ${otp}`); // Simulate sending OTP
  };

  const handleVerifyOtp = () => {
    if (form.otp === generatedOtp) {
      setOtpVerified(true);
      setOtpError("");
    } else {
      setOtpError("Invalid OTP. Please try again.");
    }
  };

  // Submit handler
  const handleSubmit = (e) => {
    e.preventDefault();
    const patientData = {
      ...form,
      age: form.age || (form.dob ? getAge(form.dob) : ""),
      status: "Stable",
      id: "KL-MIG-2024-XXX",
      lastVisit: new Date().toLocaleDateString("en-GB"),
      fileNames: files.map(f => f.name),
    };
    navigate("/doctor/patient-details", { state: { patient: patientData } });
  };

  return (
    <div className="max-w-3xl mx-auto px-4 py-8">
      {/* Header */}
      <div className="flex items-center mb-6">
        <button
          className="mr-3 text-[#1E88E5] hover:bg-[#F5F5F5] rounded-full p-2"
          onClick={onBack}
        >
          <svg width="24" height="24" fill="none"><path d="M15 18l-6-6 6-6" stroke="#1E88E5" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/></svg>
        </button>
        <div>
          <div className="text-3xl font-bold text-[#1E88E5]">Patient Registration</div>
          <div className="text-[#666] text-base">Register new migrant worker in KERIS system</div>
        </div>
      </div>

      {/* Stepper */}
      <div className="flex items-center justify-center mb-8">
        {steps.map((s, i) => (
          <React.Fragment key={s.label}>
            <div className={`flex items-center justify-center rounded-full w-10 h-10 text-lg font-bold
              ${i < step ? "bg-green-500 text-white" : i === step ? "bg-[#1E88E5] text-white" : "bg-white border border-[#bbb] text-[#666]"}
            `}>
              {i < step ? <svg width="20" height="20" fill="none"><circle cx="10" cy="10" r="10" fill="none"/><path d="M6 10l3 3 5-5" stroke="#fff" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/></svg> : i + 1}
            </div>
            {i < steps.length - 1 && (
              <div className={`h-1 w-10 ${i < step ? "bg-green-500" : "bg-[#bbb]"}`}></div>
            )}
          </React.Fragment>
        ))}
      </div>

      {/* Form */}
      <form onSubmit={handleSubmit}>
        {step === 0 && (
          <section className="bg-white rounded-xl shadow p-6 mb-6">
            <div className="flex items-center mb-4">
              <span className="bg-[#E3F2FD] rounded-full p-2 mr-3">
                <svg width="28" height="28" fill="none"><circle cx="14" cy="10" r="5" stroke="#1E88E5" strokeWidth="2"/><path d="M5 23c0-4 3.5-7 9-7s9 3 9 7" stroke="#1E88E5" strokeWidth="2"/></svg>
              </span>
              <div>
                <div className="font-bold text-lg text-[#222]">Basic Information</div>
                <div className="text-[#666] text-sm">Personal details and contact information</div>
              </div>
            </div>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block font-medium mb-1">Full Name *</label>
                <input name="fullName" value={form.fullName} onChange={handleChange} required className="w-full border rounded px-3 py-2" placeholder="Enter full name" />
              </div>
              <div>
                <label className="block font-medium mb-1">Age *</label>
                <input
                  name="age"
                  type="number"
                  min="0"
                  value={form.age}
                  onChange={handleChange}
                  required
                  className="w-full border rounded px-3 py-2"
                  placeholder="Enter age"
                />
              </div>
              <div>
                <label className="block font-medium mb-1">Date of Birth *</label>
                <input name="dob" value={form.dob} onChange={handleChange} required className="w-full border rounded px-3 py-2" placeholder="dd/mm/yyyy" />
              </div>
              <div>
                <label className="block font-medium mb-1">Gender *</label>
                <select name="gender" value={form.gender} onChange={handleChange} required className="w-full border rounded px-3 py-2">
                  <option value="">Select gender</option>
                  {genders.map((g) => <option key={g}>{g}</option>)}
                </select>
              </div>
              <div className="md:col-span-2">
                <label className="block font-medium mb-1">Current Address *</label>
                <input name="address" value={form.address} onChange={handleChange} required className="w-full border rounded px-3 py-2" placeholder="Enter current address in Kerala" />
              </div>
              <div className="md:col-span-2">
                <label className="block font-medium mb-1">Language Preference *</label>
                <select name="language" value={form.language} onChange={handleChange} required className="w-full border rounded px-3 py-2">
                  <option value="">Select preferred language</option>
                  {languages.map((l) => <option key={l}>{l}</option>)}
                </select>
              </div>
              {/* Phone and OTP */}
              <div className="md:col-span-2 flex gap-2 items-end">
                <div className="flex-1">
                  <label className="block font-medium mb-1">Phone Number *</label>
                  <input
                    name="phone"
                    value={form.phone}
                    onChange={handleChange}
                    required
                    className="w-full border rounded px-3 py-2"
                    placeholder="+91 9876543210"
                    disabled={otpSent && !otpVerified}
                  />
                </div>
                <button
                  type="button"
                  className="h-10 px-4 bg-[#1E88E5] text-white rounded font-medium"
                  onClick={handleSendOtp}
                  disabled={otpSent && !otpVerified}
                >
                  {otpSent && !otpVerified ? "OTP Sent" : "Send OTP"}
                </button>
              </div>
              {/* OTP Input */}
              {otpSent && !otpVerified && (
                <div className="md:col-span-2 flex gap-2 items-end">
                  <div className="flex-1">
                    <label className="block font-medium mb-1">Enter OTP *</label>
                    <input
                      name="otp"
                      value={form.otp}
                      onChange={handleChange}
                      required
                      className="w-full border rounded px-3 py-2"
                      placeholder="Enter 6 digit OTP"
                      maxLength={6}
                    />
                  </div>
                  <button
                    type="button"
                    className="h-10 px-4 bg-green-600 text-white rounded font-medium"
                    onClick={handleVerifyOtp}
                  >
                    Verify OTP
                  </button>
                </div>
              )}
              {otpError && (
                <div className="md:col-span-2 text-red-600 text-sm">{otpError}</div>
              )}
              {otpVerified && (
                <div className="md:col-span-2 text-green-600 text-sm">Phone number verified!</div>
              )}
            </div>
          </section>
        )}

        {step === 1 && (
          <section className="bg-white rounded-xl shadow p-6 mb-6">
            <div className="flex items-center mb-4">
              <span className="bg-[#E3F2FD] rounded-full p-2 mr-3">
                <svg width="28" height="28" fill="none"><path d="M14 24s-6-4.8-8.4-7.6C4.2 15.2 3.5 13.7 3.5 12c0-4.1 3.4-7.5 7.5-7.5 1.9 0 3.7 0.8 5 2.1C17.8 5.3 19.6 4.5 21.5 4.5c4.1 0 7.5 3.4 7.5 7.5 0 1.7-0.7 3.2-2.1 4.4C20 19.2 14 24 14 24z" stroke="#1E88E5" strokeWidth="2" fill="none"/></svg>
              </span>
              <div>
                <div className="font-bold text-lg text-[#222]">Health Information</div>
                <div className="text-[#666] text-sm">Medical history and physical characteristics</div>
              </div>
            </div>
            <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
              <div>
                <label className="block font-medium mb-1">Blood Group *</label>
                <select name="bloodGroup" value={form.bloodGroup} onChange={handleChange} required className="w-full border rounded px-3 py-2">
                  <option value="">Select blood group</option>
                  {bloodGroups.map((b) => <option key={b}>{b}</option>)}
                </select>
              </div>
              <div>
                <label className="block font-medium mb-1">Height (cm) *</label>
                <input name="height" value={form.height} onChange={handleChange} required className="w-full border rounded px-3 py-2" />
              </div>
              <div>
                <label className="block font-medium mb-1">Weight (kg) *</label>
                <input name="weight" value={form.weight} onChange={handleChange} required className="w-full border rounded px-3 py-2" />
              </div>
            </div>
            <div className="mt-4">
              <label className="block font-medium mb-1">Known Allergies</label>
              <textarea name="allergies" value={form.allergies} onChange={handleChange} className="w-full border rounded px-3 py-2" placeholder="List any known allergies (medications, food, environmental)" />
            </div>
            <div className="mt-4">
              <label className="block font-medium mb-1">Current Medications</label>
              <textarea name="medications" value={form.medications} onChange={handleChange} className="w-full border rounded px-3 py-2" placeholder="List any medications currently being taken" />
            </div>
            <div className="mt-4">
              <label className="block font-medium mb-1">Upload Medical Documents</label>
              <input
                type="file"
                accept=".pdf,.jpg,.jpeg,.png"
                multiple
                onChange={e => setFiles(Array.from(e.target.files))}
                className="w-full border rounded px-3 py-2 bg-white"
              />
              {files.length > 0 && (
                <ul className="mt-2 text-sm text-green-700 space-y-1">
                  {files.map((file, idx) => (
                    <li key={idx}>{file.name}</li>
                  ))}
                </ul>
              )}
            </div>
          </section>
        )}

        {step === 2 && (
          <section className="bg-white rounded-xl shadow p-6 mb-6">
            <div className="flex items-center mb-4">
              <span className="bg-[#E3F2FD] rounded-full p-2 mr-3">
                <svg width="28" height="28" fill="none"><rect x="4" y="4" width="20" height="20" rx="6" stroke="#1E88E5" strokeWidth="2"/><path d="M10 14h8M10 18h4" stroke="#1E88E5" strokeWidth="2" strokeLinecap="round"/></svg>
              </span>
              <div>
                <div className="font-bold text-lg text-[#222]">Current Visit & Consent</div>
                <div className="text-[#666] text-sm">Visit details and required consents</div>
              </div>
            </div>
            <div className="mb-4">
              <label className="block font-medium mb-1">Chief Complaint *</label>
              <textarea name="complaint" value={form.complaint} onChange={handleChange} required className="w-full border rounded px-3 py-2" placeholder="Main reason for today's visit" />
            </div>
            <div className="mb-4">
              <label className="block font-medium mb-1">Symptoms Description</label>
              <textarea name="symptoms" value={form.symptoms} onChange={handleChange} className="w-full border rounded px-3 py-2" placeholder="Describe any symptoms in detail" />
            </div>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-4">
              <div>
                <label className="block font-medium mb-1">Emergency Contact Name *</label>
                <input name="emergencyName" value={form.emergencyName} onChange={handleChange} required className="w-full border rounded px-3 py-2" />
              </div>
              <div>
                <label className="block font-medium mb-1">Emergency Contact Phone *</label>
                <input name="emergencyPhone" value={form.emergencyPhone} onChange={handleChange} required className="w-full border rounded px-3 py-2" />
              </div>
            </div>
            <div className="bg-[#FAFAFA] rounded-lg p-4 mb-4">
              <div className="font-bold mb-2">Required Consents</div>
              <label className="flex items-start gap-2 mb-2">
                <input type="checkbox" name="consent1" checked={form.consent1} onChange={handleChange} className="mt-1 accent-[#1E88E5]" required />
                <span>
                  I consent to medical treatment and examination by KERIS healthcare professionals. I understand the nature of the treatment and any associated risks.
                </span>
              </label>
              <label className="flex items-start gap-2">
                <input type="checkbox" name="consent2" checked={form.consent2} onChange={handleChange} className="mt-1 accent-[#1E88E5]" required />
                <span>
                  I consent to the collection, storage, and use of my health data by KERIS for healthcare delivery, disease surveillance, and public health purposes as per Kerala State privacy guidelines.
                </span>
              </label>
            </div>
            <div className="bg-[#E3F2FD] rounded-lg p-4">
              <div className="font-bold text-[#1E88E5] mb-2">Digital Health ID Preview</div>
              <div><b>ID:</b> Will be auto-generated (e.g., KL-MIG-2024-975)</div>
              <div><b>Name:</b> {form.fullName || <span className="text-[#bbb]">-</span>}</div>
              <div><b>Age:</b> {form.age || (form.dob ? getAge(form.dob) : <span className="text-[#bbb]">-</span>)}{form.age || form.dob ? " years" : ""}</div>
              <div><b>Language:</b> {form.language || <span className="text-[#bbb]">-</span>}</div>
              <div><b>Blood Group:</b> {form.bloodGroup || <span className="text-[#bbb]">-</span>}</div>
            </div>
          </section>
        )}

        {/* Navigation Buttons */}
        <div className="flex items-center justify-between mt-8">
          <button
            type="button"
            className="flex items-center gap-2 px-6 py-2 rounded-lg border border-[#ddd] text-[#222] bg-white hover:bg-[#F5F5F5] font-medium"
            onClick={prev}
            disabled={step === 0}
          >
            <svg width="20" height="20" fill="none"><path d="M13 16l-4-4 4-4" stroke="#222" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/></svg>
            Previous
          </button>
          <div className="text-[#666] text-base">Step {step + 1} of 3</div>
          {step < steps.length - 1 ? (
            <button
              type="button"
              className={`flex items-center gap-2 px-6 py-2 rounded-lg bg-[#1E88E5] hover:bg-[#1565C0] text-white font-medium ${step === 0 && !otpVerified ? "opacity-50 cursor-not-allowed" : ""}`}
              onClick={next}
              disabled={step === 0 && !otpVerified}
            >
              Next
              <svg width="20" height="20" fill="none"><path d="M7 10h6m0 0l-2-2m2 2l-2 2" stroke="#fff" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/></svg>
            </button>
          ) : (
            <button
              type="submit"
              className="flex items-center gap-2 px-6 py-2 rounded-lg bg-gradient-to-r from-[#1E88E5] to-[#1976D2] text-white font-medium"
            >
              <svg width="20" height="20" fill="none"><rect x="3" y="3" width="14" height="14" rx="2" stroke="#fff" strokeWidth="2"/><path d="M7 10h6m0 0l-2-2m2 2l-2 2" stroke="#fff" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/></svg>
              Register Patient
            </button>
          )}
        </div>
      </form>
    </div>
  );
}