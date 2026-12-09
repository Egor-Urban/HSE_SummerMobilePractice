# ./FinanceTracker_server/time_handler.py

from datetime import datetime, timezone



class TimeHandler():
    def __init__(self):
        pass


    def now_utc(self):
        return datetime.now(timezone.utc)


    def now_iso(self):
        return self.now_utc().isoformat()


    def parse_dt(self, s):
        dt = datetime.fromisoformat(s)
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=timezone.utc)

        return dt
