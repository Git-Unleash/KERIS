import React, { useState, useMemo, useRef, useEffect } from "react";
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

const keralaCenter = [10.8505, 76.2711];

// --- DUMMY DATA ---
const dummyHeatmapData = [
  {
    lat: 9.9312,
    lng: 76.2673,
    location: "Kochi",
    disease: "COVID-19",
    status: "active",
    createdAt: new Date().toISOString()
  },
  {
    lat: 8.5241,
    lng: 76.9366,
    location: "Trivandrum",
    disease: "Dengue",
    status: "active",
    createdAt: new Date().toISOString()
  },
  {
    lat: 10.8505,
    lng: 76.2711,
    location: "Palakkad",
    disease: "Malaria",
    status: "active",
    createdAt: new Date().toISOString()
  },
  {
    lat: 11.2588,
    lng: 75.7804,
    location: "Kozhikode",
    disease: "Tuberculosis",
    status: "active",
    createdAt: new Date().toISOString()
  },
  {
    lat: 9.4981,
    lng: 76.3388,
    location: "Alappuzha",
    disease: "Hepatitis",
    status: "active",
    createdAt: new Date().toISOString()
  },
  {
    lat: 10.5276,
    lng: 76.2144,
    location: "Thrissur",
    disease: "COVID-19",
    status: "active",
    createdAt: new Date().toISOString()
  },
  {
    lat: 8.8932,
    lng: 76.6141,
    location: "Kollam",
    disease: "Dengue",
    status: "active",
    createdAt: new Date().toISOString()
  }
];

function HeatLayer({ points }) {
  const map = useMap();
  const layerRef = useRef();

  useEffect(() => {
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

export default function AdminHeatmap() {
  const [selectedDisease, setSelectedDisease] = useState("");
  const [heatmapData, setHeatmapData] = useState([]);
  const [loading, setLoading] = useState(true);
  const [uploadError, setUploadError] = useState("");

  // Use dummy data on mount
  useEffect(() => {
    setLoading(true);
    setTimeout(() => {
      setHeatmapData(dummyHeatmapData);
      setLoading(false);
    }, 500); // Simulate loading
  }, []);

  // Group data by location and aggregate diseases (for active cases only)
  const locationData = useMemo(() => {
    const grouped = {};
    heatmapData
      .filter(item => item.status === 'active')
      .forEach(item => {
        const key = `${item.lat}-${item.lng}-${item.location}`;
        if (!grouped[key]) {
          grouped[key] = {
            lat: item.lat,
            lng: item.lng,
            location: item.location,
            diseases: {},
            totalCount: 0,
            cases: []
          };
        }
        grouped[key].diseases[item.disease] =
          (grouped[key].diseases[item.disease] || 0) + 1;
        grouped[key].totalCount += 1;
        grouped[key].cases.push(item);
      });
    return Object.values(grouped);
  }, [heatmapData]);

  // Filter location data by selected disease
  const filteredLocationData = useMemo(() => {
    if (!selectedDisease) return locationData;
    return locationData.filter(loc => loc.diseases[selectedDisease]);
  }, [locationData, selectedDisease]);

  // Prepare points for leaflet.heat ([lat, lng, intensity])
  const heatPoints = useMemo(() => {
    let dataToUse = [];
    if (selectedDisease) {
      dataToUse = heatmapData.filter(item =>
        item.disease === selectedDisease && item.status === 'active'
      );
    } else {
      dataToUse = heatmapData.filter(item => item.status === 'active');
    }
    return dataToUse.map(item => [
      item.lat,
      item.lng,
      0.8
    ]);
  }, [heatmapData, selectedDisease]);

  // Disease counts for display below the map
  const diseaseCounts = useMemo(() => {
    const counts = {};
    heatmapData
      .filter(item => item.status === 'active')
      .forEach(item => {
        counts[item.disease] = (counts[item.disease] || 0) + 1;
      });
    return counts;
  }, [heatmapData]);

  if (loading) {
    return (
      <div className="min-h-screen bg-[#F5F5F5] py-8 px-4 flex items-center justify-center">
        <div className="text-center">
          <div className="animate-spin rounded-full h-32 w-32 border-b-2 border-[#1E88E5] mx-auto"></div>
          <p className="mt-4 text-[#666]">Loading disease reports...</p>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-[#F5F5F5] py-8 px-4">
      <div className="max-w-6xl mx-auto">
        <div className="font-bold text-2xl text-[#1E88E5] mb-6">Disease Heatmap</div>
        <div className="mb-4 flex gap-4 items-center">
          <select
            className="border rounded-lg px-3 py-2 focus:ring-2 focus:ring-[#1E88E5] focus:border-transparent"
            value={selectedDisease}
            onChange={e => setSelectedDisease(e.target.value)}
          >
            <option value="">Show All Diseases</option>
            {diseaseList.map(d => (
              <option key={d} value={d}>{d}</option>
            ))}
          </select>
          <div className="text-sm text-[#666]">
            Showing {filteredLocationData.length} locations with active cases
            {selectedDisease && ` (${selectedDisease})`}
          </div>
        </div>
        <div className="w-full h-[600px] rounded-xl overflow-hidden shadow bg-white z-0 relative">
          <MapContainer
            center={keralaCenter}
            zoom={7.5}
            style={{ width: "100%", height: "600px" }}
            scrollWheelZoom={true}
            className="z-0"
          >
            <TileLayer
              attribution='&copy; <a href="https://osm.org/copyright">OpenStreetMap</a> contributors'
              url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
            />
            <HeatLayer points={heatPoints} />
            {filteredLocationData.map((locationItem, idx) => (
              <Marker key={idx} position={[locationItem.lat, locationItem.lng]}>
                <Popup maxWidth={350}>
                  <div>
                    <div style={{ fontWeight: "bold", marginBottom: "8px", fontSize: "14px" }}>
                      Location: {locationItem.location}
                    </div>
                    <div style={{ fontSize: "12px", lineHeight: "1.6" }}>
                      {Object.entries(locationItem.diseases)
                        .sort(([, a], [, b]) => b - a)
                        .map(([disease, count], diseaseIdx) => (
                          <div key={diseaseIdx} style={{ marginBottom: "2px" }}>
                            <span style={{
                              color: selectedDisease === disease ? "#EF4444" : "#333",
                              fontWeight: selectedDisease === disease ? "bold" : "normal"
                            }}>
                              {disease}
                            </span>
                            <span style={{ color: "#EF4444", fontWeight: "bold" }}>
                              = {count}
                            </span>
                          </div>
                        ))
                      }
                    </div>
                    <div style={{
                      marginTop: "8px",
                      paddingTop: "6px",
                      borderTop: "1px solid #eee",
                      fontSize: "11px",
                      color: "#666"
                    }}>
                      Total active cases: <span style={{ fontWeight: "bold", color: "#EF4444" }}>
                        {locationItem.totalCount}
                      </span>
                    </div>
                  </div>
                </Popup>
              </Marker>
            ))}
          </MapContainer>
        </div>
        {/* Disease counts below the map */}
        <div className="mt-6">
          <h3 className="font-semibold text-[#333] mb-3">Disease Distribution</h3>
          <div className="space-y-3">
            {Object.entries(diseaseCounts)
              .sort(([, a], [, b]) => b - a)
              .map(([disease, count]) => (
                <div
                  key={disease}
                  className="flex items-center justify-between bg-white rounded-lg px-4 py-3 border"
                >
                  <div className="flex items-center gap-3">
                    <span
                      className="inline-block w-3 h-3 rounded-full"
                      style={{
                        background:
                          disease === "COVID-19"
                            ? "#EF4444"
                            : disease === "Dengue"
                            ? "#FB923C"
                            : disease === "Tuberculosis"
                            ? "#FACC15"
                            : disease === "Hepatitis"
                            ? "#22C55E"
                            : disease === "Malaria"
                            ? "#3B82F6"
                            : disease === "Typhoid"
                            ? "#A78BFA"
                            : "#6B7280"
                      }}
                    ></span>
                    <span className="font-semibold text-gray-800">{disease}</span>
                  </div>
                  <span className="font-semibold text-gray-700">{count} cases</span>
                </div>
              ))}
          </div>
        </div>
        {uploadError && (
          <div className="text-[#EF4444] mt-4 p-4 bg-red-50 rounded-lg border border-red-200">
            <div className="flex items-center gap-2">
              <svg className="w-5 h-5 text-red-500" fill="currentColor" viewBox="0 0 20 20">
                <path fillRule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clipRule="evenodd" />
              </svg>
              {uploadError}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}