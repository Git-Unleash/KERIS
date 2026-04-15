// AdminDashboard.jsx
import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';

// SVG Icons for the dashboard
const DashboardIcon = ({ className }) => (
  <svg className={className} width="24" height="24" viewBox="0 0 24 24" fill="none">
    <rect x="3" y="3" width="7" height="7" rx="1" stroke="currentColor" strokeWidth="2"/>
    <rect x="14" y="3" width="7" height="7" rx="1" stroke="currentColor" strokeWidth="2"/>
    <rect x="14" y="14" width="7" height="7" rx="1" stroke="currentColor" strokeWidth="2"/>
    <rect x="3" y="14" width="7" height="7" rx="1" stroke="currentColor" strokeWidth="2"/>
  </svg>
);

const UsersIcon = ({ className }) => (
  <svg className={className} width="24" height="24" viewBox="0 0 24 24" fill="none">
    <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" stroke="currentColor" strokeWidth="2"/>
    <circle cx="9" cy="7" r="4" stroke="currentColor" strokeWidth="2"/>
    <path d="M22 21v-2a4 4 0 0 0-3-3.87" stroke="currentColor" strokeWidth="2"/>
    <path d="M16 3.13a4 4 0 0 1 0 7.75" stroke="currentColor" strokeWidth="2"/>
  </svg>
);

const DoctorsIcon = ({ className }) => (
  <svg className={className} width="24" height="24" viewBox="0 0 24 24" fill="none">
    <path d="M22 12h-4l-3 9L9 3l-3 9H2" stroke="currentColor" strokeWidth="2"/>
  </svg>
);

const ReportsIcon = ({ className }) => (
  <svg className={className} width="24" height="24" viewBox="0 0 24 24" fill="none">
    <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" stroke="currentColor" strokeWidth="2"/>
    <polyline points="14,2 14,8 20,8" stroke="currentColor" strokeWidth="2"/>
    <line x1="16" y1="13" x2="8" y2="13" stroke="currentColor" strokeWidth="2"/>
    <line x1="16" y1="17" x2="8" y2="17" stroke="currentColor" strokeWidth="2"/>
    <polyline points="10,9 9,9 8,9" stroke="currentColor" strokeWidth="2"/>
  </svg>
);

const LogoutIcon = ({ className }) => (
  <svg className={className} width="24" height="24" viewBox="0 0 24 24" fill="none">
    <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" stroke="currentColor" strokeWidth="2"/>
    <polyline points="16,17 21,12 16,7" stroke="currentColor" strokeWidth="2"/>
    <line x1="21" y1="12" x2="9" y2="12" stroke="currentColor" strokeWidth="2"/>
  </svg>
);

const HeartIcon = ({ className }) => (
  <svg className={className} width="32" height="32" viewBox="0 0 32 32" fill="none">
    <path
      d="M16 27.2s-7.6-6.16-10.56-9.68C2.48 15.28 1.6 13.36 1.6 11.28 1.6 7.28 4.88 4 8.88 4c2.08 0 4.08.96 5.36 2.56C15.92 4.96 17.92 4 20 4c4 0 7.28 3.28 7.28 7.28 0 2.08-.88 4-3.84 6.24C20.6 21.04 16 27.2 16 27.2z"
      fill="currentColor"
    />
  </svg>
);

// New Icons for Doctor Management
const PlusIcon = ({ className }) => (
  <svg className={className} width="20" height="20" viewBox="0 0 20 20" fill="none">
    <path d="M10 4V16M4 10H16" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
  </svg>
);

const TrashIcon = ({ className }) => (
  <svg className={className} width="16" height="16" viewBox="0 0 16 16" fill="none">
    <path d="M6 2V1a1 1 0 0 1 1-1h2a1 1 0 0 1 1 1v1h4v2H2V2h4ZM3 4h10l-1 10H4L3 4Z" fill="currentColor"/>
  </svg>
);

const CloseIcon = ({ className }) => (
  <svg className={className} width="20" height="20" viewBox="0 0 20 20" fill="none">
    <path d="M15 5L5 15M5 5l10 10" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
  </svg>
);

// Color constants
const TRUST_BLUE = '#1E88E5';
const TRUST_BLUE_DARK = '#1565C0';
const WHITE = '#FFFFFF';
const LIGHT_GRAY_BG = '#F8FAFC';
const DARK_GRAY = '#1F2937';
const MEDIUM_GRAY = '#6B7280';
const SUCCESS_GREEN = '#10B981';
const WARNING_ORANGE = '#F59E0B';
const ERROR_RED = '#EF4444';

export default function AdminDashboard() {
  const [activeTab, setActiveTab] = useState('dashboard');
  const [loading, setLoading] = useState(true);
  const [dashboardData, setDashboardData] = useState({
    totalDoctors: 0,
    totalPatients: 0,
    totalAppointments: 0,
    totalDistricts: 0
  });
  const [doctors, setDoctors] = useState([]);
  const [admins, setAdmins] = useState([]);
  
  // Modal states
  const [showCreateModal, setShowCreateModal] = useState(false);
  const [showDeleteModal, setShowDeleteModal] = useState(false);
  const [selectedDoctor, setSelectedDoctor] = useState(null);
  const [createDoctorForm, setCreateDoctorForm] = useState({
    email: '',
    password: '',
    district: ''
  });
  const [formErrors, setFormErrors] = useState({});
  const [submitLoading, setSubmitLoading] = useState(false);
  
  const navigate = useNavigate();

  // Get user info from sessionStorage
  const userEmail = sessionStorage.getItem('user_email');
  const userRole = sessionStorage.getItem('user_role');
  const accessToken = sessionStorage.getItem('access_token');

  useEffect(() => {
    // Check if user is authenticated and is admin
    if (!accessToken || userRole !== 'admin') {
      navigate('/');
      return;
    }
    
    fetchDashboardData();
  }, [accessToken, userRole, navigate]);

  const fetchDashboardData = async () => {
    setLoading(true);
    try {
      // Fetch doctors and admins data
      const [doctorsResponse, adminsResponse] = await Promise.all([
        fetch('http://localhost:3000/doctors', {
          headers: {
            'Authorization': `Bearer ${accessToken}`,
            'Content-Type': 'application/json'
          }
        }),
        fetch('http://localhost:3000/admins', {
          headers: {
            'Authorization': `Bearer ${accessToken}`,
            'Content-Type': 'application/json'
          }
        })
      ]);

      if (doctorsResponse.ok && adminsResponse.ok) {
        const doctorsData = await doctorsResponse.json();
        const adminsData = await adminsResponse.json();
        
        setDoctors(doctorsData);
        setAdmins(adminsData);
        
        // Update dashboard stats
        setDashboardData({
          totalDoctors: doctorsData.length,
          totalPatients: 1250, // Mock data - replace with actual API
          totalAppointments: 845, // Mock data - replace with actual API
          totalDistricts: [...new Set([...doctorsData.map(d => d.district), ...adminsData.map(a => a.district)])].length
        });
      }
    } catch (error) {
      console.error('Failed to fetch dashboard data:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleLogout = () => {
    sessionStorage.removeItem('access_token');
    sessionStorage.removeItem('user_email');
    sessionStorage.removeItem('user_role');
    sessionStorage.removeItem('user_district');
    navigate('/');
  };

  // Delete Doctor Functions
  const handleDeleteDoctor = async () => {
    if (!selectedDoctor) return;
    
    setSubmitLoading(true);
    try {
      const response = await fetch(`http://localhost:3000/doctors/${selectedDoctor._id}`, {
        method: 'DELETE',
        headers: {
          'Authorization': `Bearer ${accessToken}`,
          'Content-Type': 'application/json'
        }
      });

      if (response.ok) {
        setDoctors(doctors.filter(doctor => doctor._id !== selectedDoctor._id));
        setDashboardData(prev => ({ ...prev, totalDoctors: prev.totalDoctors - 1 }));
        setShowDeleteModal(false);
        setSelectedDoctor(null);
        alert('Doctor deleted successfully!');
      } else {
        const errorData = await response.json().catch(() => ({}));
        throw new Error(errorData.message || 'Failed to delete doctor');
      }
    } catch (error) {
      console.error('Error deleting doctor:', error);
      alert(error.message || 'Failed to delete doctor. Please try again.');
    } finally {
      setSubmitLoading(false);
    }
  };

  // Create Doctor Modal Component
  const CreateDoctorModal = () => {
    const [touched, setTouched] = useState({});

    const validateForm = () => {
      const errors = {};
      if (!createDoctorForm.email) errors.email = 'Email is required';
      else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(createDoctorForm.email)) {
        errors.email = 'Please enter a valid email address';
      }
      if (!createDoctorForm.password) errors.password = 'Password is required';
      else if (createDoctorForm.password.length < 6) {
        errors.password = 'Password must be at least 6 characters';
      }
      if (!createDoctorForm.district) errors.district = 'District is required';
      return errors;
    };

    const handleInputChange = (field, value) => {
      setCreateDoctorForm({...createDoctorForm, [field]: value});
      
      // Clear error for this field when user starts typing
      if (formErrors[field]) {
        const newErrors = {...formErrors};
        delete newErrors[field];
        setFormErrors(newErrors);
      }
    };

    const handleInputBlur = (field) => {
      setTouched({...touched, [field]: true});
      
      // Validate only this field on blur
      const errors = validateForm();
      if (errors[field] && touched[field]) {
        setFormErrors({...formErrors, [field]: errors[field]});
      }
    };

    const handleCreateSubmit = async (e) => {
      e.preventDefault();
      
      // Mark all fields as touched
      setTouched({ email: true, password: true, district: true });
      
      // Validate entire form
      const errors = validateForm();
      setFormErrors(errors);

      if (Object.keys(errors).length > 0) {
        return;
      }

      setSubmitLoading(true);

      try {
        const response = await fetch('http://localhost:3000/doctors/create', {
          method: 'POST',
          headers: {
            'Authorization': `Bearer ${accessToken}`,
            'Content-Type': 'application/json'
          },
          body: JSON.stringify(createDoctorForm)
        });

        if (response.ok) {
          const newDoctor = await response.json();
          setDoctors([...doctors, newDoctor]);
          setDashboardData(prev => ({ ...prev, totalDoctors: prev.totalDoctors + 1 }));
          
          // Reset form and close modal
          handleModalClose();
          alert('Doctor created successfully!');
        } else {
          const errorData = await response.json().catch(() => ({}));
          throw new Error(errorData.message || 'Failed to create doctor');
        }
      } catch (error) {
        console.error('Error creating doctor:', error);
        alert(error.message || 'Failed to create doctor. Please try again.');
      } finally {
        setSubmitLoading(false);
      }
    };

    const handleModalClose = () => {
      setShowCreateModal(false);
      setCreateDoctorForm({ email: '', password: '', district: '' });
      setFormErrors({});
      setTouched({});
    };

    return (
      <div className={`fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 ${showCreateModal ? 'block' : 'hidden'}`}>
        <div className="bg-white rounded-lg p-6 w-full max-w-md mx-4">
          <div className="flex justify-between items-center mb-4">
            <h3 className="text-lg font-semibold text-gray-900">Create New Doctor</h3>
            <button
              onClick={handleModalClose}
              className="text-gray-400 hover:text-gray-600"
            >
              <CloseIcon className="w-5 h-5" />
            </button>
          </div>
          
          <form onSubmit={handleCreateSubmit}>
            <div className="mb-4">
              <label className="block text-sm font-medium text-gray-700 mb-1">
                Email Address
              </label>
              <input
                type="email"
                value={createDoctorForm.email}
                onChange={(e) => handleInputChange('email', e.target.value)}
                onBlur={() => handleInputBlur('email')}
                className={`w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 ${
                  formErrors.email ? 'border-red-500' : 'border-gray-300'
                }`}
                placeholder="Enter doctor's email"
              />
              {formErrors.email && touched.email && (
                <p className="text-red-500 text-xs mt-1">{formErrors.email}</p>
              )}
            </div>

            <div className="mb-4">
              <label className="block text-sm font-medium text-gray-700 mb-1">
                Password
              </label>
              <input
                type="password"
                value={createDoctorForm.password}
                onChange={(e) => handleInputChange('password', e.target.value)}
                onBlur={() => handleInputBlur('password')}
                className={`w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 ${
                  formErrors.password ? 'border-red-500' : 'border-gray-300'
                }`}
                placeholder="Enter password (min 6 characters)"
              />
              {formErrors.password && touched.password && (
                <p className="text-red-500 text-xs mt-1">{formErrors.password}</p>
              )}
            </div>

            <div className="mb-6">
              <label className="block text-sm font-medium text-gray-700 mb-1">
                District
              </label>
              <select
                value={createDoctorForm.district}
                onChange={(e) => handleInputChange('district', e.target.value)}
                onBlur={() => handleInputBlur('district')}
                className={`w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 ${
                  formErrors.district ? 'border-red-500' : 'border-gray-300'
                }`}
              >
                <option value="">Select District</option>
                <option value="Kollam">Kollam</option>
                <option value="Thiruvananthapuram">Thiruvananthapuram</option>
                <option value="Pathanamthitta">Pathanamthitta</option>
                <option value="Alappuzha">Alappuzha</option>
                <option value="Kottayam">Kottayam</option>
                <option value="Idukki">Idukki</option>
                <option value="Ernakulam">Ernakulam</option>
                <option value="Thrissur">Thrissur</option>
                <option value="Palakkad">Palakkad</option>
                <option value="Malappuram">Malappuram</option>
                <option value="Kozhikode">Kozhikode</option>
                <option value="Wayanad">Wayanad</option>
                <option value="Kannur">Kannur</option>
                <option value="Kasaragod">Kasaragod</option>
              </select>
              {formErrors.district && touched.district && (
                <p className="text-red-500 text-xs mt-1">{formErrors.district}</p>
              )}
            </div>

            <div className="flex justify-end space-x-3">
              <button
                type="button"
                onClick={handleModalClose}
                className="px-4 py-2 text-gray-600 border border-gray-300 rounded-md hover:bg-gray-50"
                disabled={submitLoading}
              >
                Cancel
              </button>
              <button
                type="submit"
                disabled={submitLoading}
                className="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 disabled:opacity-50 flex items-center"
              >
                {submitLoading ? (
                  <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white mr-2"></div>
                ) : null}
                {submitLoading ? 'Creating...' : 'Create Doctor'}
              </button>
            </div>
          </form>
        </div>
      </div>
    );
  };

  const DeleteConfirmModal = () => (
    <div className={`fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 ${showDeleteModal ? 'block' : 'hidden'}`}>
      <div className="bg-white rounded-lg p-6 w-full max-w-md mx-4">
        <div className="flex justify-between items-center mb-4">
          <h3 className="text-lg font-semibold text-gray-900">Delete Doctor</h3>
          <button
            onClick={() => setShowDeleteModal(false)}
            className="text-gray-400 hover:text-gray-600"
          >
            <CloseIcon className="w-5 h-5" />
          </button>
        </div>
        
        <p className="text-gray-600 mb-6">
          Are you sure you want to delete <strong>{selectedDoctor?.email}</strong>? 
          This action cannot be undone.
        </p>

        <div className="flex justify-end space-x-3">
          <button
            onClick={() => setShowDeleteModal(false)}
            className="px-4 py-2 text-gray-600 border border-gray-300 rounded-md hover:bg-gray-50"
            disabled={submitLoading}
          >
            Cancel
          </button>
          <button
            onClick={handleDeleteDoctor}
            disabled={submitLoading}
            className="px-4 py-2 bg-red-600 text-white rounded-md hover:bg-red-700 disabled:opacity-50 flex items-center"
          >
            {submitLoading ? (
              <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white mr-2"></div>
            ) : null}
            {submitLoading ? 'Deleting...' : 'Delete'}
          </button>
        </div>
      </div>
    </div>
  );

  const StatCard = ({ title, value, color, icon: Icon, change }) => (
    <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-6 hover:shadow-md transition-shadow">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-sm font-medium text-gray-600">{title}</p>
          <p className="text-3xl font-bold text-gray-900 mt-2">{value}</p>
          {change && (
            <p className={`text-sm mt-1 ${change.positive ? 'text-green-600' : 'text-red-600'}`}>
              {change.positive ? '↗' : '↘'} {change.value}
            </p>
          )}
        </div>
        <div 
          className="p-3 rounded-lg"
          style={{ backgroundColor: `${color}15`, color: color }}
        >
          <Icon className="w-8 h-8" />
        </div>
      </div>
    </div>
  );

  const UserTable = ({ title, users, type }) => (
    <div className="bg-white rounded-xl shadow-sm border border-gray-100">
      <div className="p-6 border-b border-gray-100 flex justify-between items-center">
        <h3 className="text-lg font-semibold text-gray-900">{title}</h3>
        {type === 'doctors' && (
          <button
            onClick={() => setShowCreateModal(true)}
            className="flex items-center px-3 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 text-sm"
          >
            <PlusIcon className="w-4 h-4 mr-2" />
            Add Doctor
          </button>
        )}
      </div>
      <div className="overflow-x-auto">
        <table className="w-full">
          <thead className="bg-gray-50">
            <tr>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Email
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Role
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                District
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Status
              </th>
              {type === 'doctors' && (
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                  Actions
                </th>
              )}
            </tr>
          </thead>
          <tbody className="bg-white divide-y divide-gray-200">
            {users.map((user, index) => (
              <tr key={user._id || index} className="hover:bg-gray-50">
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                  {user.email}
                </td>
                <td className="px-6 py-4 whitespace-nowrap">
                  <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${
                    user.role === 'doctor' 
                      ? 'bg-blue-100 text-blue-800' 
                      : 'bg-purple-100 text-purple-800'
                  }`}>
                    {user.role}
                  </span>
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                  {user.district || 'N/A'}
                </td>
                <td className="px-6 py-4 whitespace-nowrap">
                  <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
                    Active
                  </span>
                </td>
                {type === 'doctors' && (
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                    <button
                      onClick={() => {
                        setSelectedDoctor(user);
                        setShowDeleteModal(true);
                      }}
                      className="text-red-600 hover:text-red-800 p-1"
                      title="Delete doctor"
                    >
                      <TrashIcon className="w-4 h-4" />
                    </button>
                  </td>
                )}
              </tr>
            ))}
          </tbody>
        </table>
        {users.length > 5 && (
          <div className="px-6 py-3 bg-gray-50 text-center">
            <button className="text-sm text-blue-600 hover:text-blue-800 font-medium">
              View all {users.length} {type}
            </button>
          </div>
        )}
      </div>
    </div>
  );

  if (loading) {
    return (
      <div className="min-h-screen bg-gray-100 flex items-center justify-center">
        <div className="text-center">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600 mx-auto"></div>
          <p className="mt-4 text-gray-600">Loading dashboard...</p>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gray-100">
      {/* Top Navigation */}
      <nav className="bg-white shadow-sm border-b border-gray-200">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex justify-between items-center h-16">
            {/* Logo */}
            <div className="flex items-center">
              <HeartIcon className="h-8 w-8 text-blue-600 mr-3" />
              <div>
                <h1 className="text-xl font-bold text-blue-600">KERIS</h1>
                <p className="text-xs text-gray-500 -mt-1">Admin Dashboard</p>
              </div>
            </div>
            
            {/* User Info & Logout */}
            <div className="flex items-center space-x-4">
              <div className="text-right">
                <p className="text-sm font-medium text-gray-900">{userEmail}</p>
                <p className="text-xs text-gray-500 capitalize">{userRole} Panel</p>
              </div>
              <button
                onClick={handleLogout}
                className="flex items-center px-3 py-2 text-sm text-gray-600 hover:text-gray-900 hover:bg-gray-100 rounded-md transition-colors"
              >
                <LogoutIcon className="w-4 h-4 mr-2" />
                Logout
              </button>
            </div>
          </div>
        </div>
      </nav>

      {/* Main Content */}
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        {/* Welcome Section */}
        <div className="mb-8">
          <h2 className="text-2xl font-bold text-gray-900">Welcome back, Admin!</h2>
          <p className="text-gray-600 mt-1">Here's what's happening with your healthcare system today.</p>
        </div>

        {/* Stats Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
          <StatCard
            title="Total Doctors"
            value={dashboardData.totalDoctors}
            color={TRUST_BLUE}
            icon={DoctorsIcon}
            change={{ positive: true, value: "+12%" }}
          />
          <StatCard
            title="Total Patients"
            value={dashboardData.totalPatients.toLocaleString()}
            color={SUCCESS_GREEN}
            icon={UsersIcon}
            change={{ positive: true, value: "+8%" }}
          />
          <StatCard
            title="Appointments Today"
            value={dashboardData.totalAppointments}
            color={WARNING_ORANGE}
            icon={ReportsIcon}
            change={{ positive: false, value: "-2%" }}
          />
          <StatCard
            title="Active Districts"
            value={dashboardData.totalDistricts}
            color={ERROR_RED}
            icon={DashboardIcon}
            change={{ positive: true, value: "+1" }}
          />
        </div>

        {/* Tables Section */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
          <UserTable title="Doctor Management" users={doctors} type="doctors" />
          <UserTable title="System Administrators" users={admins} type="administrators" />
        </div>

        {/* Quick Actions */}
        <div className="mt-8 bg-white rounded-xl shadow-sm border border-gray-100 p-6">
          <h3 className="text-lg font-semibold text-gray-900 mb-4">Quick Actions</h3>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
            <button 
              onClick={() => setShowCreateModal(true)}
              className="p-4 border border-gray-200 rounded-lg hover:border-blue-300 hover:bg-blue-50 transition-colors text-center"
            >
              <DoctorsIcon className="w-8 h-8 text-blue-600 mx-auto mb-2" />
              <p className="font-medium text-gray-900">Add New Doctor</p>
              <p className="text-sm text-gray-500">Register a new healthcare provider</p>
            </button>
            <button className="p-4 border border-gray-200 rounded-lg hover:border-green-300 hover:bg-green-50 transition-colors text-center">
              <UsersIcon className="w-8 h-8 text-green-600 mx-auto mb-2" />
              <p className="font-medium text-gray-900">Manage Patients</p>
              <p className="text-sm text-gray-500">View and manage patient records</p>
            </button>
            <button className="p-4 border border-gray-200 rounded-lg hover:border-purple-300 hover:bg-purple-50 transition-colors text-center">
              <ReportsIcon className="w-8 h-8 text-purple-600 mx-auto mb-2" />
              <p className="font-medium text-gray-900">Generate Reports</p>
              <p className="text-sm text-gray-500">Create system analytics reports</p>
            </button>
          </div>
        </div>
      </div>

      {/* Modals */}
      <CreateDoctorModal />
      <DeleteConfirmModal />
    </div>
  );
}
