# Day 4 – Reading and assessing code

The 2nd line advert asks for **reading and assessing** Python and JavaScript, not writing it from scratch. This day trains that: you get a ticket and some code, and you find the bug and explain it.

Each file has a ticket at the top. For each one, fill in [`findings.md`](findings.md):

1. **The bug**: point to the exact line
2. **Why it causes the customer's symptom**
3. **Suggested fix**: describe it in words; a one-line code change is a bonus
4. **How I'd confirm it**: what I'd check or run to prove it
5. **Escalate?**: could 2nd line fix this (config/data), or does it need 3rd line/dev (a code change)?

| # | File | Ticket |
|---|---|---|
| 1 | `python/01_import_leads.py` | Lead import fails since the CRM export changed |
| 2 | `python/02_push_to_crm.py` | Nothing syncs after the token was rotated |
| 3 | `python/03_callback_dates.py` | Callbacks on the wrong date, some error |
| 4 | `python/04_sync_with_retry.py` | Sync "running", nothing arrives, no errors |
| 5 | `python/05_search_customer.py` | Searching for O'Brien crashes |
| 6 | `javascript/01_get_contact.js` | Contact panel shows `[object Promise]` |
| 7 | `javascript/02_call_status.js` | "Connected" badge is wrong |
| 8 | `javascript/03_load_all_contacts.js` | Only 5 of 22 contacts load |

**Try each one for 10 minutes before you ask Claude.** If you do ask, ask for a *hint*, not the answer, and log it.

You can actually run a few of these to see the bug happen:
```bash
python3 python/03_callback_dates.py
node javascript/02_call_status.js
node javascript/03_load_all_contacts.js     # run day3-apis/mock_crm_api.py first
```

**Stretch goal:** fix `javascript/03_load_all_contacts.js` so it loads all 22 contacts from the mock API. Then commit the fix as a separate file (`03_load_all_contacts_fixed.js`), so the before and after are both visible.

---

### Done?
`git commit -m "Day 4: code review of 8 buggy integration scripts"`
