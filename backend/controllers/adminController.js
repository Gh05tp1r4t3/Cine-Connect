// controllers/adminController.js
const pool = require("../config/db");
const { logAdminAction } = require("../utils/auditlogger");

/**
 * GET /api/admin/movies
 * List all movies
 */
const getMovies = async (req, res) => {
  try {
    const [rows] = await pool.query(
      "SELECT movie_id, title, synopsis, release_year, poster_url FROM movies"
    );
    return res.status(200).json({ movies: rows });
  } catch (err) {
    console.error("Get movies error:", err);
    return res.status(500).json({ message: "Server error fetching movies." });
  }
};

/**
 * POST /api/admin/movies
 * body: { title, synopsis, release_year, poster_url }
 */
const addMovie = async (req, res) => {
  try {
    const adminId = req.user.id;
    const { title, synopsis, release_year, poster_url } = req.body;

    if (!title || title.trim() === "") {
      return res.status(400).json({ message: "title is required." });
    }

    const [result] = await pool.query(
      "INSERT INTO movies (title, synopsis, release_year, poster_url) VALUES (?, ?, ?, ?)",
      [title, synopsis || null, release_year || null, poster_url || null]
    );

    await logAdminAction(
      adminId,
      `Created movie '${title}'`,
      "movies",
      result.insertId
    );

    return res.status(201).json({
      message: "Movie created successfully.",
      movie_id: result.insertId
    });
  } catch (err) {
    console.error("Add movie error:", err);
    return res.status(500).json({ message: "Server error creating movie." });
  }
};

/**
 * PUT /api/admin/movies/:id
 */
const updateMovie = async (req, res) => {
  try {
    const adminId = req.user.id;
    const movieId = req.params.id;
    const { title, synopsis, release_year, poster_url } = req.body;

    const [existing] = await pool.query(
      "SELECT movie_id FROM movies WHERE movie_id = ?",
      [movieId]
    );
    if (existing.length === 0) {
      return res.status(404).json({ message: "Movie not found." });
    }

    await pool.query(
      `UPDATE movies 
       SET title = ?, synopsis = ?, release_year = ?, poster_url = ?
       WHERE movie_id = ?`,
      [title, synopsis, release_year, poster_url, movieId]
    );

    await logAdminAction(
      adminId,
      `Updated movie ID ${movieId}`,
      "movies",
      movieId
    );

    return res.status(200).json({ message: "Movie updated successfully." });
  } catch (err) {
    console.error("Update movie error:", err);
    return res.status(500).json({ message: "Server error updating movie." });
  }
};

/**
 * DELETE /api/admin/movies/:id
 */
const deleteMovie = async (req, res) => {
  try {
    const adminId = req.user.id;
    const movieId = req.params.id;

    const [existing] = await pool.query(
      "SELECT movie_id, title FROM movies WHERE movie_id = ?",
      [movieId]
    );
    if (existing.length === 0) {
      return res.status(404).json({ message: "Movie not found." });
    }

    const title = existing[0].title;

    await pool.query("DELETE FROM movies WHERE movie_id = ?", [movieId]);

    await logAdminAction(
      adminId,
      `Deleted movie '${title}' (ID ${movieId})`,
      "movies",
      movieId
    );

    return res.status(200).json({ message: "Movie deleted successfully." });
  } catch (err) {
    console.error("Delete movie error:", err);
    return res.status(500).json({ message: "Server error deleting movie." });
  }
};

/**
 * GET /api/admin/audit-log
 */
const getAuditLog = async (req, res) => {
  try {
    const [rows] = await pool.query(
      `SELECT a.log_id, a.action, a.target_table, a.target_id, a.created_at,
              u.full_name AS admin_name, u.email AS admin_email
       FROM audit_log a
       JOIN users u ON a.admin_id = u.user_id
       ORDER BY a.created_at DESC
       LIMIT 100`
    );

    return res.status(200).json({ audit_log: rows });
  } catch (err) {
    console.error("Get audit log error:", err);
    return res.status(500).json({ message: "Server error fetching audit log." });
  }
};

// Get movie analytics from DB view view_movie_ratings_summary
// GET /api/admin/movies/analytics
const getMovieRatingsSummary = async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT
        movie_id,
        title,
        release_year,
        total_reviews,
        avg_rating,
        total_watchlisted
      FROM view_movie_ratings_summary
      ORDER BY avg_rating DESC, total_reviews DESC, title ASC
    `);

    return res.status(200).json({ summary: rows });
  } catch (err) {
    console.error("getMovieRatingsSummary error:", err);
    return res.status(500).json({ message: "Server error fetching movie analytics." });
  }
};


module.exports = {
  getMovies,
  addMovie,
  updateMovie,
  deleteMovie,
  getAuditLog,
  getMovieRatingsSummary
};
