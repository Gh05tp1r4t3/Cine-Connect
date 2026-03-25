// server.js
const express = require("express");
const cors = require("cors");
const dotenv = require("dotenv");
const pool = require("./config/db");

dotenv.config();

const app = express();

// Middleware
app.use(cors());
app.use(express.json());

// DB health check
app.get("/api/health", async (req, res) => {
  try {
    await pool.query("SELECT 1");
    res.status(200).json({ status: "ok", db: "connected" });
  } catch (err) {
    console.error("DB health error:", err);
    res.status(500).json({ status: "error", db: "disconnected" });
  }
});

// ROUTES
const authRoutes = require("./routes/authRoutes");
const userRoutes = require("./routes/userRoutes");
const adminRoutes = require("./routes/adminRoutes");

// Mount route groups
app.use("/api/auth", authRoutes);   // e.g. POST /api/auth/login
app.use("/api/user", userRoutes);   // e.g. POST /api/user/reviews
app.use("/api/admin", adminRoutes); // e.g. GET  /api/admin/audit-log

// 404 fallback (for debugging)
app.use((req, res, next) => {
  console.log("404 Not Found:", req.method, req.originalUrl);
  res.status(404).json({ message: "Route not found." });
});

// Global error handler
app.use((err, req, res, next) => {
  console.error("Unhandled error:", err);
  res.status(500).json({ message: "Internal server error." });
});

// Start server
const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
  console.log(`Cineconnect backend running on http://localhost:${PORT}`);
});
