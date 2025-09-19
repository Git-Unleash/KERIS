import React, { useState } from "react";
import AdminNavbar from "./AdminNavbar";
import AdminSidebar from "./AdminSidebar";

export default function AdminLayout({ children }) {
  const [showSidebar, setShowSidebar] = useState(false);

  return (
    <div className="min-h-screen flex flex-col bg-gray-100">
      <AdminNavbar onMenuClick={() => setShowSidebar(true)} />
      <div className="flex flex-1">
        <AdminSidebar
          show={showSidebar}
          onClose={() => setShowSidebar(false)}
          bgColor="bg-gray-100"
        />
        <main className="flex-1 p-6 overflow-y-auto">
          {children}
        </main>
      </div>
    </div>
  );
}