import React, { useState } from "react";
import { useNavigate } from "react-router-dom";

const DISEASES = [
  "COVID-19",
  "Tuberculosis",
  "Malaria",
  "Dengue",
  "Hepatitis",
  "Typhoid",
];

const DOCTORS = [
  "Dr. Priya Nair - General Medicine",
  "Dr. Rajesh Menon - Infectious Diseases",
  "Dr. Sania Ahmed - Public Health",
];

const DISTRICTS = [
  "Thiruvananthapuram",
  "Kollam",
  "Pathanamthitta",
  "Alappuzha",
  "Kottayam",
  "Idukki",
  "Ernakulam",
  "Thrissur",
  "Palakkad",
  "Malappuram",
  "Kozhikode",
  "Wayanad",
  "Kannur",
  "Kasaragod",
];

export default function CreateCamp() {
  const navigate = useNavigate();
  const [form, setForm] = useState({
    name: "",
    location: "",
    district: "",
    startDate: "",
    endDate: "",
    diseases: [],
    doctors: [],
    supplies: "",
  });
  const [error, setError] = useState("");

  const handleChange = (field, value) => {
    setForm((prev) => ({ ...prev, [field]: value }));
  };

  const handleCheckbox = (field, value) => {
    setForm((prev) => ({
      ...prev,
      [field]: prev[field].includes(value)
        ? prev[field].filter((v) => v !== value)
        : [...prev[field], value],
    }));
  };

  const handleSubmit = (e) => {
    e.preventDefault();
    // Validation
    if (
      !form.name.trim() ||
      !form.location.trim() ||
      !form.district.trim() ||
      !form.startDate ||
      !form.endDate ||
      form.diseases.length === 0 ||
      form.doctors.length === 0
    ) {
      setError("Please fill all required fields and select at least one disease and doctor.");
      return;
    }
    setError("");

    // Prepare camp data (NO icon property)
    const newCamp = {
      id: Date.now(),
      name: form.name,
      location: `${form.location}, ${form.district}`,
      startDate: form.startDate,
      endDate: form.endDate,
      registered: 0,
      doctors: form.doctors.length,
      diseases: form.diseases,
      supplies: form.supplies
        .split(",")
        .map((s) => s.trim())
        .filter((s) => s),
    };

    // Save to localStorage
    const prev = JSON.parse(localStorage.getItem("keris_camps") || "[]");
    localStorage.setItem("keris_camps", JSON.stringify([...prev, newCamp]));

    // Redirect to deploy camp page
    navigate("/admin/deploycamp");
  };

  return (
    <div className="max-w-2xl mx-auto mt-8 p-4 bg-white rounded-xl shadow border border-gray-200">
      <div className="text-2xl font-bold mb-1">Create New Health Camp</div>
      <div className="text-gray-500 mb-6">
        Set up a new health camp for migrant worker communities
      </div>
      <form onSubmit={handleSubmit}>
        <div className="mb-4">
          <label className="block font-semibold mb-1">
            Camp Name <span className="text-red-500">*</span>
          </label>
          <input
            className="w-full border rounded px-3 py-2"
            placeholder="e.g., Migrant Workers Health Screening - Kochi"
            value={form.name}
            onChange={(e) => handleChange("name", e.target.value)}
            required
          />
        </div>
        <div className="flex gap-4 mb-4">
          <div className="flex-1">
            <label className="block font-semibold mb-1">
              Location <span className="text-red-500">*</span>
            </label>
            <input
              className="w-full border rounded px-3 py-2"
              placeholder="Specific location/area"
              value={form.location}
              onChange={(e) => handleChange("location", e.target.value)}
              required
            />
          </div>
          <div className="flex-1">
            <label className="block font-semibold mb-1">
              District <span className="text-red-500">*</span>
            </label>
            <select
              className="w-full border rounded px-3 py-2"
              value={form.district}
              onChange={(e) => handleChange("district", e.target.value)}
              required
            >
              <option value="">Select district</option>
              {DISTRICTS.map((d) => (
                <option key={d} value={d}>
                  {d}
                </option>
              ))}
            </select>
          </div>
        </div>
        <div className="flex gap-4 mb-4">
          <div className="flex-1">
            <label className="block font-semibold mb-1">
              Start Date <span className="text-red-500">*</span>
            </label>
            <input
              type="date"
              className="w-full border rounded px-3 py-2"
              value={form.startDate}
              onChange={(e) => handleChange("startDate", e.target.value)}
              required
            />
          </div>
          <div className="flex-1">
            <label className="block font-semibold mb-1">
              End Date <span className="text-red-500">*</span>
            </label>
            <input
              type="date"
              className="w-full border rounded px-3 py-2"
              value={form.endDate}
              onChange={(e) => handleChange("endDate", e.target.value)}
              required
            />
          </div>
        </div>
        <div className="mb-4">
          <label className="block font-semibold mb-2">Target Diseases</label>
          <div className="grid grid-cols-2 gap-2">
            {DISEASES.map((d) => (
              <label key={d} className="flex items-center gap-2 cursor-pointer">
                <input
                  type="checkbox"
                  className="accent-blue-500 w-5 h-5"
                  checked={form.diseases.includes(d)}
                  onChange={() => handleCheckbox("diseases", d)}
                />
                <span>{d}</span>
              </label>
            ))}
          </div>
        </div>
        <div className="mb-4">
          <label className="block font-semibold mb-2">Assigned Doctors</label>
          <div className="flex flex-col gap-2">
            {DOCTORS.map((doc) => (
              <label key={doc} className="flex items-center gap-2 cursor-pointer">
                <input
                  type="checkbox"
                  className="accent-blue-500 w-5 h-5"
                  checked={form.doctors.includes(doc)}
                  onChange={() => handleCheckbox("doctors", doc)}
                />
                <span>{doc}</span>
              </label>
            ))}
          </div>
        </div>
        <div className="mb-6">
          <label className="block font-semibold mb-2">Medical Supplies Needed</label>
          <textarea
            className="w-full border rounded px-3 py-2"
            placeholder="List required medical supplies and equipment (comma separated)"
            value={form.supplies}
            onChange={(e) => handleChange("supplies", e.target.value)}
            rows={2}
          />
        </div>
        {error && (
          <div className="mb-4 text-red-500 font-semibold">{error}</div>
        )}
        <div className="flex justify-end gap-3">
          <button
            type="button"
            className="px-5 py-2 rounded-lg border border-gray-300 text-gray-700 hover:bg-gray-100 transition"
            onClick={() => navigate("/admin/deploycamp")}
          >
            Cancel
          </button>
          <button
            type="submit"
            className="px-5 py-2 rounded-lg bg-blue-600 text-white font-semibold hover:bg-blue-700 transition"
          >
            Create Health Camp
          </button>
        </div>
      </form>
    </div>
  );
}