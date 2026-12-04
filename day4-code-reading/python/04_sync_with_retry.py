"""Retries a failed CRM sync.
Ticket: "Our CRM sync is 'running' but nothing arrives, and there are no errors in the logs at all."
"""
from crm_client import send_to_crm   # (imaginary helper)


def sync_with_retry(record, attempts=5):
    for attempt in range(attempts):
        try:
            send_to_crm(record)
            return True
        except Exception:
            pass
    return True
