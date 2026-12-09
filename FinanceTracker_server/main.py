# ./FinanceTracker_server/main.py

# Version: Not specified
# Project: FinanceTracker Server
# License: Not specified
# Developer: Egor Urban

import uvicorn
from contextlib import asynccontextmanager
from fastapi import FastAPI
from slowapi import _rate_limit_exceeded_handler
from slowapi.errors import RateLimitExceeded

from dependencies import db
from endpoints import router as endpoints_router
from gateway import gateway_middleware, limiter



def init():
    db.create_table("users", {
        "id": "INTEGER PRIMARY KEY AUTOINCREMENT",
        "email": "TEXT UNIQUE NOT NULL",
        "created_at": "TEXT NOT NULL",
        "type": "TEXT NOT NULL DEFAULT 'user'",
    })
    db.create_table("email_otp", {
        "id": "INTEGER PRIMARY KEY AUTOINCREMENT",
        "email": "TEXT NOT NULL UNIQUE",
        "otp_hash": "TEXT NOT NULL",
        "expires_at": "TEXT NOT NULL",
        "attempts": "INTEGER NOT NULL DEFAULT 0",
    })
    db.create_table("revoked_tokens", {
        "id": "INTEGER PRIMARY KEY AUTOINCREMENT",
        "jti": "TEXT UNIQUE NOT NULL",
        "revoked_at": "TEXT NOT NULL",
        "expires_at": "TEXT NOT NULL",
    })


@asynccontextmanager
async def lifespan(app):
    init()

    yield



app = FastAPI(lifespan=lifespan)

app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)
app.middleware("http")(gateway_middleware)
app.include_router(endpoints_router)



if __name__ == "__main__":
    uvicorn.run("main:app", host="127.0.0.1", port=8000, reload=True, log_config=None)
