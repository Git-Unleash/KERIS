import React, { useState, useMemo, useRef } from "react";
import { MapContainer, TileLayer, useMap, Marker, Popup } from "react-leaflet";
import "leaflet/dist/leaflet.css";
import "leaflet.heat";
import L from "leaflet";

// Dummy disease list for dropdown
const diseaseList = [
  "Dengue",
  "Malaria",
  "Chikungunya",
  "COVID-19",
  "Typhoid",
  "Hepatitis",
  "Tuberculosis",
  "Leptospirosis",
  "Chickenpox",
  "Measles",
  "Jaundice",
  "Diarrhea",
  "Swine Flu",
  "Other"
];

// Dummy patient data for demo (normally from backend)
const dummyHeatmapData = [
  { lat: 9.9312, lng: 76.2673, disease: "Dengue", count: 12, location: "Kochi" },
  { lat: 10.8505, lng: 76.2711, disease: "Malaria", count: 7, location: "Palakkad" },
  { lat: 8.5241, lng: 76.9366, disease: "COVID-19", count: 20, location: "Trivandrum" },
  { lat: 11.2588, lng: 75.7804, disease: "Dengue", count: 5, location: "Kozhikode" },
  { lat: 9.4981, lng: 76.3388, disease: "Dengue", count: 15, location: "Alappuzha" },
  { lat: 10.0889, lng: 77.0595, disease: "Malaria", count: 3, location: "Idukki" },
  { lat: 10.5276, lng: 76.2144, disease: "COVID-19", count: 8, location: "Thrissur" }
];

const keralaCenter = [10.8505, 76.2711];

function HeatLayer({ points }) {
  const map = useMap();
  const layerRef = useRef();

  React.useEffect(() => {
    if (!map) return;
    if (layerRef.current) {
      map.removeLayer(layerRef.current);
    }
    if (points.length > 0) {
      const heat = L.heatLayer(points, {
        radius: 35,
        blur: 25,
        maxZoom: 12,
        gradient: {
          0.2: "#1E88E5",
          0.4: "#42A5F5",
          0.6: "#F59E0B",
          0.8: "#EF4444",
          1.0: "#B91C1C"
        }
      }).addTo(map);
      layerRef.current = heat;
    }
    return () => {
      if (layerRef.current) {
        map.removeLayer(layerRef.current);
      }
    };
  }, [map, points]);
  return null;
}

// Geocode location name to lat/lng using Nominatim
async function geocodeLocation(location) {
  const url = `https://nominatim.openstreetmap.org/search?format=json&q=${encodeURIComponent(
    location + ", Kerala, India"
  )}`;
  const res = await fetch(url, {
    headers: { "Accept-Language": "en" }
  });
  const data = await res.json();
  if (data && data.length > 0) {
    return {
      lat: parseFloat(data[0].lat),
      lng: parseFloat(data[0].lon)
    };
  }
  return null;
}

export default function Heatmap() {
  const [phone, setPhone] = useState("");
  const [address, setAddress] = useState("");
  const [selectedDisease, setSelectedDisease] = useState("");
  const [search, setSearch] = useState("");
  const [location, setLocation] = useState("");
  const [heatmapPoints, setHeatmapPoints] = useState(dummyHeatmapData);
  const [uploadError, setUploadError] = useState("");
  const [uploading, setUploading] = useState(false);

  // Filtered disease list for dropdown search
  const filteredDiseases = useMemo(
    () => diseaseList.filter(d => d.toLowerCase().includes(search.toLowerCase())),
    [search]
  );

  // Filter heatmap data by selected disease
  const filteredHeatmap = selectedDisease
    ? heatmapPoints.filter(p => p.disease === selectedDisease)
    : heatmapPoints;

  // Prepare points for leaflet.heat ([lat, lng, intensity])
  const heatPoints = filteredHeatmap.flatMap(p =>
    Array(p.count).fill([p.lat, p.lng, Math.min(0.2 + p.count / 25, 1)])
  );

  // Handle upload (add new heatmap point)
  const handleUpload = async (e) => {
    e.preventDefault();
    if (!search || !location) {
      setUploadError("Please select a disease and enter location.");
      return;
    }
    setUploading(true);
    const geo = await geocodeLocation(location);
    setUploading(false);
    if (!geo) {
      setUploadError("Location not found. Please enter a valid Kerala location.");
      return;
    }
    setHeatmapPoints([
      ...heatmapPoints,
      {
        lat: geo.lat,
        lng: geo.lng,
        disease: search,
        count: Math.floor(Math.random() * 20) + 1,
        location
      }
    ]);
    setUploadError("");
    setLocation("");
    setSelectedDisease(""); // Show common heatmap after upload
  };

  return (
    <div className="min-h-screen bg-[#F5F5F5] py-8 px-4">
      <div className="max-w-5xl mx-auto">
        {/* Main Heading */}
        <div className="font-bold text-2xl text-[#1E88E5] mb-6">Disease Heatmap</div>
        
        {/* Patient Information Form - Moved under heading */}
        <form className="mb-6 flex flex-col md:flex-row gap-4 max-w-2xl">
          <div className="flex-1">
            <label className="block text-sm font-medium text-gray-700 mb-1">Patient Phone Number</label>
            <input
              type="tel"
              value={phone}
              onChange={e => setPhone(e.target.value)}
              className="w-full border rounded px-3 py-2"
              placeholder="Enter phone number"
            />
          </div>
          <div className="flex-1">
            <label className="block text-sm font-medium text-gray-700 mb-1">Patient Address</label>
            <input
              type="text"
              value={address}
              onChange={e => setAddress(e.target.value)}
              className="w-full border rounded px-3 py-2"
              placeholder="Enter address"
            />
          </div>
        </form>

        {/* Disease Upload Form */}
        <form
          className="flex flex-col md:flex-row gap-4 mb-6 items-end"
          onSubmit={handleUpload}
        >
          <div className="flex-1">
            <label className="block text-[#666] text-sm mb-1">Disease Name</label>
            <input
              type="text"
              placeholder="Type or select disease"
              value={search}
              onChange={e => setSearch(e.target.value)}
              className="w-full border rounded px-3 py-2 mb-1"
              list="disease-list"
              autoComplete="off"
              disabled={uploading}
            />
            <datalist id="disease-list">
              {filteredDiseases.map(d => (
                <option key={d} value={d} />
              ))}
            </datalist>
          </div>
          <div className="flex-1">
            <label className="block text-[#666] text-sm mb-1">Location</label>
            <input
              type="text"
              placeholder="Enter location (city/town)"
              value={location}
              onChange={e => setLocation(e.target.value)}
              className="w-full border rounded px-3 py-2"
              disabled={uploading}
            />
          </div>
          <button
            type="submit"
            className="bg-[#1E88E5] text-white font-semibold px-6 py-2 rounded hover:bg-[#1565C0] transition"
            disabled={uploading}
          >
            {uploading ? "Locating..." : "Upload"}
          </button>
        </form>

        {/* Upload Error Display */}
        {uploadError && (
          <div className="text-[#EF4444] mb-4">{uploadError}</div>
        )}

        {/* Disease Filter Dropdown */}
        <div className="mb-4 flex gap-4">
          <select
            className="border rounded px-3 py-2"
            value={selectedDisease}
            onChange={e => setSelectedDisease(e.target.value)}
          >
            <option value="">Show All Diseases</option>
            {diseaseList.map(d => (
              <option key={d} value={d}>{d}</option>
            ))}
          </select>
        </div>

        {/* Map Container */}
        <div className="w-full h-[600px] rounded-xl overflow-hidden shadow bg-white">
          <MapContainer
            center={keralaCenter}
            zoom={7.5}
            style={{ width: "100%", height: "600px" }}
            scrollWheelZoom={true}
          >
            <TileLayer
              attribution='&copy; <a href="https://osm.org/copyright">OpenStreetMap</a> contributors'
              url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
            />
            <HeatLayer points={heatPoints} />
            {filteredHeatmap.map((p, idx) => (
              <Marker key={idx} position={[p.lat, p.lng]}>
                <Popup>
                  <div>
                    <b>{p.disease}</b><br />
                    Location: {p.location}<br />
                    Patients affected: <span style={{ color: "#EF4444", fontWeight: "bold" }}>{p.count}</span>
                  </div>
                </Popup>
              </Marker>
            ))}
          </MapContainer>
        </div>

        {/* Map Usage Tip */}
        <div className="mt-4 text-[#666] text-sm">
          <b>Tip:</b> Redder areas indicate more cases. Select a disease to view its spread. Click a marker to see patient count.
        </div>
      </div>
    </div>
  );
}
