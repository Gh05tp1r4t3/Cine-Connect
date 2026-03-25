// config/db.js
const mysql = require("mysql2/promise");
require("dotenv").config();

console.log("Connecting to MySQL with DB:", process.env.DB_NAME); // for debugging

const pool = mysql.createPool({
  host: process.env.DB_HOST || "localhost",
  user: process.env.DB_USER || "root",
  password: process.env.DB_PASSWORD || "",
  database: process.env.DB_NAME,   // <— NO hard-coded 'db_project' here
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

module.exports = pool;
