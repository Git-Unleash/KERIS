import React, { useState } from "react";
import Navbar from "./Navbar";
import Sidebar from "./Sidebar";

export default function Layout({ children }) {
  const [sidebarOpen, setSidebarOpen] = useState(false);

  return (
    <div>
      <Navbar onMenuClick={() => setSidebarOpen(true)} />
      <Sidebar open={sidebarOpen} onClose={() => setSidebarOpen(false)} />
      // Only sidebar padding, no max-width or mx-auto
<div className="pt-[72px] lg:pl-[18px] bg-[#F5F5F5] min-h-screen transition-all">
  {children}
</div>
    </div>
  );
}