// utils/auditLogger.js
const pool = require("../config/db");

/**
 * Log admin actions into audit_log table
 * audit_log: (log_id, admin_id, action, target_table, target_id, created_at)
 */
async function logAdminAction(adminId, action, targetTable, targetId = null) {
  try {
    await pool.query(
      "INSERT INTO audit_log (admin_id, action, target_table, target_id) VALUES (?, ?, ?, ?)",
      [adminId, action, targetTable, targetId]
    );
  } catch (err) {
    // Silent fail - we don't want logging failure to break main flow
    console.error("Audit log error:", err.message);
  }
}

module.exports = { logAdminAction };
