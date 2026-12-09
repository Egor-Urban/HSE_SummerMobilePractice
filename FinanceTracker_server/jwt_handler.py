# ./FinanceTracker_server/jwt_handler.py

import secrets
from datetime import datetime, timezone, timedelta
from fastapi import HTTPException
from jose import jwt, JWTError

import config
from database.db_handler import RevokedTokenRepository
from dependencies import log



class JWTHandler:
    def __init__(self, revoked_repo):
        self._revoked_repo = revoked_repo


    def create_jwt(self, user_id, email, user_type):
        now = datetime.now(timezone.utc)
        jti = secrets.token_hex(16)

        payload = {
            "sub": str(user_id),
            "email": email,
            "type": user_type,
            "jti": jti,
            "iat": now,
            "exp": now + timedelta(days=config.JWT_TTL_DAYS),
        }

        token = jwt.encode(payload, config.JWT_SECRET, algorithm=config.JWT_ALGORITHM)

        log.info(f"JWT successfully created for user_id={user_id}, email={email}, jti={jti}")

        return token


    def get_bearer_token(self, auth_header):
        if not auth_header or not auth_header.startswith("Bearer "):
            log.warning("Malformed or missing Authorization header.")
            raise HTTPException(status_code=401, detail="Authorization header missing or malformed")

        return auth_header.split(" ", 1)[1].strip()


    def decode_jwt(self, token):
        try:
            payload = jwt.decode(token, config.JWT_SECRET, algorithms=[config.JWT_ALGORITHM])
            log.debug(f"JWT successfully decoded for sub={payload.get('sub')}, jti={payload.get('jti')}")

        except JWTError as e:
            log.warning(f"JWT decoding failed. Error: {str(e)}")
            raise HTTPException(status_code=401, detail="Invalid or expired token")

        return payload


    def is_token_revoked(self, jti):
        is_revoked = self._revoked_repo.is_revoked(jti)
        if is_revoked:
            log.warning(f"Attempt to use a revoked JWT with jti={jti}")
        else:
            log.debug(f"JWT jti={jti} check: not revoked")

        return is_revoked
