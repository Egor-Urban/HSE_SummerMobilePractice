# ./FinanceTracker_server/business/auth_processor.py

import secrets
from datetime import timedelta, datetime, timezone
from fastapi import HTTPException

import config
from dependencies import log
from dependencies import user_service, otp_repo, revoked_repo, jwt_handler, otp_handler, time_handler, user_files_repo



def request_email_otp(email):
    """Creates an OTP, saves its hash, and returns {"success": True}."""
    revoked_repo.cleanup_expired(time_handler.now_iso())

    otp = str(secrets.randbelow(900000) + 100000)
    otp_hash = otp_handler.hash_otp(otp)
    expires_at = (
        time_handler.now_utc() + timedelta(minutes=config.OTP_TTL_MINUTES)
    ).isoformat()

    ok = otp_repo.upsert(email, otp_hash, expires_at)
    if not ok:
        log.error(f"request_email_otp: failed to upsert OTP for email={email}")
        raise HTTPException(status_code=500, detail="Failed to create OTP")

    log.info(f"[DEV] OTP for {email}: {otp}")

    return {"status": "ok"}


def check_email_otp(email, otp):
    """Checks the OTP, finds or creates the user, and returns a JWT."""
    if not otp.isdigit() or len(otp) != 6:
        raise HTTPException(status_code=400, detail="OTP must be 6 digits")

    otp_record = otp_repo.get_by_email(email)

    if not otp_record:
        raise HTTPException(status_code=400, detail="OTP not found or expired")

    attempts = otp_record["attempts"]

    if attempts >= config.OTP_MAX_ATTEMPTS:
        otp_repo.delete(email)
        raise HTTPException(status_code=429, detail="Too many attempts. Request a new OTP.")

    if time_handler.parse_dt(otp_record["expires_at"]) < time_handler.now_utc():
        otp_repo.delete(email)
        raise HTTPException(status_code=400, detail="OTP expired")

    if not otp_handler.verify_otp(otp, otp_record["otp_hash"]):
        otp_repo.increment_attempts(email)
        remaining = config.OTP_MAX_ATTEMPTS - attempts - 1
        raise HTTPException(status_code=400, detail=f"Invalid OTP. {remaining} attempts remaining.")

    user = user_service.get_or_create_user(email)
    if not user:
        log.error(f"check_email_otp: failed to get/create user for email={email}")
        raise HTTPException(status_code=500, detail="Failed to resolve user")

    otp_repo.delete(email)

    token = jwt_handler.create_jwt(user["id"], user["email"], user["type"])
    log.info(f"check_email_otp: login successful: email={email}, user_id={user['id']}")

    return {"status": "ok", "token": token}


def check_token(authorization):
    """Checks the bearer token and returns its payload."""
    raw_token = jwt_handler.get_bearer_token(authorization)
    payload = jwt_handler.decode_jwt(raw_token)

    jti = payload.get("jti")
    if not jti or revoked_repo.is_revoked(jti):
        raise HTTPException(status_code=401, detail="Token has been revoked")

    return {
        "status": "ok",
        "user": {
            "id":    payload["sub"],
            "email": payload["email"],
            "type":  payload["type"],
        },
    }


def delete_account(authorization):
    """Checks the token, revokes it, and deletes the account. The token stays revoked if deletion fails."""
    raw_token = jwt_handler.get_bearer_token(authorization)
    payload = jwt_handler.decode_jwt(raw_token)

    jti = payload.get("jti")
    exp = payload.get("exp")
    user_id = payload.get("sub")
    email = payload.get("email")

    if not jti:
        raise HTTPException(status_code=400, detail="Token has no jti")

    if revoked_repo.is_revoked(jti):
        raise HTTPException(status_code=401, detail="Token has been revoked")

    expires_at = (
        datetime.fromtimestamp(exp, tz=timezone.utc).isoformat()
        if exp else
        (time_handler.now_utc() + timedelta(days=config.JWT_TTL_DAYS)).isoformat()
    )
    revoked_repo.revoke(jti, time_handler.now_iso(), expires_at)

    log.info(f"delete_account: attempting to remove user_id={user_id} (type={type(user_id)})")
    ok = user_service.remove_user(int(user_id))
    if not ok:
        log.error(f"delete_account: failed to delete user_id={user_id}, email={email}")
        raise HTTPException(status_code=500, detail="Failed to delete account")

    user_files_repo.delete_by_user(user_id)
    otp_repo.delete(email)

    log.info(f"delete_account: account deleted: user_id={user_id}, email={email}, jti={jti}")

    return {"success": True}


def logout(authorization):
    """Revokes the token by adding its ID to revoked_tokens."""
    raw_token = jwt_handler.get_bearer_token(authorization)
    payload = jwt_handler.decode_jwt(raw_token)

    jti = payload.get("jti")
    exp = payload.get("exp")

    if not jti:
        raise HTTPException(status_code=400, detail="Token has no jti")

    if not revoked_repo.is_revoked(jti):
        expires_at = (
            datetime.fromtimestamp(exp, tz=timezone.utc).isoformat()
            if exp else
            (time_handler.now_utc() + timedelta(days=config.JWT_TTL_DAYS)).isoformat()
        )
        revoked_repo.revoke(jti, time_handler.now_iso(), expires_at)

    log.info(f"logout: token revoked: jti={jti}")

    return {"success": True}
