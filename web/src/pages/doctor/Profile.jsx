import React, { useState } from "react";
import { useNavigate } from "react-router-dom";
import axios from "axios";

export default function Profile() {
  const navigate = useNavigate();
  const [form, setForm] = useState({
    fullName: "",
    licenseNumber: "",
    specialization: "",
    hospitalClinic: ""   // ✅ must match backend field
  });

  const handleChange = (e) => {
    setForm({ ...form, [e.target.name]: e.target.value });
  };

  const handleSubmit = async (e) => {
  e.preventDefault();

  try {
    // 🔑 get token from sessionStorage
    const token = sessionStorage.getItem("access_token");

    // 📡 send to backend
    const res = await axios.post(
      "http://localhost:3000/doctors/complete-profile",
      form,
      {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      }
    );

    console.log("Profile updated:", res.data);

    // ✅ store updated doctor in sessionStorage
    sessionStorage.setItem("doctorProfile", JSON.stringify(res.data));

    // 🚀 navigate to dashboard
    navigate("/doctor/dashboard");
  } catch (err) {
    console.error("Error updating profile:", err);
    alert("Failed to update profile. Please try again.");
  }
};


  return (
    <div className="min-h-screen flex items-center justify-center bg-[#F5F5F5]">
      <form
        onSubmit={handleSubmit}
        className="bg-white p-8 rounded-xl shadow max-w-md w-full"
      >
        <h2 className="text-2xl font-bold text-[#1E88E5] mb-6">
          Doctor Profile
        </h2>

        <div className="mb-4">
          <label className="block text-[#666] mb-1">Doctor's Full Name</label>
          <input
            name="fullName"
            value={form.fullName}
            onChange={handleChange}
            className="w-full border rounded px-3 py-2"
            required
          />
        </div>

        <div className="mb-4">
          <label className="block text-[#666] mb-1">License Number</label>
          <input
            name="licenseNumber"
            value={form.licenseNumber}
            onChange={handleChange}
            className="w-full border rounded px-3 py-2"
            required
          />
        </div>

        <div className="mb-4">
          <label className="block text-[#666] mb-1">Specialization</label>
          <input
            name="specialization"
            value={form.specialization}
            onChange={handleChange}
            className="w-full border rounded px-3 py-2"
            required
          />
        </div>

        <div className="mb-4">
          <label className="block text-[#666] mb-1">Hospital/Clinic</label>
          <input
            name="hospitalClinic"   // ✅ must match backend field
            value={form.hospitalClinic}
            onChange={handleChange}
            className="w-full border rounded px-3 py-2"
            required
          />
        </div>

        <button
          type="submit"
          className="w-full bg-[#1E88E5] text-white font-semibold py-2 rounded hover:bg-[#1565C0] transition"
        >
          Submit & Go to Dashboard
        </button>
      </form>
    </div>
  );
}
