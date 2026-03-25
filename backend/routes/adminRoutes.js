// routes/adminRoutes.js
const express = require("express");
const router = express.Router();
const { protect, adminOnly } = require("../middleware/authMiddleware");
const {
  getMovies,
  addMovie,
  updateMovie,
  deleteMovie,
  getAuditLog,
  getMovieRatingsSummary 
} = require("../controllers/adminController");

// All routes here are protected + admin-only
router.get("/movies", protect, adminOnly, getMovies);
router.post("/movies", protect, adminOnly, addMovie);
router.put("/movies/:id", protect, adminOnly, updateMovie);
router.delete("/movies/:id", protect, adminOnly, deleteMovie);

router.get("/audit-log", protect, adminOnly, getAuditLog);

router.get("/movies/analytics", protect, adminOnly, getMovieRatingsSummary);

module.exports = router;
