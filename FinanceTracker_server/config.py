# ./FinanceTracker_server/config.py

import os
import secrets
import logging

_SECRET_KEY_FILE = ".secret_key"



def _load_or_create_secret():
    if os.path.exists(_SECRET_KEY_FILE):
        with open(_SECRET_KEY_FILE) as f:
            key = f.read().strip()
        if key:
            return key
    key = secrets.token_hex(64)  # 512 bits
    with open(_SECRET_KEY_FILE, "w") as f:
        f.write(key)

    return key



JWT_SECRET = os.environ.get("JWT_SECRET") or _load_or_create_secret()
JWT_ALGORITHM = "HS256"
JWT_TTL_DAYS = 30
OTP_TTL_MINUTES = 10
OTP_MAX_ATTEMPTS = 5

DATABASE_FILE = "database/database.db"
