# Support Engineer Toolkit

A one-week, hands-on sprint to prove I have the fundamentals for a **2nd Line Support Engineer** role on a SaaS contact-centre / conversational-AI platform.

Everything here is my own work, done against a practice PostgreSQL database, a mock CRM API, real Linux logs and deliberately buggy code. I use AI tools (Claude) as a tutor, and the [learning log](LEARNING_LOG.md) records honestly what I did myself and where I needed help.

## What this proves

| 2nd line skill | Where the evidence is |
|---|---|
| Writing, selecting, updating and reporting with PostgreSQL | [`day1-sql-basics`](day1-sql-basics), [`day2-sql-investigations`](day2-sql-investigations) |
| Investigating data problems behind customer tickets | [`day2-sql-investigations`](day2-sql-investigations) |
| APIs, status codes, auth, webhooks, integrations | [`day3-apis`](day3-apis) |
| Reading and assessing Python and JavaScript | [`day4-code-reading`](day4-code-reading) |
| Linux and log analysis | [`day5-linux-logs`](day5-linux-logs) |
| Contact-centre, dialer and CRM knowledge | [`day6-contact-centre`](day6-contact-centre) |
| Structured troubleshooting and communication | [`day7-evidence`](day7-evidence), [`TROUBLESHOOTING.md`](day7-evidence/TROUBLESHOOTING.md) |

## Progress

- [ x] Day 1 – SQL basics (10 queries, written by hand)
- [ ] Day 2 – SQL investigations (6 support scenarios)
- [ ] Day 3 – APIs and webhooks (mock CRM API + curl)
- [ ] Day 4 – Reading code (8 buggy scripts reviewed)
- [ ] Day 5 – Linux and logs (incident timeline from a log file)
- [ ] Day 6 – Contact centre and integrations knowledge
- [ ] Day 7 – Evidence sheet, troubleshooting playbook, mock interview

## Getting started

### 1. Practice database (PostgreSQL)

**With Docker:**
```bash
docker compose up -d
./scripts/setup_db.sh                          # loads schema + seed data
docker exec -it dialer-db psql -U support -d dialer   # opens psql inside the container, no install needed
```
Postgres runs entirely inside Docker, so there's nothing else to install. If you want `psql` on your own machine too (handy, not required): `sudo apt install postgresql-client`, then `psql -h localhost -p 5433 -U support -d dialer` (password: `support`).

**With Postgres already installed (e.g. on Ubuntu):**
```bash
sudo -u postgres createuser -s $USER    # once, if needed
createdb dialer
psql -d dialer -f db/schema.sql
psql -d dialer -f db/seed.sql
psql -d dialer
```

The data is a fake outbound dialer: `campaigns`, `agents`, `customers`, `calls` and `crm_sync_log`. **It's deliberately messy** (duplicates, bad phone formats, NULLs, timezone traps, a CRM outage), because real support tickets come from messy data.

### 2. Mock CRM API (Day 3)
```bash
python3 day3-apis/mock_crm_api.py      # runs on http://localhost:8080, no installs needed
```

## Rules I'm following

1. **Try first, then ask.** I attempt every exercise before using AI, and log it if I needed help.
2. **Explain it back.** I don't commit anything I can't explain line by line.
3. **Commit daily** with clear messages, so the history shows the work as it happened.
4. **No answer keys in this repo.** Solutions are mine, and they live in the `my_answers` / `findings` files.
