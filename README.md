# CineConnect 🎬

A full-stack movie social platform where users can discover movies, manage watchlists, connect with friends, attend events, and more. Admins get a dedicated dashboard for content moderation and user management.

## Tech Stack

| Layer    | Technology                         |
|----------|------------------------------------|
| Frontend | HTML, CSS, JavaScript              |
| Backend  | Node.js, Express.js                |
| Database | MySQL                              |
| Auth     | JWT (JSON Web Tokens) + bcryptjs   |

## Project Structure

```
DB project/
├── backend/                  # Node.js/Express REST API
│   ├── config/               # Database configuration
│   ├── controllers/          # Route controllers
│   ├── middleware/           # Auth & other middleware
│   ├── models/               # Database models
│   ├── routes/               # API routes
│   ├── utils/                # Utility functions
│   ├── server.js             # Entry point
│   ├── package.json
│   └── .env.example          # Environment variable template
├── frontend/
│   └── Cineconnect/          # Static HTML/CSS/JS frontend
│       ├── index.html
│       ├── login.html
│       ├── register.html
│       ├── movies.html
│       ├── user-dashboard.html
│       ├── admin-dashboard.html
│       └── ...
└── database.sql              # Full database schema & seed data
```

## Getting Started

### Prerequisites
- [Node.js](https://nodejs.org/) (v18+)
- [MySQL](https://www.mysql.com/) (v8+)

### 1. Clone the repository
```bash
git clone https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git
cd "DB project"
```

### 2. Set up the database
Import the provided SQL schema into MySQL:
```bash
mysql -u root -p < database.sql
```

### 3. Configure the backend
```bash
cd backend
cp .env.example .env
```
Edit `.env` and fill in your MySQL credentials and a JWT secret.

### 4. Install dependencies & run the backend
```bash
npm install
npm run dev     # development (nodemon)
# or
npm start       # production
```

The API will be available at `http://localhost:5000`.

### 5. Open the frontend
Open `frontend/Cineconnect/index.html` directly in your browser, or serve it with a static file server.

## Features

- 🎬 Browse & search movies
- 📋 Personal watchlists
- 👥 Friend system & messaging
- 🗓️ Community events
- 🔔 Notifications
- 🛡️ Admin panel — user management, content moderation, audit logs

## License

This project is for educational purposes.
