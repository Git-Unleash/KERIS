import { useState } from "react";

function AadhaarPage() {
  const [aadhaar, setAadhaar] = useState("");
  const [otp, setOtp] = useState("");
  const [step, setStep] = useState("aadhaar");

  const handleGetOtp = async () => {
    const res = await fetch("http://localhost:3000/otp/send", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ aadhaar }),
    });

    const data = await res.json();
    if (!data.success) {
      alert(data.message || "Aadhaar not found");
      return;
    }

    alert(`OTP sent to ${data.phone}`);
    setStep("otp");
  };

  const handleVerifyOtp = async () => {
    const res = await fetch("http://localhost:3000/otp/verify", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ aadhaar, otp }),
    });

    const data = await res.json();
    if (data.success) {
      alert("✅ Aadhaar verified successfully!");
    } else {
      alert("❌ Invalid OTP");
    }
  };

  return (
    <div>
      <h2>Aadhaar Verification</h2>

      {step === "aadhaar" && (
        <>
          <input
            placeholder="Enter Aadhaar"
            value={aadhaar}
            onChange={(e) => setAadhaar(e.target.value)}
          />
          <button onClick={handleGetOtp}>Send OTP</button>
        </>
      )}

      {step === "otp" && (
        <>
          <input
            placeholder="Enter OTP"
            value={otp}
            onChange={(e) => setOtp(e.target.value)}
          />
          <button onClick={handleVerifyOtp}>Verify OTP</button>
        </>
      )}
    </div>
  );
}

export default AadhaarPage;
