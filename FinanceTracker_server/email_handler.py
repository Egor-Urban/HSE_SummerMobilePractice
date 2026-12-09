# ./FinanceTracker_server/email_handler.py

import hashlib
import hmac

from dependencies import log



class OTPHandler:
    def hash_otp(self, otp):
        log.debug("Starting OTP hashing process.")

        if not otp:
            log.warning("Attempted to hash an empty or None OTP.")

            return ""

        try:
            otp_hash = hashlib.sha256(otp.encode()).hexdigest()

            log.debug("OTP successfully hashed.")

            return otp_hash

        except Exception as e:
            log.error(f"Critical error during OTP hashing: {e}", exc_info=True)

            return None


    def verify_otp(self, plain, stored_hash):
        log.debug("Starting OTP verification.")

        if not plain or not stored_hash:
            log.warning("Verification failed early: plain OTP or stored hash is empty.")

            return False

        try:
            current_hash = self.hash_otp(plain)
            is_verified = hmac.compare_digest(current_hash, stored_hash)

            if is_verified:
                log.info("OTP verification successful.")
            else:
                log.warning("OTP verification failed: hashes do not match.")

            return is_verified

        except Exception as e:
            log.error(f"Critical error during OTP verification: {e}", exc_info=True)

            return False
