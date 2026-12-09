# ./FinanceTracker_server/endpoints.py

from fastapi import APIRouter, Header, Request
from pydantic import BaseModel, EmailStr
from typing import Optional

from gateway import limiter
import business.auth_processor as auth_processor
import business.sync_processor as sync_processor

router = APIRouter()



class RequestEmailOTPBody(BaseModel):
    email: EmailStr


class CheckEmailOTPBody(BaseModel):
    email: EmailStr
    otp: str


class UploadFileBody(BaseModel):
    file: str
    content: str



@router.get("/health")
def health():
    return {"status": "ok"}


@limiter.limit("5/minute")
@router.post("/request_email_otp")
def request_email_otp(request: Request, data: RequestEmailOTPBody):
    return auth_processor.request_email_otp(data.email)


@router.post("/check_email_otp")
def check_email_otp(request: Request, data: CheckEmailOTPBody):
    return auth_processor.check_email_otp(data.email, data.otp)


@router.get("/check_token")
def check_token(authorization: str = Header(...)):
    return auth_processor.check_token(authorization)


@router.post("/logout")
def logout(authorization: str = Header(...)):
    return auth_processor.logout(authorization)


@router.delete("/delete_account")
def delete_account(authorization: str = Header(...)):
    return auth_processor.delete_account(authorization)


@router.get("/sync/hashes")
def sync_get_hashes(request: Request, file: Optional[str] = None, authorization: str = Header(...)):
    return sync_processor.get_hashes(authorization, file)


@router.post("/sync/upload")
def sync_upload(request: Request, data: UploadFileBody, authorization: str = Header(...)):
    return sync_processor.upload_file(authorization, data.file, data.content)


@router.get("/sync/download")
def sync_download(request: Request, file: str, authorization: str = Header(...)):
    return sync_processor.download_file(authorization, file)
