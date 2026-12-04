"""Imports leads from a CSV file a client uploaded into the dialer.
Ticket: "The lead import fails on every file since we changed our CRM export."
The client's new CSV header row is:  first_name,last_name,mobile_number,email
"""
import csv


def import_leads(path):
    leads = []
    with open(path, newline="") as f:
        for row in csv.DictReader(f):
            leads.append({
                "name": f"{row['first_name']} {row['last_name']}",
                "phone": row["phone"],
                "email": row["email"],
            })
    return leads
