import { motion } from "framer-motion";
import "./App.css";

function App() {
  return (
    <div className="flex items-center justify-center h-screen w-screen bg-gradient-to-br from-indigo-700 via-purple-600 to-pink-500">
      <motion.h1
        initial={{ scale: 0, rotate: -180, opacity: 0 }}
        animate={{ scale: 1, rotate: 0, opacity: 1 }}
        transition={{ duration: 1, type: "spring", bounce: 0.4 }}
        className="text-6xl font-extrabold text-transparent bg-clip-text bg-gradient-to-r from-yellow-300 via-pink-300 to-purple-300 drop-shadow-[0_0_25px_rgba(255,255,255,0.8)] animate-pulse text-center"
      >
        🚀 Web is Working! 🚀
      </motion.h1>
    </div>
  );
}

export default App;
