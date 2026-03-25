// controllers/userController.js
const pool = require("../config/db");

/**
 * GET /api/user/profile
 * Requires: Authorization: Bearer <token>
 */
const getProfile = async (req, res) => {
  try {
    const userId = req.user.id;

    const [rows] = await pool.query(
      "SELECT user_id, full_name, email, role, created_at FROM users WHERE user_id = ?",
      [userId]
    );

    if (rows.length === 0) {
      return res.status(404).json({ message: "User not found." });
    }

    return res.status(200).json({ profile: rows[0] });
  } catch (err) {
    console.error("Get profile error:", err);
    return res.status(500).json({ message: "Server error fetching profile." });
  }
};

/**
 * PUT /api/user/profile
 * body: { full_name? }
 */
const updateProfile = async (req, res) => {
  try {
    const userId = req.user.id;
    const { full_name } = req.body;

    if (!full_name || full_name.trim() === "") {
      return res
        .status(400)
        .json({ message: "full_name is required to update profile." });
    }

    await pool.query("UPDATE users SET full_name = ? WHERE user_id = ?", [
      full_name,
      userId
    ]);

    return res.status(200).json({ message: "Profile updated successfully." });
  } catch (err) {
    console.error("Update profile error:", err);
    return res.status(500).json({ message: "Server error updating profile." });
  }
};

/**
 * POST /api/user/watchlist
 * body: { movie_id, status? }
 * status: TO_WATCH / WATCHING / COMPLETED
 */
const addToWatchlist = async (req, res) => {
  try {
    const userId = req.user.id;
    const { movie_id, status = "TO_WATCH" } = req.body;

    if (!movie_id) {
      return res.status(400).json({ message: "movie_id is required." });
    }

    // Verify movie exists
    const [movieRows] = await pool.query(
      "SELECT movie_id FROM movies WHERE movie_id = ?",
      [movie_id]
    );
    if (movieRows.length === 0) {
      return res.status(404).json({ message: "Movie not found." });
    }

    await pool.query(
      `INSERT INTO watchlist (user_id, movie_id, status)
       VALUES (?, ?, ?)
       ON DUPLICATE KEY UPDATE status = VALUES(status), updated_at = CURRENT_TIMESTAMP`,
      [userId, movie_id, status]
    );

    return res.status(200).json({ message: "Watchlist updated successfully." });
  } catch (err) {
    console.error("Add to watchlist error:", err);
    return res.status(500).json({ message: "Server error updating watchlist." });
  }
};

/**
 * GET /api/user/watchlist
 * Returns movies in user's watchlist with basic movie info
 */
const getWatchlist = async (req, res) => {
  try {
    const userId = req.user.id;

    const [rows] = await pool.query(
      `SELECT w.movie_id, w.status, w.updated_at,
              m.title, m.synopsis, m.release_year, m.poster_url
       FROM watchlist w
       JOIN movies m ON w.movie_id = m.movie_id
       WHERE w.user_id = ?
       ORDER BY w.updated_at DESC`,
      [userId]
    );

    return res.status(200).json({ watchlist: rows });
  } catch (err) {
    console.error("Get watchlist error:", err);
    return res.status(500).json({ message: "Server error fetching watchlist." });
  }
};

/**
 * DELETE /api/user/watchlist/:movie_id
 */
const removeFromWatchlist = async (req, res) => {
  try {
    const userId = req.user.id;
    const movieId = req.params.movie_id;

    await pool.query(
      "DELETE FROM watchlist WHERE user_id = ? AND movie_id = ?",
      [userId, movieId]
    );

    return res.status(200).json({ message: "Removed from watchlist." });
  } catch (err) {
    console.error("Remove watchlist error:", err);
    return res.status(500).json({ message: "Server error removing from watchlist." });
  }
};
// Add or update a review using stored procedure
// POST /api/user/reviews
// body: { movie_id, rating, review_text }
const addOrUpdateReview = async (req, res) => {
  try {
    const userId = req.user.id;
    const { movie_id, rating, review_text } = req.body;

    if (!movie_id || !rating) {
      return res.status(400).json({ message: "movie_id and rating are required." });
    }

    const numericRating = Number(rating);
    if (Number.isNaN(numericRating) || numericRating < 1 || numericRating > 10) {
      return res.status(400).json({ message: "Rating must be a number between 1 and 10." });
    }

    // Call the stored procedure sp_add_or_update_review
    await pool.query(
      "CALL sp_add_or_update_review(?, ?, ?, ?)",
      [userId, movie_id, numericRating, review_text || null]
    );

    return res.status(200).json({ message: "Review saved and movie averages updated." });
  } catch (err) {
    console.error("addOrUpdateReview error:", err);
    // If the procedure throws a SIGNAL, it will come here
    return res.status(500).json({ message: "Server error while saving review." });
  }
};

module.exports = {
  getProfile,
  updateProfile,
  addToWatchlist,
  getWatchlist,
  removeFromWatchlist,
  addOrUpdateReview  
};
