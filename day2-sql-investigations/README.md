# Day 2 – SQL investigations (thinking like 2nd line)

At 2nd line, nobody hands you a SQL question. You get a **ticket**, and you work out the question yourself.

For each scenario, write up your work in [`investigations.md`](investigations.md) using this structure:

1. **What the customer says**
2. **My hypothesis** (what I think is going on, *before* running anything)
3. **Queries I ran** (paste them)
4. **What I found** (numbers)
5. **Root cause**
6. **Reply to the customer** (2–4 sentences, plain English, no jargon)
7. **Internal note / escalation** (what 3rd line or the dev team need to know, if anything)

---

### Ticket A – "Your report is missing a day"
> *"Our weekly report for 1–7 June shows fewer calls than our team says they made. It's like the 7th isn't there."*
> The report runs: `SELECT count(*) FROM calls WHERE started_at BETWEEN '2026-06-01' AND '2026-06-07';`

Why is it wrong? Write the corrected query, and say how many calls were missing.

### Ticket B – "Our sales figures are too low"
> *"Since we added the AI agents, our sales dashboard looks lower than our own count."*
> The dashboard runs: `SELECT count(*) FROM calls WHERE disposition = 'SALE';`

Find the real number, explain the gap, and suggest a fix for both the query and the data. (What would stop this happening again?)

### Ticket C – "Calls aren't showing in Salesforce"
> *"Calls from yesterday evening and this morning aren't in Salesforce. Everything else looks fine."* (logged 10 June, 10:00)

Use `crm_sync_log`. When did the failures start and stop? Which CRM, which error, and how many calls were affected? What's the likely root cause, and what has to happen to those failed records now? (Hint: think about re-syncing.)

### Ticket D – "Agent names look wrong in reports"
> *"Some agents show up twice in our pivot table, or sort strangely."*

Find the bad names. Then fix them **safely**:
```sql
BEGIN;
SELECT ... ;          -- 1. see exactly which rows you'll change
UPDATE ... ;          -- 2. change them
SELECT ... ;          -- 3. check the result
ROLLBACK;             -- 4. practise with ROLLBACK first, then run again with COMMIT
```
Explain in your write-up why you'd never run a bare `UPDATE` on a customer's live database.

### Ticket E – "We're calling the same people twice"
> *"A customer complained they got two calls in a row from us."*

Find the duplicate customers, and count how many calls went to the duplicate records. What would you recommend: merge, dedupe at import, or both? Is there any compliance risk here? (Think about consent, and the TPS rules on how often you can call someone.)

### Ticket F – "The calls page is slow"
> *"Searching a customer's call history takes ages."*

Run `EXPLAIN ANALYZE SELECT * FROM calls WHERE customer_id = 42;`. Then add an index, run it again, and compare. Explain what changed in plain English. (On a few thousand rows the gain is small. Explain why it matters at millions of rows.)

### Bonus – "Paused campaign still dialling?"
> *"We paused Energy Switch Q2. Why are we still seeing calls on it?"*

What can you prove from the data, and what *can't* you prove? (Hint: is there a "paused on" date anywhere?) What would you ask the customer, or the dev team?

---

### Done?
- Commit: `git commit -m "Day 2: six support investigations"`
