from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from .database import create_db_and_tables
from .routers import logs, food, auth, coach, user
 
app = FastAPI(
    title="KALI Backend",
    version="1.0.0",
    on_startup=[create_db_and_tables]
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(logs.router)
app.include_router(food.router)
app.include_router(auth.router)
app.include_router(coach.router)
app.include_router(user.router)

@app.get("/")
def home():
    return {"status": "ok", "version": "1.0.0"}
