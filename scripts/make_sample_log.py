#!/usr/bin/env python3
"""Generates day5-linux-logs/sample-logs/dialer-service.log (deterministic).
You don't need to run this; the log is already committed. It's here so you can see how it was made AFTER Day 5."""
import random
from datetime import datetime, timedelta
from pathlib import Path

random.seed(7)
out = []
t = datetime(2026, 6, 9, 7, 0, 0)
end = datetime(2026, 6, 9, 19, 0, 0)
call_id = 48210
disk = 78
last_check = None


def log(level, component, msg):
    out.append(f"{t:%Y-%m-%dT%H:%M:%S}.{random.randint(0,999):03d}Z {level:<5} [{component}] {msg}")


log("INFO", "main", "dialer-service v4.12.3 starting (pid 2231)")
log("INFO", "sip", "Registered trunk carrier-a (sip.carrier-a.example:5060)")
log("INFO", "sip", "Registered trunk carrier-b (sip.carrier-b.example:5060)")
log("INFO", "crm", "Salesforce connector ready (org=acme-finance, token expires 2026-06-09T15:42:00Z)")
log("INFO", "crm", "HubSpot connector ready (portal=88231)")

while t < end:
    t += timedelta(seconds=random.randint(8, 40))
    call_id += 1
    trunk = "carrier-b" if random.random() < 0.5 else "carrier-a"
    campaign = random.choice([1, 1, 2, 2, 2, 4])
    crm = "salesforce" if campaign in (1, 2) else "hubspot"

    # Incident 1: carrier-b outage 11:20-11:35
    if trunk == "carrier-b" and datetime(2026, 6, 9, 11, 20) <= t < datetime(2026, 6, 9, 11, 35):
        log("WARN", "sip", f"call={call_id} INVITE to carrier-b failed: 503 Service Unavailable, failing over to carrier-a")
        trunk = "carrier-a"

    log("INFO", "dialer", f"call={call_id} campaign={campaign} trunk={trunk} dialling")
    outcome = random.choice(["ANSWERED", "ANSWERED", "NO_ANSWER", "NO_ANSWER", "BUSY", "VOICEMAIL"])
    log("INFO", "dialer", f"call={call_id} result={outcome}")

    if outcome == "ANSWERED":
        dur = random.randint(40, 500)
        log("INFO", "dialer", f"call={call_id} ended duration={dur}s")

        # Incident 2: recordings disk filling up
        if random.random() < 0.035:
            disk = min(disk + 1, 100)
        if disk >= 96:
            log("ERROR", "recorder", f"call={call_id} recording upload failed: [Errno 28] No space left on device: '/var/lib/recordings/{call_id}.wav'")
        else:
            log("INFO", "recorder", f"call={call_id} recording saved /var/lib/recordings/{call_id}.wav")

        # Incident 3: Salesforce token expires at 15:42
        if crm == "salesforce" and t >= datetime(2026, 6, 9, 15, 42):
            for attempt in (1, 2, 3):
                log("ERROR", "crm", f"call={call_id} salesforce sync attempt {attempt}/3 failed: HTTP 401 INVALID_SESSION_ID Session expired or invalid")
            log("ERROR", "crm", f"call={call_id} salesforce sync giving up after 3 attempts, record NOT synced")
        elif crm == "hubspot" and random.random() < 0.03:
            log("WARN", "crm", f"call={call_id} hubspot sync HTTP 429 rate limited, retrying in 10s")
            log("INFO", "crm", f"call={call_id} hubspot sync ok (201)")
        else:
            log("INFO", "crm", f"call={call_id} {crm} sync ok (201)")

    slot = (t.hour, t.minute // 30)
    if slot != last_check:
        last_check = slot
        level = "WARN" if disk >= 85 else "INFO"
        log(level, "monitor", f"disk /var/lib/recordings usage={disk}%")

log("INFO", "main", "Calling hours ended, dialer paused until 2026-06-10T07:00:00Z")

path = Path(__file__).resolve().parent.parent / "day5-linux-logs" / "sample-logs" / "dialer-service.log"
path.parent.mkdir(parents=True, exist_ok=True)
path.write_text("\n".join(out) + "\n")
print(f"wrote {len(out)} lines to {path}")
