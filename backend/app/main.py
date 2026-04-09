from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.database import Base, SessionLocal, engine
from app.models import post as post_model  # noqa: F401 — registers Post with Base
from app.models import user as user_model  # noqa: F401 — registers User with Base
from app.routes import auth, posts
from app.services.auth import create_admin_if_not_exists

# Create all database tables on startup
Base.metadata.create_all(bind=engine)

app = FastAPI(
    title="CMS API",
    description="Simple Content Management System API",
    version="1.0.0",
)

# Allow requests from the React dev server
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173", "http://localhost:3000"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router)
app.include_router(posts.router)


@app.on_event("startup")
async def startup_event():
    db = SessionLocal()
    try:
        create_admin_if_not_exists(db)
    finally:
        db.close()


@app.get("/")
def root():
    return {"message": "CMS API is running", "docs": "/docs"}
