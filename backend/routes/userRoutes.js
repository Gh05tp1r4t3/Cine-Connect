// routes/userRoutes.js
const express = require("express");
const router = express.Router();
const { protect } = require("../middleware/authMiddleware");

const {
  getProfile,
  updateProfile,
  addToWatchlist,
  getWatchlist,
  removeFromWatchlist,
  addOrUpdateReview
} = require("../controllers/userController");

// Profile routes
router.get("/profile", protect, getProfile);
router.put("/profile", protect, updateProfile);

// Watchlist routes
router.post("/watchlist", protect, addToWatchlist);
router.get("/watchlist", protect, getWatchlist);
router.delete("/watchlist/:movie_id", protect, removeFromWatchlist);

// Reviews (via stored procedure)
router.post("/reviews", protect, addOrUpdateReview);

module.exports = router;
