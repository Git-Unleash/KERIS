import { useState, useEffect } from "react";
import axios from "axios";

// Kerala districts
const districts = [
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

export default function Developer() {
  const [admins, setAdmins] = useState([]);
  const [form, setForm] = useState({ email: "", password: "", district: "" });

  // Fetch admins on mount
  useEffect(() => {
    fetchAdmins();
  }, []);

  const fetchAdmins = async () => {
    try {
      const res = await axios.get("http://localhost:3000/admins");
      setAdmins(res.data);
    } catch (err) {
      console.error("Error fetching admins:", err);
    }
  };

  const handleChange = (e) => {
    setForm({ ...form, [e.target.name]: e.target.value });
  };

  const handleCreate = async () => {
    if (!form.email || !form.password || !form.district) return;
    try {
      await axios.post("http://localhost:3000/admins", form);
      fetchAdmins(); // refresh list
      setForm({ email: "", password: "", district: "" });
    } catch (err) {
      console.error("Error creating admin:", err);
    }
  };

  const handleDelete = async (id) => {
    try {
      await axios.delete(`http://localhost:3000/admins/${id}`);
      fetchAdmins(); // refresh list
    } catch (err) {
      console.error("Error deleting admin:", err);
    }
  };

  const handleCopy = (admin) => {
    navigator.clipboard.writeText(
      `Email: ${admin.email}\nPassword: ${admin.password}\nDistrict: ${admin.district}`
    );
    alert("Copied to clipboard!");
  };

  return (
    <div className="min-h-screen p-6 bg-gray-100">
      <h1 className="text-2xl font-bold mb-6">Developer - Manage Admins</h1>

      {/* Grid Layout */}
      <div className="grid grid-cols-2 gap-6">
        {/* Left - Form */}
        <div className="bg-white shadow rounded-xl p-4">
          <h2 className="text-lg font-semibold mb-2">Create Admin</h2>
          <input
            type="email"
            name="email"
            placeholder="Admin Email"
            value={form.email}
            onChange={handleChange}
            className="w-full p-2 border rounded mb-2"
          />
          <input
            type="password"
            name="password"
            placeholder="Password"
            value={form.password}
            onChange={handleChange}
            className="w-full p-2 border rounded mb-2"
          />
          <select
            name="district"
            value={form.district}
            onChange={handleChange}
            className="w-full p-2 border rounded mb-2"
          >
            <option value="">Select District</option>
            {districts.map((d) => (
              <option key={d} value={d}>
                {d}
              </option>
            ))}
          </select>
          <button
            onClick={handleCreate}
            className="w-full bg-blue-600 text-white py-2 rounded hover:bg-blue-700"
          >
            Create Admin
          </button>
        </div>

        {/* Right - Stats/Info Card */}
        <div className="bg-gradient-to-r from-blue-500 to-indigo-600 text-white shadow rounded-xl p-6 flex flex-col justify-center items-center">
          <h2 className="text-xl font-bold mb-4">📊 Admin Overview</h2>
          <p className="text-lg">
            Total Admins: <span className="font-semibold">{admins.length}</span>
          </p>
          {admins.length > 0 && (
            <p className="mt-2 text-sm">
              Last Created: <br />
              <span className="font-medium">
                {admins[admins.length - 1].email}
              </span>
            </p>
          )}
        </div>
      </div>

      {/* Admins List - Full Width */}
      <div className="bg-white shadow rounded-xl p-4 overflow-x-auto mt-6">
        <h2 className="text-lg font-semibold mb-2">Admins List</h2>
        <table className="w-full border border-collapse table-fixed">
          <thead>
            <tr className="bg-gray-200 text-left">
              <th className="p-2 border w-[20%] text-center">Actions</th>
              <th className="p-2 border w-[35%]">Email</th>
              <th className="p-2 border w-[25%]">Password</th>
              <th className="p-2 border w-[20%]">District</th>
            </tr>
          </thead>
          <tbody>
            {admins.map((admin) => (
              <tr key={admin.id} className="hover:bg-gray-50">
                {/* Actions column FIRST */}
                <td className="p-2 border text-center space-x-3">
                  <button
                    onClick={() => handleCopy(admin)}
                    className="text-blue-500 hover:underline"
                  >
                    Copy
                  </button>
                  <span className="text-gray-400">|</span>
                  <button
                    onClick={() => handleDelete(admin.id)}
                    className="text-red-500 hover:underline"
                  >
                    Delete
                  </button>
                </td>

                <td className="p-2 border">{admin.email}</td>
                <td className="p-2 border">{admin.password}</td>
                <td className="p-2 border">{admin.district}</td>
              </tr>
            ))}
            {admins.length === 0 && (
              <tr>
                <td colSpan="4" className="text-center p-2 text-gray-500">
                  No admins yet
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
}
