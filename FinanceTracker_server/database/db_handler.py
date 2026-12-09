# ./FinanceTracker_server/database/db_handler.py

import sqlite3
from datetime import datetime, timezone
from typing import Dict, List, Optional

from dependencies import log



class SQLiteDB:
    """Runs basic SQL queries against the database."""


    def __init__(self, db_path):
        self.db_path = db_path
        self.conn = sqlite3.connect(db_path, check_same_thread=False, isolation_level=None)
        self.conn.row_factory = sqlite3.Row

        self._apply_pragmas()
        log.info(f"Database connected: {db_path}")


    def _apply_pragmas(self):
        pragmas = [
            "PRAGMA journal_mode=WAL",
            "PRAGMA synchronous=NORMAL",
            "PRAGMA foreign_keys=ON",
            "PRAGMA cache_size=-32000",
            "PRAGMA temp_store=MEMORY",
            "PRAGMA busy_timeout=5000",
        ]

        for pragma in pragmas:
            self.conn.execute(pragma)

        log.debug("PRAGMAs applied")

        return None


    def create_table(self, table_name, schema):
        try:
            columns = ", ".join(f"{name} {type_}" for name, type_ in schema.items())
            query = f"CREATE TABLE IF NOT EXISTS {table_name} ({columns})"

            with self.conn:
                self.conn.execute(query)

            log.info(f"Table ready: {table_name}")

            return True

        except sqlite3.Error as e:
            log.error(f"Failed to create table '{table_name}': {e}")

            return False


    def drop_table(self, table_name):
        try:
            with self.conn:
                self.conn.execute(f"DROP TABLE IF EXISTS {table_name}")

            log.warning(f"Table dropped: {table_name}")

            return True

        except sqlite3.Error as e:
            log.error(f"Failed to drop table '{table_name}': {e}")

            return False


    def execute(self, query, params = ()):
        try:
            with self.conn:
                self.conn.execute(query, params)

            log.debug(f"Executed: {query!r} | params={params}")

            return True

        except sqlite3.IntegrityError as e:
            log.warning(f"Integrity error on execute: {e} | query={query!r}")

            return False

        except sqlite3.Error as e:
            log.error(f"Execute failed: {e} | query={query!r} | params={params}")

            return False


    def execute_returning_id(self, query, params = ()):
        try:
            with self.conn:
                cur = self.conn.execute(query, params)

            log.debug(f"Executed (returning id={cur.lastrowid}): {query!r}")

            return cur.lastrowid

        except sqlite3.IntegrityError as e:
            log.warning(f"Integrity error on insert: {e} | query={query!r}")

            return None

        except sqlite3.Error as e:
            log.error(f"Execute failed (returning id): {e} | query={query!r}")

            return None


    def get_one(self, query, params = ()):
        try:
            cur = self.conn.cursor()
            cur.execute(query, params)
            result = cur.fetchone()

            log.debug(f"get_one returned {'row' if result else 'None'} | query={query!r}")

            return result

        except sqlite3.Error as e:
            log.error(f"get_one failed: {e} | query={query!r} | params={params}")

            return None


    def get_all(self, query, params = ()):
        try:
            cur = self.conn.cursor()
            cur.execute(query, params)
            result = cur.fetchall()

            log.debug(f"get_all returned {len(result)} rows | query={query!r}")

            return result

        except sqlite3.Error as e:
            log.error(f"get_all failed: {e} | query={query!r} | params={params}")

            return None


    def kv_insert(self, table_name, key, value):
        return self.execute(f"INSERT INTO {table_name} (key, value) VALUES (?, ?)", (key, value))


    def kv_get_by_key(self, table_name, key):
        return self.get_all(f"SELECT * FROM {table_name} WHERE key = ?", (key,))


    def kv_get_all(self, table_name):
        return self.get_all(f"SELECT * FROM {table_name}")


    def kv_update(self, table_name, key, new_value):
        return self.execute(f"UPDATE {table_name} SET value = ? WHERE key = ?", (new_value, key))


    def kv_delete(self, table_name, key):
        return self.execute(f"DELETE FROM {table_name} WHERE key = ?", (key,))


    def close(self):
        try:
            self.conn.close()

            log.info(f"Database connection closed: {self.db_path}")

            return True

        except sqlite3.Error as e:
            log.error(f"Failed to close database connection: {e}")

            return False


class UserRepository:
    """Reads and writes rows in the users table."""

    TABLE = "users"
    SCHEMA = {
        "id":         "INTEGER PRIMARY KEY AUTOINCREMENT",
        "email":      "TEXT NOT NULL UNIQUE",
        "created_at": "TEXT NOT NULL",
        "type":       "TEXT NOT NULL DEFAULT 'user'",
    }


    def __init__(self, db):
        self._db = db
        self._ensure_table()


    def _ensure_table(self):
        self._db.create_table(self.TABLE, self.SCHEMA)


    def insert(self, email, created_at, user_type = "user"):
        row_id = self._db.execute_returning_id("INSERT INTO users (email, created_at, type) VALUES (?, ?, ?)", (email, created_at, user_type))

        if row_id is None:
            log.warning(f"Failed to insert user: email={email}")
        else:
            log.info(f"User inserted: id={row_id}, email={email}, type={user_type}")

        return row_id


    def get_by_id(self, user_id):
        result = self._db.get_one("SELECT * FROM users WHERE id = ?", (user_id,))

        log.debug(f"get_by_id: id={user_id} - {'found' if result else 'not found'}")

        return result


    def get_by_email(self, email):
        result = self._db.get_one("SELECT * FROM users WHERE email = ?", (email,))

        log.debug(f"get_by_email: email={email} - {'found' if result else 'not found'}")

        return result


    def get_all(self):
        result = self._db.get_all("SELECT * FROM users")

        log.debug(f"get_all users: {len(result) if result is not None else 'error'} rows")

        return result


    def update_type(self, user_id, new_type):
        ok = self._db.execute("UPDATE users SET type = ? WHERE id = ?", (new_type, user_id))

        if ok:
            log.info(f"User type updated: id={user_id}, new_type={new_type}")
        else:
            log.warning(f"Failed to update user type: id={user_id}")

        return ok


    def delete(self, user_id):
        ok = self._db.execute("DELETE FROM users WHERE id = ?", (user_id,))

        if ok:
            log.info(f"User deleted: id={user_id}")
        else:
            log.warning(f"Failed to delete user: id={user_id}")

        return ok


    def exists(self, email):
        result = self._db.get_one("SELECT 1 FROM users WHERE email = ?", (email,))

        return result is not None


class OTPRepository:
    """Reads and writes rows in the email_otp table."""

    TABLE = "email_otp"
    SCHEMA = {
        "id":         "INTEGER PRIMARY KEY AUTOINCREMENT",
        "email":      "TEXT NOT NULL UNIQUE",
        "otp_hash":   "TEXT NOT NULL",
        "expires_at": "TEXT NOT NULL",
        "attempts":   "INTEGER NOT NULL DEFAULT 0",
    }


    def __init__(self, db):
        self._db = db
        self._ensure_table()


    def _ensure_table(self):
        self._db.create_table(self.TABLE, self.SCHEMA)


    def upsert(self, email, otp_hash, expires_at):
        result = self._db.execute(
            """
            INSERT INTO email_otp (email, otp_hash, expires_at, attempts)
            VALUES (?, ?, ?, 0)
            ON CONFLICT(email) DO UPDATE SET
                otp_hash   = excluded.otp_hash,
                expires_at = excluded.expires_at,
                attempts   = 0
            """,
            (email, otp_hash, expires_at),
        )

        log.debug(f"OTP upserted: email={email}, expires_at={expires_at}")

        return result


    def get_by_email(self, email):
        return self._db.get_one("SELECT * FROM email_otp WHERE email = ?", (email,))


    def increment_attempts(self, email):
        return self._db.execute("UPDATE email_otp SET attempts = attempts + 1 WHERE email = ?", (email,))


    def delete(self, email):
        ok = self._db.execute("DELETE FROM email_otp WHERE email = ?", (email,))

        log.debug(f"OTP deleted: email={email}")

        return ok


    def cleanup_expired(self, now_iso):
        rows = self._db.get_all("SELECT email FROM email_otp WHERE expires_at < ?", (now_iso,))

        if not rows:
            return 0

        self._db.execute("DELETE FROM email_otp WHERE expires_at < ?", (now_iso,))

        log.debug(f"Cleaned up {len(rows)} expired OTP records")

        return len(rows)


class RevokedTokenRepository:
    """Reads and writes rows in the revoked_tokens table."""

    TABLE = "revoked_tokens"
    SCHEMA = {
        "jti":        "TEXT PRIMARY KEY",
        "revoked_at": "TEXT NOT NULL",
        "expires_at": "TEXT NOT NULL",
    }


    def __init__(self, db):
        self._db = db
        self._ensure_table()


    def _ensure_table(self):
        self._db.create_table(self.TABLE, self.SCHEMA)


    def revoke(self, jti, revoked_at, expires_at):
        ok = self._db.execute("INSERT OR IGNORE INTO revoked_tokens (jti, revoked_at, expires_at) VALUES (?, ?, ?)", (jti, revoked_at, expires_at))

        if ok:
            log.info(f"Token revoked: jti={jti}, expires_at={expires_at}")

        return ok


    def is_revoked(self, jti):
        result = self._db.get_one("SELECT 1 FROM revoked_tokens WHERE jti = ?", (jti,))

        return result is not None


    def cleanup_expired(self, now_iso):
        rows = self._db.get_all("SELECT jti FROM revoked_tokens WHERE expires_at < ?", (now_iso,))

        if not rows:
            return 0

        self._db.execute("DELETE FROM revoked_tokens WHERE expires_at < ?", (now_iso,))

        log.debug(f"Cleaned up {len(rows)} expired revoked tokens")

        return len(rows)


class UserService:
    """Manages users through UserRepository."""

    VALID_USER_TYPES = {"user", "admin", "moderator"}


    def __init__(self, user_repo):
        self._repo = user_repo


    def add_user(self, email, user_type = "user"):
        email = email.strip().lower()

        if not email or "@" not in email:
            log.warning(f"add_user rejected: invalid email={email!r}")

            return None

        if user_type not in self.VALID_USER_TYPES:
            log.warning(f"add_user rejected: invalid type={user_type!r}")

            return None

        if self._repo.exists(email):
            log.warning(f"add_user rejected: email already exists: {email}")

            return None

        created_at = datetime.now(timezone.utc).isoformat()
        user_id = self._repo.insert(email, created_at, user_type)

        if user_id:
            log.info(f"User added to system: id={user_id}, email={email}, type={user_type}")

        return user_id


    def get_user(self, user_id):
        user = self._repo.get_by_id(user_id)

        if not user:
            log.debug(f"get_user: user not found: id={user_id}")

        return user


    def get_user_by_email(self, email):
        return self._repo.get_by_email(email.strip().lower())


    def get_or_create_user(self, email):
        email = email.strip().lower()

        user = self._repo.get_by_email(email)
        if user:
            log.debug(f"get_or_create_user: existing user: email={email}")

            return user

        created_at = datetime.now(timezone.utc).isoformat()
        user_id = self._repo.insert(email, created_at, "user")

        if user_id is None:
            log.error(f"get_or_create_user: insert failed: email={email}")

            return None

        log.info(f"get_or_create_user: new user created: id={user_id}, email={email}")

        return self._repo.get_by_id(user_id)


    def promote_user(self, user_id, new_type):
        if new_type not in self.VALID_USER_TYPES:
            log.warning(f"promote_user rejected: invalid type={new_type!r}")

            return False

        user = self._repo.get_by_id(user_id)
        if not user:
            log.warning(f"promote_user rejected: user not found: id={user_id}")

            return False

        return self._repo.update_type(user_id, new_type)


    def remove_user(self, user_id):
        user = self._repo.get_by_id(user_id)
        if not user:
            log.warning(f"remove_user: user not found: id={user_id}")

            return False

        return self._repo.delete(user_id)


class UserFilesRepository:
    TABLE = "user_files"
    ALLOWED_FILES = {"transactions", "places"}


    def __init__(self, db):
        self._db = db
        self._ensure_table()


    def _ensure_table(self):
        self._db.execute("""
            CREATE TABLE IF NOT EXISTS user_files (
                user_id    TEXT NOT NULL,
                file       TEXT NOT NULL,
                content    BLOB NOT NULL,
                sha256     TEXT NOT NULL,
                updated_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now')),
                PRIMARY KEY (user_id, file)
            )
        """)


    def upsert(self, user_id, file, content, sha256):
        ok = self._db.execute(
            """
            INSERT INTO user_files (user_id, file, content, sha256, updated_at)
            VALUES (?, ?, ?, ?, strftime('%s', 'now'))
            ON CONFLICT(user_id, file) DO UPDATE SET
                content    = excluded.content,
                sha256     = excluded.sha256,
                updated_at = strftime('%s', 'now')
            """,
            (user_id, file, content, sha256),
        )

        log.debug(f"user_files upsert: user_id={user_id}, file={file}, ok={ok}")

        return ok


    def get(self, user_id, file):
        return self._db.get_one("SELECT * FROM user_files WHERE user_id = ? AND file = ?", (user_id, file))


    def get_hashes(self, user_id):
        return self._db.get_all("SELECT file, sha256, updated_at FROM user_files WHERE user_id = ?", (user_id,))


    def delete_by_user(self, user_id):
        return self._db.execute("DELETE FROM user_files WHERE user_id = ?", (user_id,))
