import { useState } from "react";

function OtpPage() {
  const [otp, setOtp] = useState("");

  const handleVerifyOtp = async () => {
    try {
      // Firebase confirms OTP
      const result = await window.confirmationResult.confirm(otp);

      // get Firebase token (can send to backend if needed)
      const token = await result.user.getIdToken();

      console.log("Firebase user:", result.user);
      console.log("Firebase token:", token);

      alert("OTP Verified!");

      // Navigate to signup page
      window.location.href = "/signup";
    } catch (err) {
      console.error("OTP verification failed:", err);
      alert("Invalid OTP");
    }
  };

  return (
    <div>
      <h2>Enter OTP</h2>
      <input
        placeholder="Enter OTP"
        value={otp}
        onChange={(e) => setOtp(e.target.value)}
      />
      <button onClick={handleVerifyOtp}>Verify OTP</button>
    </div>
  );
}

export default OtpPage;
