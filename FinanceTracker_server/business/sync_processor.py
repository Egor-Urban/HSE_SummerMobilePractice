# ./FinanceTracker_server/business/sync_processor.py

import base64
import hashlib
import json
from fastapi import HTTPException

from dependencies import log
from dependencies import jwt_handler, revoked_repo, user_files_repo

ALLOWED_FILES = {"transactions", "places"}



def _resolve_user_id(authorization):
    """Checks the bearer token and returns the user ID. Raises HTTPException if it is invalid."""
    raw_token = jwt_handler.get_bearer_token(authorization)
    payload = jwt_handler.decode_jwt(raw_token)

    jti = payload.get("jti")
    if not jti or revoked_repo.is_revoked(jti):
        raise HTTPException(status_code=401, detail="Token has been revoked")

    return str(payload["sub"])



def get_hashes(authorization, file):
    user_id = _resolve_user_id(authorization)

    if file is not None and file not in ALLOWED_FILES:
        raise HTTPException(status_code=400, detail=f"Unknown file type: {file!r}")

    rows = user_files_repo.get_hashes(user_id)
    stored = {row["file"]: {"sha256": row["sha256"], "updated_at": row["updated_at"]} for row in rows} if rows else {}

    def entry(f):
        info = stored.get(f)

        return {"sha256": info["sha256"] if info else None,
                "updated_at": info["updated_at"] if info else None}

    if file is not None:
        return entry(file)

    return {f: entry(f) for f in ALLOWED_FILES}


def upload_file(authorization, file, content_b64):
    """Decodes base64, checks the JSON, computes its SHA-256 hash, and saves the file."""
    user_id = _resolve_user_id(authorization)

    if file not in ALLOWED_FILES:
        raise HTTPException(status_code=400, detail=f"Unknown file type: {file!r}")

    try:
        content_bytes = base64.b64decode(content_b64, validate=True)
    except Exception:
        raise HTTPException(status_code=400, detail="Invalid base64 content")

    try:
        json.loads(content_bytes)
    except Exception:
        raise HTTPException(status_code=400, detail="Content is not valid JSON")

    sha256 = hashlib.sha256(content_bytes).hexdigest()

    ok = user_files_repo.upsert(user_id, file, content_bytes, sha256)
    if not ok:
        log.error(f"upload_file: upsert failed: user_id={user_id}, file={file}")
        raise HTTPException(status_code=500, detail="Failed to save file")

    log.info(f"upload_file: saved: user_id={user_id}, file={file}, sha256={sha256[:8]}...")

    return {"status": "ok"}


def download_file(authorization, file):
    """Reads the file from the database and returns it as base64."""
    user_id = _resolve_user_id(authorization)

    if file not in ALLOWED_FILES:
        raise HTTPException(status_code=400, detail=f"Unknown file type: {file!r}")

    row = user_files_repo.get(user_id, file)
    if not row:
        raise HTTPException(status_code=404, detail="File not found")

    content_b64 = base64.b64encode(row["content"]).decode()

    log.debug(f"download_file: served: user_id={user_id}, file={file}")

    return {"file": file, "content": content_b64}
