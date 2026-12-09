# ./FinanceTracker_server/dependencies.py

import logging

from logger import setup_logging

setup_logging()
log = logging.getLogger(__name__)
log.info("Application started")

import config
from database.db_handler import (SQLiteDB, UserRepository, OTPRepository, RevokedTokenRepository, UserFilesRepository, UserService)
from jwt_handler import JWTHandler
from email_handler import OTPHandler
from time_handler import TimeHandler

db = SQLiteDB(config.DATABASE_FILE)
user_repo = UserRepository(db)
otp_repo = OTPRepository(db)
revoked_repo = RevokedTokenRepository(db)
user_files_repo = UserFilesRepository(db)

user_service = UserService(user_repo)

jwt_handler = JWTHandler(revoked_repo)
otp_handler = OTPHandler()
time_handler = TimeHandler()
