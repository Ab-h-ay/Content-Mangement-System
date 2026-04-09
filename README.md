# CMS DevOps Project

A simple Content Management System (CMS) built with **FastAPI** (backend) and **React + Vite** (frontend), designed for DevOps practice.

---

## ⚡ Future Session — Start Here

Every time you open a new terminal session, run these commands to bring up the full stack:

```bash
# ── Terminal 1: Backend ─────────────────────────────
cd backend
source venv/bin/activate          # Windows: venv\Scripts\activate
uvicorn app.main:app --reload
# API running at ➜  http://localhost:8000
# Swagger docs  ➜  http://localhost:8000/docs

# ── Terminal 2: Frontend ────────────────────────────
cd frontend
npm run dev
# App running at ➜  http://localhost:5173
```

> **Login:** username `admin` / password `admin123`

> **Branch convention:** all new work goes on the `development` branch — never commit directly to `main`.

---

## Tech Stack

| Layer     | Technology                        |
|-----------|-----------------------------------|
| Frontend  | React 18, Vite, Tailwind CSS, Axios |
| Backend   | Python FastAPI, SQLAlchemy, JWT    |
| Database  | SQLite (upgradeable to PostgreSQL) |
| Auth      | JWT (python-jose + bcrypt)         |

## Project Structure

```
cms-devops/
├── frontend/               # React Vite app
│   └── src/
│       ├── api/            # Axios config
│       ├── components/     # Shared components (Sidebar, ProtectedRoute)
│       ├── context/        # Auth context
│       └── pages/          # Login, Dashboard, Posts, PostForm
├── backend/                # FastAPI app
│   └── app/
│       ├── core/           # Config, DB, Security
│       ├── models/         # SQLAlchemy models
│       ├── schemas/        # Pydantic schemas
│       ├── routes/         # API route handlers
│       └── services/       # Business logic
├── docker/                 # Dockerfiles
├── kubernetes/             # K8s manifests
└── .github/workflows/      # CI/CD pipelines
```

## Quick Start (Local)

### Prerequisites
- Python 3.11+
- Node.js 20+

### Backend

```bash
cd backend
python -m venv venv
source venv/bin/activate        # Linux/Mac
# venv\Scripts\activate         # Windows

pip install -r requirements.txt
uvicorn app.main:app --reload
```

- API: http://localhost:8000
- Swagger Docs: http://localhost:8000/docs

### Frontend

```bash
cd frontend
npm install
npm run dev
```

- App: http://localhost:5173

### Default Admin Credentials

| Field    | Value    |
|----------|----------|
| Username | admin    |
| Password | admin123 |

## API Endpoints

| Method | Endpoint       | Description       | Auth Required |
|--------|---------------|-------------------|---------------|
| POST   | /login         | Admin login       | No            |
| GET    | /posts         | List all posts    | Yes           |
| POST   | /posts         | Create post       | Yes           |
| PUT    | /posts/{id}    | Update post       | Yes           |
| DELETE | /posts/{id}    | Delete post       | Yes           |

## Docker

```bash
docker-compose up --build
```

## Deployment

See deployment instructions in the `kubernetes/` and `.github/workflows/` folders.
