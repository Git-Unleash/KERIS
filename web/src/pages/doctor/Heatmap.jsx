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

export default function Heatmap() {
  const [phone, setPhone] = useState("");
  const [address, setAddress] = useState("");
  const [selectedDisease, setSelectedDisease] = useState("");
  const [search, setSearch] = useState("");
  const [location, setLocation] = useState("");
  const [phoneNumber, setPhoneNumber] = useState("");
  const [homeAddress, setHomeAddress] = useState("");
  const [heatmapData, setHeatmapData] = useState([]);
  const [uploadError, setUploadError] = useState("");
  const [uploading, setUploading] = useState(false);
  const [loading, setLoading] = useState(true);
  const [statistics, setStatistics] = useState({});

  // Filtered disease list for dropdown search
  const filteredDiseases = useMemo(
    () => diseaseList.filter(d => d.toLowerCase().includes(search.toLowerCase())),
    [search]
  );

  // Fetch data from backend on component mount
  useEffect(() => {
    fetchDiseaseReports();
    fetchStatistics();
  }, []);

  // API call to fetch disease reports
  const fetchDiseaseReports = async () => {
    try {
      setLoading(true);
      const response = await fetch('http://localhost:3000/disease-reports');
      const data = await response.json();
      console.log('Fetched disease reports:', data);
      setHeatmapData(data);
    } catch (error) {
      console.error('Error fetching disease reports:', error);
      setUploadError('Failed to load disease reports from server');
    } finally {
      setLoading(false);
    }
  };

  // API call to fetch statistics
  const fetchStatistics = async () => {
    try {
      const response = await fetch('http://localhost:3000/disease-reports/stats');
      const data = await response.json();
      console.log('Fetched statistics:', data);
      setStatistics(data);
    } catch (error) {
      console.error('Error fetching statistics:', error);
    }
  };

  // Group data by location and aggregate diseases (for active cases only)
  const locationData = useMemo(() => {
    const grouped = {};
    
    heatmapData
      .filter(item => item.status === 'active') // Only show active cases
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
        
        // Count individual cases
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
    
    // Each individual case becomes one point
    return dataToUse.map(item => [
      item.lat, 
      item.lng, 
      0.8 // Fixed intensity for individual cases
    ]);
  }, [heatmapData, selectedDisease]);

  // Handle upload (add new disease data)
  const handleUpload = async (e) => {
    e.preventDefault();
    if (!search || !location || !phoneNumber || !homeAddress) {
      setUploadError("Please fill in all fields: Disease Name, Location, Phone Number, and Home Address.");
      return;
    }
    
    // Phone number validation
    const phoneRegex = /^(\+91|91)?[6-9]\d{9}$/;
    if (!phoneRegex.test(phoneNumber.replace(/\s+/g, ''))) {
      setUploadError("Please enter a valid Indian phone number (10 digits starting with 6-9).");
      return;
    }
    
    setUploading(true);
    
    try {
      const response = await fetch('http://localhost:3000/disease-reports', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          disease: search,
          location: location,
          phoneNumber: phoneNumber,
          homeAddress: homeAddress
        }),
      });

      const result = await response.json();
      console.log('Upload response:', result);
      
      if (response.ok) {
        // Refresh data from server
        await fetchDiseaseReports();
        await fetchStatistics();
        
        setUploadError("");
        setLocation("");
        setSearch("");
        setPhoneNumber("");
        setHomeAddress("");
        setSelectedDisease("");
      } else {
        setUploadError(result.message || 'Failed to add disease report');
      }
      
    } catch (error) {
      console.error('Upload error:', error);
      setUploadError("Network error. Please check your connection and try again.");
    } finally {
      setUploading(false);
    }
  };

  // Handle marking case as cured
  const handleMarkCured = async (caseId) => {
    try {
      const response = await fetch(`http://localhost:3000/disease-reports/${caseId}/mark-cured`, {
        method: 'PATCH'
      });

      const result = await response.json();
      console.log('Mark cured response:', result);

      if (response.ok) {
        await fetchDiseaseReports();
        await fetchStatistics();
      } else {
        console.error('Failed to mark as cured:', result);
      }
    } catch (error) {
      console.error('Error marking case as cured:', error);
    }
  };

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
        
        {/* Updated Form with Phone Number */}
        <div className="bg-white rounded-lg p-6 shadow mb-6">
          <h3 className="text-lg font-semibold text-[#333] mb-4">Report New Disease Case</h3>
          
          <form onSubmit={handleUpload} className="space-y-4">
            {/* First Row - Disease Name and Location */}
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-[#666] text-sm font-medium mb-2">
                  Disease Name <span className="text-red-500">*</span>
                </label>
                <input
                  type="text"
                  placeholder="Type or select disease"
                  value={search}
                  onChange={e => setSearch(e.target.value)}
                  className="w-full border border-gray-300 rounded-lg px-3 py-2 focus:ring-2 focus:ring-[#1E88E5] focus:border-transparent"
                  list="disease-list"
                  autoComplete="off"
                  disabled={uploading}
                  required
                />
                <datalist id="disease-list">
                  {filteredDiseases.map(d => (
                    <option key={d} value={d} />
                  ))}
                </datalist>
              </div>
              
              <div>
                <label className="block text-[#666] text-sm font-medium mb-2">
                  Location (City/Town) <span className="text-red-500">*</span>
                </label>
                <input
                  type="text"
                  placeholder="Enter location (e.g., Kochi, Trivandrum)"
                  value={location}
                  onChange={e => setLocation(e.target.value)}
                  className="w-full border border-gray-300 rounded-lg px-3 py-2 focus:ring-2 focus:ring-[#1E88E5] focus:border-transparent"
                  disabled={uploading}
                  required
                />
              </div>
            </div>

            {/* Second Row - Phone Number and Home Address */}
            <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
              <div>
                <label className="block text-[#666] text-sm font-medium mb-2">
                  Phone Number <span className="text-red-500">*</span>
                </label>
                <input
                  type="tel"
                  placeholder="+91 9876543210"
                  value={phoneNumber}
                  onChange={e => setPhoneNumber(e.target.value)}
                  className="w-full border border-gray-300 rounded-lg px-3 py-2 focus:ring-2 focus:ring-[#1E88E5] focus:border-transparent"
                  disabled={uploading}
                  required
                />
                <p className="text-xs text-gray-500 mt-1">Indian mobile number</p>
              </div>
              
              <div className="md:col-span-2">
                <label className="block text-[#666] text-sm font-medium mb-2">
                  Home Address <span className="text-red-500">*</span>
                </label>
                <textarea
                  placeholder="Enter detailed home address of the patient"
                  value={homeAddress}
                  onChange={e => setHomeAddress(e.target.value)}
                  className="w-full border border-gray-300 rounded-lg px-3 py-2 focus:ring-2 focus:ring-[#1E88E5] focus:border-transparent resize-none"
                  rows="2"
                  disabled={uploading}
                  required
                />
              </div>
            </div>

            {/* Submit Button */}
            <div className="flex justify-end pt-2">
              <button
                type="submit"
                className="bg-[#1E88E5] text-white font-semibold px-8 py-3 rounded-lg hover:bg-[#1565C0] transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
                disabled={uploading}
              >
                {uploading ? (
                  <span className="flex items-center gap-2">
                    <div className="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin"></div>
                    Adding...
                  </span>
                ) : (
                  "Add Disease Case"
                )}
              </button>
            </div>
          </form>
        </div>
        
        {uploadError && (
          <div className="text-[#EF4444] mb-4 p-4 bg-red-50 rounded-lg border border-red-200">
            <div className="flex items-center gap-2">
              <svg className="w-5 h-5 text-red-500" fill="currentColor" viewBox="0 0 20 20">
                <path fillRule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clipRule="evenodd" />
              </svg>
              {uploadError}
            </div>
          </div>
        )}
        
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
            
            {filteredLocationData.map((locationItem, idx) => (
              <Marker key={idx} position={[locationItem.lat, locationItem.lng]}>
                <Popup maxWidth={350}>
                  <div>
                    <div style={{ fontWeight: "bold", marginBottom: "8px", fontSize: "14px" }}>
                      Location: {locationItem.location}
                    </div>
                    
                    <div style={{ fontSize: "12px", lineHeight: "1.6" }}>
                      {Object.entries(locationItem.diseases)
                        .sort(([,a], [,b]) => b - a)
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

                    {/* Individual cases for this location */}
                    <div style={{ marginTop: "8px", maxHeight: "200px", overflow: "auto" }}>
                      <div style={{ fontSize: "11px", fontWeight: "bold", marginBottom: "4px" }}>
                        Recent Cases:
                      </div>
                      {locationItem.cases.slice(0, 5).map((caseItem, caseIdx) => (
                        <div key={caseIdx} style={{ 
                          fontSize: "10px", 
                          padding: "6px", 
                          backgroundColor: "#f8f9fa", 
                          margin: "3px 0",
                          borderRadius: "4px",
                          borderLeft: "3px solid #1E88E5",
                          display: "flex",
                          justifyContent: "space-between",
                          alignItems: "center"
                        }}>
                          <div style={{ flex: 1 }}>
                            <div style={{ fontWeight: "bold" }}>{caseItem.disease}</div>
                            <div>Phone: {caseItem.phoneNumber}</div>
                            <div>Address: {caseItem.homeAddress.substring(0, 30)}...</div>
                            <div>Reported: {new Date(caseItem.createdAt).toLocaleDateString()}</div>
                          </div>
                          <button
                            onClick={() => handleMarkCured(caseItem._id)}
                            style={{
                              fontSize: "9px",
                              padding: "4px 8px",
                              backgroundColor: "#10B981",
                              color: "white",
                              border: "none",
                              borderRadius: "3px",
                              cursor: "pointer",
                              marginLeft: "8px"
                            }}
                            title="Mark as Cured"
                          >
                            Mark Cured
                          </button>
                        </div>
                      ))}
                      {locationItem.cases.length > 5 && (
                        <div style={{ fontSize: "10px", color: "#666", textAlign: "center", marginTop: "4px" }}>
                          ...and {locationItem.cases.length - 5} more cases
                        </div>
                      )}
                    </div>
                  </div>
                </Popup>
              </Marker>
            ))}
          </MapContainer>
        </div>
        
        <div className="mt-4 text-[#666] text-sm">
          <b>Tip:</b> Redder areas indicate more active cases. Select a disease to view its specific spread. 
          Click a marker to see case details and mark cases as cured.
        </div>
        
        {/* Statistics Panel */}
        <div className="mt-6 bg-white rounded-lg p-4 shadow">
          <h3 className="font-semibold text-[#333] mb-3">Disease Statistics</h3>
          <div className="grid grid-cols-2 md:grid-cols-5 gap-4">
            <div className="text-center">
              <div className="text-2xl font-bold text-[#1E88E5]">{statistics.totalLocations || 0}</div>
              <div className="text-sm text-[#666]">Affected Locations</div>
            </div>
            <div className="text-center">
              <div className="text-2xl font-bold text-[#EF4444]">
                {statistics.totalActiveCases || 0}
              </div>
              <div className="text-sm text-[#666]">Active Cases</div>
            </div>
            <div className="text-center">
              <div className="text-2xl font-bold text-[#10B981]">
                {statistics.totalCuredCases || 0}
              </div>
              <div className="text-sm text-[#666]">Cured Cases</div>
            </div>
            <div className="text-center">
              <div className="text-2xl font-bold text-[#F59E0B]">
                {statistics.diseaseTypes || 0}
              </div>
              <div className="text-sm text-[#666]">Disease Types</div>
            </div>
            <div className="text-center">
              <div className="text-2xl font-bold text-[#9333EA]">
                {selectedDisease ? 
                  (statistics.casesByDisease?.[selectedDisease] || 0)
                  : ((statistics.totalActiveCases || 0) + (statistics.totalCuredCases || 0))
                }
              </div>
              <div className="text-sm text-[#666]">
                {selectedDisease ? `${selectedDisease} Cases` : "Total Cases"}
              </div>
            </div>
          </div>

          {/* Disease breakdown */}
          {statistics.casesByDisease && Object.keys(statistics.casesByDisease).length > 0 && (
            <div className="mt-6">
              <h4 className="font-medium text-[#333] mb-3">Cases by Disease:</h4>
              <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-3">
                {Object.entries(statistics.casesByDisease)
                  .sort(([,a], [,b]) => b - a)
                  .map(([disease, count]) => (
                    <div key={disease} className="bg-gray-50 rounded-lg p-3 text-center">
                      <div className="font-semibold text-[#333]">{disease}</div>
                      <div className="text-lg font-bold text-[#1E88E5]">{count}</div>
                    </div>
                  ))
                }
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

