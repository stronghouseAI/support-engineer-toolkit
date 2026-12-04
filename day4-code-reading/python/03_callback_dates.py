"""Schedules callbacks from dates typed in by UK agents, e.g. "04/12/2026".
Ticket: "Callbacks are happening on the wrong date, and some cannot be booked at all (error)."
"""
from datetime import datetime


def parse_callback_date(text):
    return datetime.strptime(text, "%m/%d/%Y")


if __name__ == "__main__":
    print(parse_callback_date("04/12/2026"))   # agent meant 4 December 2026
    print(parse_callback_date("25/12/2026"))   # agent meant Christmas Day
