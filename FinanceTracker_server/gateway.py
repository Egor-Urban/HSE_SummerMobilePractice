# ./FinanceTracker_server/gateway.py

import time
from fastapi import Request
from slowapi import Limiter
from slowapi.util import get_remote_address

from dependencies import log

limiter = Limiter(key_func=get_remote_address)



async def gateway_middleware(request: Request, call_next):
    method = request.method
    path = request.url.path
    client_ip = request.client.host if request.client else "unknown"

    log.info(f"==> GATEWAY: request {method} {path} from IP: {client_ip}")

    start_time = time.time()
    response = await call_next(request)
    process_time = (time.time() - start_time) * 1000

    log.info(f"<== GATEWAY: response {method} {path} | Status: {response.status_code} | time: {process_time:.2f}ms\n")

    return response
