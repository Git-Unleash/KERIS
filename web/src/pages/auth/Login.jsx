import React, { useState, useEffect } from 'react';
import { useNavigate } from "react-router-dom";

// SVG outline icons for professional look
const HeartIcon = ({ className }) => (
  <svg className={className} width="40" height="40" viewBox="0 0 40 40" fill="none" aria-hidden="true">
    <path
      d="M20 34s-9.5-7.7-13.2-12.1C3.1 19.1 2 16.7 2 14.1 2 9.1 6.1 5 11.1 5c2.6 0 5.1 1.2 6.7 3.2C19.9 6.2 22.4 5 25 5c5 0 9.1 4.1 9.1 9.1 0 2.6-1.1 5-4.8 7.8C29.5 26.3 20 34 20 34z"
      stroke="#fff"
      strokeWidth="2"
      fill="none"
      strokeLinejoin="round"
    />
  </svg>
);

const UserIcon = ({ className }) => (
  <svg className={className} width="22" height="22" viewBox="0 0 22 22" fill="none" aria-hidden="true">
    <circle cx="11" cy="7" r="4" stroke="currentColor" strokeWidth="1.5" />
    <path d="M3.5 18c0-3.038 2.462-5.5 5.5-5.5h4c3.038 0 5.5 2.462 5.5 5.5" stroke="currentColor" strokeWidth="1.5" />
  </svg>
);

const ShieldIcon = ({ className }) => (
  <svg className={className} width="22" height="22" viewBox="0 0 22 22" fill="none" aria-hidden="true">
    <path
      d="M11 3l7 3v5c0 5.25-3.5 8.5-7 10-3.5-1.5-7-4.75-7-10V6l7-3z"
      stroke="currentColor"
      strokeWidth="1.5"
      fill="none"
    />
    <path d="M11 11v3" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" />
    <circle cx="11" cy="9" r="1" fill="currentColor" />
  </svg>
);

const EyeIcon = ({ className }) => (
  <svg className={className} width="22" height="22" viewBox="0 0 22 22" fill="none" aria-hidden="true">
    <ellipse cx="11" cy="11" rx="7" ry="5" stroke="currentColor" strokeWidth="1.5" />
    <circle cx="11" cy="11" r="2" fill="currentColor" />
  </svg>
);

const EyeOffIcon = ({ className }) => (
  <svg className={className} width="22" height="22" viewBox="0 0 22 22" fill="none" aria-hidden="true">
    <ellipse cx="11" cy="11" rx="7" ry="5" stroke="currentColor" strokeWidth="1.5" />
    <circle cx="11" cy="11" r="2" fill="currentColor" />
    <line x1="4" y1="18" x2="18" y2="4" stroke="currentColor" strokeWidth="1.5" />
  </svg>
);

const HamburgerIcon = ({ className }) => (
  <svg className={className} width="32" height="32" viewBox="0 0 32 32" fill="none" aria-hidden="true">
    <rect x="6" y="9" width="20" height="2.5" rx="1.25" fill="#fff" />
    <rect x="6" y="15" width="20" height="2.5" rx="1.25" fill="#fff" />
    <rect x="6" y="21" width="20" height="2.5" rx="1.25" fill="#fff" />
  </svg>
);

// Color constants - IMPORTANT: These must be defined before the component
const TRUST_BLUE = '#1E88E5';
const TRUST_BLUE_DARK = '#1565C0';
const WHITE = '#FFFFFF';
const LIGHT_GRAY_BG = '#F5F5F5';
const DARK_GRAY = '#333333';
const MEDIUM_GRAY = '#666666';
const LIGHT_GRAY_BORDER = '#D1D5DB';

function validateEmail(email) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

export default function Login() {
  const [selectedRole, setSelectedRole] = useState('doctor');
  const [email, setEmail] = useState('doctor1111ww1@test.com');
  const [password, setPassword] = useState('doctor123');
  const [showPassword, setShowPassword] = useState(false);
  const [errors, setErrors] = useState({});
  const [touched, setTouched] = useState({});
  const [loading, setLoading] = useState(false);

  const navigate = useNavigate();

  useEffect(() => {
    if (selectedRole === 'doctor') {
      setEmail('doctor1111ww1@test.com');
      setPassword('doctor123');
    } else {
      setEmail('admin@test777.com');
      setPassword('12345');
    }
  }, [selectedRole]);

  useEffect(() => {
    const newErrors = {};
    if (!email) newErrors.email = 'Email is required';
    else if (!validateEmail(email)) newErrors.email = 'Enter a valid email address';
    if (!password) newErrors.password = 'Password is required';
    else if (password.length < 3) newErrors.password = 'Password must be at least 3 characters';
    setErrors(newErrors);
  }, [email, password]);

  const handleRoleToggle = (role) => setSelectedRole(role);

  const handleEmailChange = (e) => {
    setEmail(e.target.value);
    setTouched((t) => ({ ...t, email: true }));
  };

  const handlePasswordChange = (e) => {
    setPassword(e.target.value);
    setTouched((t) => ({ ...t, password: true }));
  };

  const togglePasswordVisibility = () => setShowPassword((v) => !v);

  const handleSubmit = async (e) => {
  e.preventDefault();
  setTouched({ email: true, password: true });
  
  if (Object.keys(errors).length > 0) {
    alert('Please fix the form errors before submitting');
    return;
  }

  setLoading(true);
  
  try {
    // Direct login attempt - let backend validate everything
    const response = await fetch("http://localhost:3000/auth/login", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        email,
        password
      }),
    });

    if (!response.ok) {
      const errorData = await response.json().catch(() => ({}));
      
      // Provide specific error messages based on response
      if (response.status === 401) {
        throw new Error('Invalid email or password. Please check your credentials.');
      } else if (response.status === 404) {
        throw new Error(`Email ${email} is not registered as a ${selectedRole}.`);
      } else {
        throw new Error(errorData.message || 'Login failed. Please try again.');
      }
    }

    const data = await response.json();
    
    // Verify the returned role matches selected role
    if (data.role !== selectedRole) {
      alert(`Login failed: Your account is registered as ${data.role}, but you selected ${selectedRole}. Please select the correct role.`);
      setLoading(false);
      return;
    }

    // Store tokens and user data in sessionStorage
    sessionStorage.setItem("access_token", data.access_token);
    sessionStorage.setItem("user_email", data.email);
    sessionStorage.setItem("user_role", data.role);
    
    // Store additional user info if available
    if (data.district) {
      sessionStorage.setItem("user_district", data.district);
    }
    
    // Store profile completion status
    if (data.hasOwnProperty('isProfileCompleted')) {
      sessionStorage.setItem("isProfileCompleted", data.isProfileCompleted.toString());
    }

    console.log('Login successful:', {
      email: data.email,
      role: data.role,
      isProfileCompleted: data.isProfileCompleted,
      tokenLength: data.access_token.length
    });

    // UPDATED NAVIGATION LOGIC
    // If user is doctor AND profile is not completed -> redirect to profile page
    if (data.role === "doctor" && data.isProfileCompleted === false) {
      console.log('Redirecting doctor to complete profile');
      navigate("/doctor/profile");
    } 
    // If user is doctor AND profile is completed -> redirect to dashboard
    else if (data.role === "doctor" && data.isProfileCompleted === true) {
      console.log('Redirecting doctor to dashboard');
      navigate("/doctor/dashboard");
    }
    // If user is admin -> redirect to admin dashboard
    else if (data.role === "admin") {
      console.log('Redirecting admin to dashboard');
      navigate("/admindash");
    }
    // Fallback navigation (shouldn't reach here with proper backend validation)
    else {
      console.warn('Unexpected role or profile status, using fallback navigation');
      if (data.role === "doctor") {
        navigate("/doctor/dashboard");
      } else {
        navigate("/admindash");
      }
    }

  } catch (err) {
    console.error('Login error:', err);
    alert(err.message || "Login failed. Please check your credentials and try again.");
  } finally {
    setLoading(false);
  }
};


  const isFormValid = !errors.email && !errors.password && email && password;

  return (
    <div className="min-h-screen bg-[#F5F5F5] flex flex-col">
      {/* Top Navigation Bar */}
      <nav
        className="fixed top-0 left-0 w-full flex items-center px-6"
        style={{
          background: TRUST_BLUE,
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
      </nav>

      {/* Main Content */}
      <main className="flex-1 flex items-center justify-center" style={{ minHeight: '100vh' }}>
        <div className="w-full max-w-[520px] mx-auto mt-[72px] flex flex-col items-center px-4">
          {/* Login Card */}
          <div
            className="bg-white rounded-[12px] shadow-[0_4px_16px_rgba(0,0,0,0.10)] w-full"
            style={{ padding: 48 }}
            role="region"
            aria-label="Login form"
          >
            {/* Card Header */}
            <div className="flex flex-col items-center mb-8">
              <div
                className="flex items-center justify-center rounded-[12px] mb-4"
                style={{
                  background: TRUST_BLUE,
                  width: 64,
                  height: 64,
                }}
                aria-hidden="true"
              >
                <HeartIcon className="w-10 h-10" />
              </div>
              <h1
                className="font-bold"
                style={{
                  color: TRUST_BLUE,
                  fontSize: 36,
                  lineHeight: '40px',
                  letterSpacing: 1,
                }}
              >
                KERIS
              </h1>
              <div
                className="text-center mt-1"
                style={{
                  color: MEDIUM_GRAY,
                  fontSize: 16,
                  fontWeight: 400,
                }}
              >
                Kerala E-health for Resilient Immigrant Support
              </div>
            </div>

            {/* Sign In Section */}
            <div className="text-center mb-8">
              <div
                className="font-semibold"
                style={{
                  color: DARK_GRAY,
                  fontSize: 28,
                  fontWeight: 600,
                }}
              >
                Sign In
              </div>
              <div
                className="mt-1"
                style={{
                  color: MEDIUM_GRAY,
                  fontSize: 16,
                }}
              >
                Access your KERIS healthcare dashboard
              </div>
            </div>

            {/* Role Selection */}
            <div className="flex gap-2 mb-8" role="group" aria-label="Select role">
              <button
                type="button"
                onClick={() => handleRoleToggle('doctor')}
                className={`flex-1 flex items-center justify-center h-12 rounded-[8px] transition-colors duration-300 outline-none
                  ${selectedRole === 'doctor'
                    ? 'bg-[#1E88E5] text-white border-0 shadow'
                    : 'bg-white border border-[#D1D5DB] text-[#666666]'
                  }
                  focus-visible:ring-2 focus-visible:ring-[#1E88E5]
                `}
                aria-pressed={selectedRole === 'doctor'}
                aria-label="Doctor"
                tabIndex={0}
              >
                <UserIcon className="mr-2 w-5 h-5" />
                <span className="font-medium">Doctor</span>
              </button>
              <button
                type="button"
                onClick={() => handleRoleToggle('admin')}
                className={`flex-1 flex items-center justify-center h-12 rounded-[8px] transition-colors duration-300 outline-none
                  ${selectedRole === 'admin'
                    ? 'bg-[#1E88E5] text-white border-0 shadow'
                    : 'bg-white border border-[#D1D5DB] text-[#666666]'
                  }
                  focus-visible:ring-2 focus-visible:ring-[#1E88E5]
                `}
                aria-pressed={selectedRole === 'admin'}
                aria-label="Admin"
                tabIndex={0}
              >
                <ShieldIcon className="mr-2 w-5 h-5" />
                <span className="font-medium">Admin</span>
              </button>
            </div>

            {/* Login Form */}
            <form onSubmit={handleSubmit} autoComplete="off" aria-label="Login form">
              {/* Email */}
              <div className="mb-4">
                <label
                  htmlFor="email"
                  className="block mb-1"
                  style={{
                    color: DARK_GRAY,
                    fontSize: 14,
                    fontWeight: 500,
                  }}
                >
                  Email Address
                </label>
                <input
                  id="email"
                  name="email"
                  type="email"
                  autoComplete="username"
                  placeholder="Enter your email"
                  value={email}
                  onChange={handleEmailChange}
                  onBlur={() => setTouched((t) => ({ ...t, email: true }))}
                  className={`w-full rounded-[8px] border px-4 py-3 text-[16px] transition-colors duration-300 outline-none
                    ${errors.email && touched.email
                      ? 'border-red-500 focus:border-red-500'
                      : 'border-[#D1D5DB] focus:border-[#1E88E5]'
                    }
                    focus-visible:ring-2 focus-visible:ring-[#1E88E5]
                  `}
                  aria-invalid={!!errors.email}
                  aria-describedby={errors.email && touched.email ? 'email-error' : undefined}
                  style={{ background: WHITE }}
                />
                {errors.email && touched.email && (
                  <div id="email-error" className="mt-1 text-sm text-red-600" role="alert">
                    {errors.email}
                  </div>
                )}
              </div>

              {/* Password */}
              <div className="mb-2">
                <label
                  htmlFor="password"
                  className="block mb-1"
                  style={{
                    color: DARK_GRAY,
                    fontSize: 14,
                    fontWeight: 500,
                  }}
                >
                  Password
                </label>
                <div className="relative">
                  <input
                    id="password"
                    name="password"
                    type={showPassword ? 'text' : 'password'}
                    autoComplete="current-password"
                    placeholder="Enter your password"
                    value={password}
                    onChange={handlePasswordChange}
                    onBlur={() => setTouched((t) => ({ ...t, password: true }))}
                    className={`w-full rounded-[8px] border px-4 py-3 text-[16px] transition-colors duration-300 outline-none pr-12
                      ${errors.password && touched.password
                        ? 'border-red-500 focus:border-red-500'
                        : 'border-[#D1D5DB] focus:border-[#1E88E5]'
                      }
                      focus-visible:ring-2 focus-visible:ring-[#1E88E5]
                    `}
                    aria-invalid={!!errors.password}
                    aria-describedby={errors.password && touched.password ? 'password-error' : undefined}
                    style={{ background: WHITE }}
                  />
                  <button
                    type="button"
                    tabIndex={0}
                    aria-label={showPassword ? 'Hide password' : 'Show password'}
                    onClick={togglePasswordVisibility}
                    className="absolute right-3 top-1/2 -translate-y-1/2 text-[#666666] hover:text-[#1E88E5] transition-colors duration-300 focus:outline-none"
                  >
                    {showPassword ? (
                      <EyeOffIcon className="w-5 h-5" />
                    ) : (
                      <EyeIcon className="w-5 h-5" />
                    )}
                  </button>
                </div>
                {errors.password && touched.password && (
                  <div id="password-error" className="mt-1 text-sm text-red-600" role="alert">
                    {errors.password}
                  </div>
                )}
              </div>

              {/* Sign In Button */}
              <button
                type="submit"
                className={`mt-6 w-full h-12 rounded-[8px] font-medium text-white text-[16px] transition-colors duration-300
                  ${isFormValid && !loading
                    ? 'bg-[#1E88E5] hover:bg-[#1565C0]'
                    : 'bg-[#1E88E5] opacity-60 cursor-not-allowed'
                  }
                  focus-visible:ring-2 focus-visible:ring-[#1E88E5]
                `}
                disabled={!isFormValid || loading}
                aria-disabled={!isFormValid || loading}
              >
                {loading ? (
                  <span className="flex items-center justify-center">
                    <svg className="animate-spin mr-2 h-5 w-5 text-white" viewBox="0 0 24 24">
                      <circle className="opacity-25" cx="12" cy="12" r="10" stroke="white" strokeWidth="4" fill="none" />
                      <path className="opacity-75" fill="white" d="M4 12a8 8 0 018-8v4a4 4 0 00-4 4H4z" />
                    </svg>
                    Signing In...
                  </span>
                ) : (
                  'Sign In'
                )}
              </button>
            </form>
          </div>

          

          <div className="text-center mt-6 text-xs text-[#666666]">
            © 2025 Government of Kerala. All rights reserved.
          </div>
        </div>
      </main>
    </div>
  );
}
