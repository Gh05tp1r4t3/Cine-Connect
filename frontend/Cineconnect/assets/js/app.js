// assets/js/app.js

const API_BASE_URL = "http://localhost:5000/api";

// ===== Auth storage helpers =====
function saveAuth(token, user) {
  localStorage.setItem("cine_token", token);
  localStorage.setItem("cine_user", JSON.stringify(user));
}

function getToken() {
  return localStorage.getItem("cine_token");
}

function getCurrentUser() {
  const raw = localStorage.getItem("cine_user");
  if (!raw) return null;
  try {
    return JSON.parse(raw);
  } catch (e) {
    return null;
  }
}

function clearAuth() {
  localStorage.removeItem("cine_token");
  localStorage.removeItem("cine_user");
}

// ===== Generic authenticated fetch =====
async function authFetch(path, options = {}) {
  const token = getToken();
  const headers = options.headers || {};

  if (!headers["Content-Type"] && options.body) {
    headers["Content-Type"] = "application/json";
  }
  if (token) {
    headers["Authorization"] = `Bearer ${token}`;
  }

  const response = await fetch(`${API_BASE_URL}${path}`, {
    ...options,
    headers
  });

  let data = {};
  try {
    data = await response.json();
  } catch (e) {
    data = {};
  }

  if (!response.ok) {
    const message = data.message || `Request failed with status ${response.status}`;
    throw new Error(message);
  }

  return data;
}

// ===== Guards =====
function requireAuth(redirectToLogin = true) {
  const token = getToken();
  if (!token && redirectToLogin) {
    window.location.href = "login.html";
  }
  return !!token;
}

function requireAdmin() {
  const user = getCurrentUser();
  if (!user || user.role !== "ADMIN") {
    alert("Admin access only.");
    window.location.href = "login.html";
    return false;
  }
  return true;
}

// ===== Simple message helper =====
function showMessage(elementId, message, type = "success") {
  const el = document.getElementById(elementId);
  if (!el) return;

  el.textContent = message;
  el.style.display = "block";
  el.style.padding = "0.5rem 0.75rem";
  el.style.marginTop = "0.5rem";
  el.style.borderRadius = "6px";
  el.style.fontSize = "0.9rem";

  if (type === "error") {
    el.style.backgroundColor = "#7f1d1d";
    el.style.color = "#fee2e2";
  } else {
    el.style.backgroundColor = "#064e3b";
    el.style.color = "#d1fae5";
  }
}

// ===== Global logout handler =====
document.addEventListener("DOMContentLoaded", () => {
  const logoutLink = document.getElementById("logoutBtn");
  if (logoutLink) {
    logoutLink.addEventListener("click", (e) => {
      e.preventDefault();
      clearAuth();
      window.location.href = "login.html";
    });
  }
});
