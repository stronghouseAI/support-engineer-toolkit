"""Looks up a customer by surname for the agent search box.
Ticket: "Searching for O'Brien crashes the search page."
(Bonus: why would 3rd line or security be worried about this code even if nobody complained?)
"""
import psycopg2


def find_by_surname(conn, surname):
    cur = conn.cursor()
    cur.execute("SELECT id, first_name, last_name FROM customers WHERE last_name = '" + surname + "'")
    return cur.fetchall()
