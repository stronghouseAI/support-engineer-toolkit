# Day 5 – Linux and logs

## Part 1 – Log investigation (no AI help)
[`sample-logs/dialer-service.log`](sample-logs/dialer-service.log) is a full day (9 June 2026) from a dialer service. **Three separate things went wrong that day.** Find all three using only command-line tools, and write an incident timeline in [`incident_report.md`](incident_report.md).

Tools to use: `less`, `head`, `tail`, `grep` (`-i`, `-c`, `-v`, `-E`), `wc -l`, `cut`, `sort`, `uniq -c`, `awk`

Questions to answer:
1. How many lines are there? How many `ERROR`s and `WARN`s?
2. What are the three incidents? For each one: the first time it appears, the last time, and how many calls it affected.
3. One incident was **predictable hours in advance**. Which one, and what in the log warned you?
4. Another one was announced in the **very first lines** of the log. Which one?
5. The log is in **UTC**. The customer is in the UK during summer time (BST, UTC+1). What time would the customer say the Salesforce problem started?
6. Does this log match what you found in Day 2, Ticket C? (It should. Compare the times.)
7. Paste the exact commands you used. **The commands are the evidence.**

Starter commands:
```bash
cd sample-logs
wc -l dialer-service.log
grep -c ERROR dialer-service.log
grep ERROR dialer-service.log | awk '{print $3}' | sort | uniq -c
```

## Part 2 – On your own server
Do these on your Ubuntu box, and paste the output (with anything sensitive removed) into `incident_report.md`:
```bash
systemctl status <a service you run>
journalctl -u <that service> --since "1 hour ago"
df -h
free -h
top            # or htop: what's using CPU?
ss -tulpn      # what's listening on which port?
ping -c 3 8.8.8.8
curl -I https://www.google.com
```

## Part 3 – Break it, then fix it
Pick one of your own services (the lead status board is ideal) and break it on purpose, one way at a time:
1. Stop the service: `sudo systemctl stop …`
2. Give it a wrong API key or token in its config
3. Point it at a port nothing is listening on

Each time, diagnose it **from the logs alone**, as if someone else had broken it. Write down the symptom, the log line that gave it away, and the fix. This becomes your best interview story.

---

### Done?
`git commit -m "Day 5: log investigation (3 incidents) and server troubleshooting"`
