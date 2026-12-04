# Day 1 – SQL basics (by hand)

**Goal:** write 10 queries without AI help. Get the right answer, and be able to say *why* it's right.

**Rules:** write your query in [`my_answers.sql`](my_answers.sql) under each question number. Put the result (or row count) in a comment underneath. If you got stuck and needed help, say so in the [learning log](../LEARNING_LOG.md).

**First:** run `\dt` and `\d calls` in `psql`, and read every table's columns before you start. Real 2nd liners always look at the schema first.

---

### Warm-up
1. How many customers are there? How many have **no email address**?
2. List all campaigns that are currently `active`, showing name, dial mode and CRM.
3. Show the number of calls per campaign, using the campaign **name** rather than the id, busiest first.

### Joins and grouping
4. For each agent, show their name, total calls handled, and average call duration in seconds (rounded to 1 decimal place). Only count calls that actually connected (`duration_seconds > 0`).
5. How many calls have **no disposition** (`NULL`) even though they reached an agent? Break it down by agent name.
6. List customers who have **never been called**. *(Hint: `LEFT JOIN` … `IS NULL`, or `NOT EXISTS`.)*

### Real-world mess
7. Some customers are duplicates: the same phone number written in different formats. Normalise the phone numbers (strip everything that isn't a digit, then compare the **last 10 digits**) and list every number that appears more than once. *(Hint: `regexp_replace(phone, '\D', '', 'g')`)*
8. Using `CASE`, group every call into `Contact` (it reached an agent) or `No contact` (no answer, busy, voicemail, abandoned), and count each group per campaign.
9. Which agents made **more than 35 sales**? Careful: are all sales written the same way? *(Hint: `HAVING`, `upper()`)*

### Dates
10. Show calls per day for the whole period, using the **UK date** rather than the UTC date: `(started_at AT TIME ZONE 'Europe/London')::date`. Which day was quietest, and can you explain why?

---

### Done?
- Commit: `git commit -m "Day 1: SQL basics, 10 queries"`
- Log your score out of 10 in the learning log.
