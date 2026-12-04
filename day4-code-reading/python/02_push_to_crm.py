"""Pushes a call outcome to the client's CRM after each call.
Ticket: "Nothing has synced to the CRM since our token was rotated yesterday. The new token definitely works in Postman."
"""
import os
import requests

CRM_URL = "https://crm.example.com/api/calls"
TOKEN = os.environ.get("CRM_TOKEN")


def push_call(call):
    response = requests.post(
        CRM_URL,
        json=call,
        headers={"Authorization": TOKEN},
        timeout=10,
    )
    return response.status_code == 201
