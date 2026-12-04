#!/usr/bin/env python3
"""
Mock CRM API for practising API troubleshooting with curl.
No installs needed: Python standard library only.

Run:   python3 mock_crm_api.py
Then:  curl -i http://localhost:8080/health

It behaves like a (very) simplified Salesforce/HubSpot-style API:
  GET  /health                      -> no auth needed
  GET  /contacts?page=N             -> needs auth, 5 contacts per page
  GET  /contacts/<id>               -> needs auth
  POST /calls                       -> needs auth, logs a call against a contact (JSON body)
  POST /webhooks/test               -> echoes back whatever you send (like webhook.site)

Auth:  header  Authorization: Bearer good-token-123
       'expired-token-999' is recognised but expired (try it)

Rate limit: more than 5 requests in 10 seconds with the same token -> 429
Chaos:      GET /contacts/13 always returns 500 (a "bad record" on the CRM side)
"""
import json
import time
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse, parse_qs

VALID_TOKEN = "good-token-123"
EXPIRED_TOKEN = "expired-token-999"
RATE_LIMIT, RATE_WINDOW = 5, 10  # requests, seconds

CONTACTS = [
    {"id": i, "name": f"Customer {i}", "phone": f"+44770090{i:04d}", "email": f"customer{i}@example.com"}
    for i in range(1, 23)
]
LOGGED_CALLS = []
REQUEST_TIMES = {}


class Handler(BaseHTTPRequestHandler):
    def _send(self, status, body, headers=None):
        data = json.dumps(body, indent=2).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        for k, v in (headers or {}).items():
            self.send_header(k, v)
        self.end_headers()
        self.wfile.write(data)

    def _auth_ok(self):
        """Return True if authorised, otherwise send the error and return False."""
        header = self.headers.get("Authorization", "")
        if not header:
            self._send(401, {"error": "missing_auth", "message": "No Authorization header"})
            return False
        if not header.startswith("Bearer "):
            self._send(401, {"error": "bad_auth_format", "message": "Expected 'Bearer <token>'"})
            return False
        token = header[len("Bearer "):]
        if token == EXPIRED_TOKEN:
            self._send(401, {"error": "INVALID_SESSION_ID", "message": "Session expired or invalid"})
            return False
        if token != VALID_TOKEN:
            self._send(403, {"error": "forbidden", "message": "Token not recognised"})
            return False
        now = time.time()
        recent = [t for t in REQUEST_TIMES.get(token, []) if now - t < RATE_WINDOW]
        recent.append(now)
        REQUEST_TIMES[token] = recent
        if len(recent) > RATE_LIMIT:
            self._send(429, {"error": "rate_limited", "message": "Rate limit exceeded"}, {"Retry-After": str(RATE_WINDOW)})
            return False
        return True

    def do_GET(self):
        url = urlparse(self.path)
        parts = [p for p in url.path.split("/") if p]

        if parts == ["health"]:
            return self._send(200, {"status": "ok"})

        if parts and parts[0] == "contacts":
            if not self._auth_ok():
                return
            if len(parts) == 1:
                page = int(parse_qs(url.query).get("page", ["1"])[0])
                start = (page - 1) * 5
                items = CONTACTS[start:start + 5]
                has_more = start + 5 < len(CONTACTS)
                return self._send(200, {"page": page, "results": items, "has_more": has_more})
            if len(parts) == 2:
                if not parts[1].isdigit():
                    return self._send(400, {"error": "bad_request", "message": "Contact id must be a number"})
                cid = int(parts[1])
                if cid == 13:
                    return self._send(500, {"error": "internal_error", "message": "Unexpected error"})
                match = next((c for c in CONTACTS if c["id"] == cid), None)
                if not match:
                    return self._send(404, {"error": "not_found", "message": f"No contact {cid}"})
                return self._send(200, match)

        self._send(404, {"error": "not_found", "message": f"No route {url.path}"})

    def do_POST(self):
        length = int(self.headers.get("Content-Length", 0))
        raw = self.rfile.read(length).decode() if length else ""
        url = urlparse(self.path)

        if url.path == "/webhooks/test":
            return self._send(200, {"received_headers": dict(self.headers), "received_body": raw})

        if url.path == "/calls":
            if not self._auth_ok():
                return
            if self.headers.get("Content-Type", "").split(";")[0] != "application/json":
                return self._send(415, {"error": "unsupported_media_type", "message": "Send Content-Type: application/json"})
            try:
                body = json.loads(raw)
            except json.JSONDecodeError as e:
                return self._send(400, {"error": "invalid_json", "message": str(e)})
            missing = [f for f in ("contact_id", "disposition", "duration_seconds") if f not in body]
            if missing:
                return self._send(422, {"error": "validation_failed", "missing_fields": missing})
            if not any(c["id"] == body["contact_id"] for c in CONTACTS):
                return self._send(404, {"error": "not_found", "message": f"No contact {body['contact_id']}"})
            body["id"] = len(LOGGED_CALLS) + 1
            LOGGED_CALLS.append(body)
            return self._send(201, body)

        self._send(404, {"error": "not_found", "message": f"No route {url.path}"})

    def log_message(self, fmt, *args):
        # one clean line per request, like a real access log
        print(f"[{time.strftime('%H:%M:%S')}] {self.command} {self.path} -> {args[1] if len(args) > 1 else ''}")


if __name__ == "__main__":
    print("Mock CRM API on http://localhost:8080  (Ctrl+C to stop)")
    HTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
