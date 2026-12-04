# Day 3 – APIs and webhooks

A lot of 2nd line tickets are really integration tickets: *"calls aren't syncing to HubSpot"*, *"Zapier stopped working"*, *"the webhook isn't firing"*. You need to test an API yourself and understand what it tells you.

Start the mock CRM in one terminal:
```bash
python3 mock_crm_api.py
```
Use a second terminal for `curl`. Record every command and response in [`api_log.md`](api_log.md).

---

## Part 1 – Status codes (fill in the table in `api_log.md`)
Make the API return each of these: **200, 201, 400, 401, 403, 404, 415, 422, 429, 500**. For each one, record:
- the `curl` command that caused it
- what it means
- **whose problem it is**: the customer's config, our platform, or the CRM's side?

Useful `curl` flags: `-i` (show headers), `-X POST`, `-H "Header: value"`, `-d '{"json": true}'`

Starting points:
```bash
curl -i http://localhost:8080/health
curl -i http://localhost:8080/contacts
curl -i -H "Authorization: Bearer good-token-123" http://localhost:8080/contacts
```

## Part 2 – Debug these broken requests
Each of these fails. Run it, read the error, then fix it.
```bash
# 1
curl -i -H "Authorization: good-token-123" http://localhost:8080/contacts
# 2
curl -i -X POST -H "Authorization: Bearer good-token-123" -d '{"contact_id": 4, "disposition": "SALE", "duration_seconds": 120}' http://localhost:8080/calls
# 3
curl -i -X POST -H "Authorization: Bearer good-token-123" -H "Content-Type: application/json" -d '{"contact_id": 4, "disposition": "SALE"}' http://localhost:8080/calls
# 4
curl -i -X POST -H "Authorization: Bearer good-token-123" -H "Content-Type: application/json" -d "{'contact_id': 4}" http://localhost:8080/calls
# 5
curl -i -H "Authorization: Bearer expired-token-999" http://localhost:8080/contacts/4
```

## Part 3 – Pagination
`GET /contacts` returns 5 per page. How many contacts are there in total? How do you know when to stop? (Look at `has_more`.) **This is a common integration bug: code that only reads page 1.**

## Part 4 – Rate limiting
Hit `/contacts` 7 times quickly (`for i in $(seq 7); do curl -s -o /dev/null -w "%{http_code}\n" -H "Authorization: Bearer good-token-123" http://localhost:8080/contacts; done`). What happens, and what header tells the client how long to wait? How should a well-built integration handle this?

## Part 5 – Webhooks
1. Send something to `POST /webhooks/test` and look at what comes back. That's what a receiving system "sees".
2. Go to [webhook.site](https://webhook.site), get a URL, and `curl` a JSON payload to it. You've just done what the dialer does when it fires a webhook into Zapier.
3. In your own words: **what's the difference between an API call and a webhook?** (Who starts the conversation?)

## Part 6 – Your own project
Write 5–6 lines on your **lead status board**: which API it polls, how it authenticates, and the first three things you'd check if it stopped updating.

---

### Done?
`git commit -m "Day 3: API status codes, debugging, pagination, rate limits, webhooks"`
