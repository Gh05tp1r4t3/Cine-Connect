// controllers/authController.js
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const pool = require("../config/db");
require("dotenv").config();

/**
 * Helper to generate JWT
 */
function generateToken(user) {
  return jwt.sign(
    {
      id: user.user_id,
      email: user.email,
      role: user.role
    },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN || "1d" }
  );
}

/**
 * Register a new user
 * POST /api/auth/register
 * body: { full_name, email, password }
 */
const register = async (req, res) => {
  try {
    const { full_name, email, password } = req.body;

    if (!full_name || !email || !password) {
      return res.status(400).json({ message: "All fields are required." });
    }

    if (password.length < 6) {
      return res
        .status(400)
        .json({ message: "Password must be at least 6 characters." });
    }

    // Check if user exists
    const [existing] = await pool.query(
      "SELECT user_id FROM users WHERE email = ?",
      [email]
    );
    if (existing.length > 0) {
      return res.status(409).json({ message: "Email already registered." });
    }

    // Hash password
    const salt = await bcrypt.genSalt(10);
    const hashed = await bcrypt.hash(password, salt);

    const [result] = await pool.query(
      "INSERT INTO users (full_name, email, password_hash, role) VALUES (?, ?, ?, 'USER')",
      [full_name, email, hashed]
    );

    const user = {
      user_id: result.insertId,
      full_name,
      email,
      role: "USER"
    };

    const token = generateToken(user);

    return res.status(201).json({
      message: "Registration successful.",
      token,
      user: { id: user.user_id, full_name, email, role: user.role }
    });
  } catch (err) {
    console.error("Register error:", err);
    return res.status(500).json({ message: "Server error during registration." });
  }
};

/**
 * Login user/admin
 * POST /api/auth/login
 * body: { email, password }
 * NOTE: supports BOTH bcrypt-hashed and plain passwords (as in your sample data).
 */
const login = async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({ message: "Email and password are required." });
    }

    const [rows] = await pool.query(
      "SELECT user_id, full_name, email, password_hash, role FROM users WHERE email = ?",
      [email]
    );

    if (rows.length === 0) {
      return res.status(401).json({ message: "Invalid email or password." });
    }

    const user = rows[0];
    let passwordMatch = false;

    // First try bcrypt compare
    try {
      passwordMatch = await bcrypt.compare(password, user.password_hash);
    } catch (err) {
      passwordMatch = false;
    }

    // Fallback: plain text comparison (for sample data like 'admin123')
    if (!passwordMatch && password === user.password_hash) {
      passwordMatch = true;
    }

    if (!passwordMatch) {
      return res.status(401).json({ message: "Invalid email or password." });
    }

    const token = generateToken(user);

    return res.status(200).json({
      message: "Login successful.",
      token,
      user: {
        id: user.user_id,
        full_name: user.full_name,
        email: user.email,
        role: user.role
      }
    });
  } catch (err) {
    console.error("Login error:", err);
    return res.status(500).json({ message: "Server error during login." });
  }
};

module.exports = { register, login };
