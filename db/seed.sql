-- Seed data for the practice dialer database.
-- Deterministic: same data every time you load it, so your answers stay reproducible.
-- The mess in here is on purpose. Don't read this file too closely before Day 2, or you'll spoil the investigations.

SELECT setseed(0.42);

-- ---------------------------------------------------------------- campaigns
INSERT INTO campaigns (name, dial_mode, status, crm, start_date) VALUES
  ('Car Finance Reclaim - Warm',   'progressive', 'active',   'salesforce', '2026-05-01'),
  ('Car Finance Reclaim - Cold',   'predictive',  'active',   'salesforce', '2026-05-15'),
  ('Energy Switch Q2',             'predictive',  'paused',   'hubspot',    '2026-04-01'),
  ('Insurance Renewals',           'preview',     'active',   'hubspot',    '2026-05-20'),
  ('Legacy Broadband Upsell',      'predictive',  'archived', NULL,         '2025-11-01');

-- ---------------------------------------------------------------- agents
INSERT INTO agents (name, team, is_ai, active) VALUES
  ('Sarah Jones',        'Team A', FALSE, TRUE),
  (' Mike Smith',        'Team A', FALSE, TRUE),
  ('priya patel ',       'Team B', FALSE, TRUE),
  ('Tom Wright',         'Team B', FALSE, TRUE),
  ('Leanne Hughes',      'Team A', FALSE, FALSE),
  ('Dan O''Brien',       'Team B', FALSE, TRUE),
  ('AI Agent - Nova',    'AI',     TRUE,  TRUE),
  ('AI Agent - Orion',   'AI',     TRUE,  TRUE);

-- ---------------------------------------------------------------- customers (300 originals)
WITH names AS (
  SELECT ARRAY['James','Olivia','Jack','Amelia','Harry','Isla','George','Ava','Noah','Mia',
               'Leo','Grace','Oscar','Freya','Charlie','Lily','Alfie','Ella','Thomas','Ruby'] AS f,
         ARRAY['Smith','Jones','Taylor','Brown','Williams','Wilson','Johnson','Davies','Patel','Wright',
               'Walker','Hughes','Evans','Roberts','Green','Hall','Wood','Clarke','Khan','Lewis'] AS l,
         ARRAY['SK1 1AA','SK4 2BD','M1 3EF','M20 4GH','OL6 7JK','WA14 2LM','BL1 5NP','SK8 3QR'] AS pc
)
INSERT INTO customers (first_name, last_name, phone, email, postcode, consent_marketing, created_at)
SELECT f[1 + floor(random()*20)::int],
       l[1 + floor(random()*20)::int],
       -- the same UK mobile, written five different ways
       CASE floor(random()*5)::int
         WHEN 0 THEN '07700 ' || lpad(g::text, 6, '0')
         WHEN 1 THEN '+447700' || lpad(g::text, 6, '0')
         WHEN 2 THEN '447700'  || lpad(g::text, 6, '0')
         WHEN 3 THEN '07700' || lpad(g::text, 6, '0')
         ELSE        '(07700) ' || substr(lpad(g::text, 6, '0'),1,3) || '-' || substr(lpad(g::text, 6, '0'),4,3)
       END,
       CASE WHEN random() < 0.1 THEN NULL ELSE 'customer' || g || '@example.com' END,
       pc[1 + floor(random()*8)::int],
       CASE WHEN random() < 0.15 THEN NULL ELSE random() < 0.6 END,
       TIMESTAMPTZ '2026-03-01 09:00+00' + (random() * INTERVAL '80 days')
FROM generate_series(900001, 900300) AS g, names;

-- ---------------------------------------------------------------- 15 duplicates (re-imported leads, different phone format)
INSERT INTO customers (first_name, last_name, phone, email, postcode, consent_marketing, created_at)
SELECT c.first_name,
       c.last_name,
       '+44 7700 ' || right(regexp_replace(c.phone, '\D', '', 'g'), 6),
       c.email,
       c.postcode,
       NULL,
       TIMESTAMPTZ '2026-05-28 02:15+00'
FROM customers c
WHERE c.id IN (3, 17, 25, 42, 58, 77, 91, 104, 130, 152, 177, 201, 222, 250, 266);

-- ---------------------------------------------------------------- calls (1-14 June 2026)
INSERT INTO calls (customer_id, campaign_id, agent_id, started_at, duration_seconds, disposition)
SELECT customer_id, campaign_id,
       CASE WHEN outcome IN ('NO_ANSWER','BUSY','VOICEMAIL','ABANDONED') THEN NULL ELSE agent_id END,
       started_at,
       CASE WHEN outcome IN ('NO_ANSWER','BUSY','ABANDONED') THEN 0
            WHEN outcome = 'VOICEMAIL' THEN 20 + floor(random()*15)::int
            ELSE 45 + floor(random()*600)::int END,
       -- AI agents write outcomes in mixed case via a different integration; humans sometimes forget to set one
       CASE WHEN agent_id IN (7, 8) AND outcome IN ('SALE','CALLBACK','NOT_INTERESTED')
                 THEN initcap(lower(outcome))
            WHEN agent_id NOT IN (7, 8) AND outcome NOT IN ('NO_ANSWER','BUSY','VOICEMAIL','ABANDONED') AND random() < 0.06
                 THEN NULL
            ELSE outcome END
FROM (
  SELECT
    CASE WHEN random() < 0.9 THEN 1 + floor(random()*280)::int ELSE 301 + floor(random()*15)::int END AS customer_id,
    (ARRAY[1,1,1,2,2,2,2,3,4,4])[1 + floor(random()*10)::int]                                        AS campaign_id,
    (ARRAY[1,2,3,4,6,7,7,8])[1 + floor(random()*8)::int]                                               AS agent_id,
    -- 08:00-20:00 UK time (BST = UTC+1), so 07:00-19:00 UTC
    TIMESTAMPTZ '2026-06-01 07:00+00' + (d * INTERVAL '1 day') + (random() * INTERVAL '12 hours')     AS started_at,
    (ARRAY['SALE','CALLBACK','NOT_INTERESTED','NOT_INTERESTED','NO_ANSWER','NO_ANSWER','NO_ANSWER',
           'BUSY','VOICEMAIL','VOICEMAIL','ABANDONED','WRONG_NUMBER'])[1 + floor(random()*12)::int]   AS outcome
  FROM generate_series(0, 13) AS d, generate_series(1, 300) AS n
  WHERE NOT (d IN (6, 13) AND n % 10 < 7)   -- quieter Sundays
) x
ORDER BY started_at;

-- Energy Switch Q2 was paused on 5 June but nobody removed it from the dialer schedule...
-- (calls after the pause date are a Day 2 talking point, not an error to fix)

-- A handful of impossible records: a sale with a zero-second call
UPDATE calls SET duration_seconds = 0
WHERE id IN (SELECT id FROM calls WHERE upper(disposition) = 'SALE' ORDER BY id LIMIT 12 OFFSET 40);

-- ---------------------------------------------------------------- CRM sync log
-- Every connected call (one with an agent) is pushed to the campaign's CRM a few seconds after it ends.
INSERT INTO crm_sync_log (call_id, crm, status, http_status, error_message, attempted_at)
SELECT c.id,
       cp.crm,
       CASE WHEN fail IS NULL THEN 'success' ELSE 'failed' END,
       COALESCE(fail, 201),
       CASE fail
         WHEN 401 THEN 'INVALID_SESSION_ID: Session expired or invalid'
         WHEN 429 THEN 'Rate limit exceeded. Retry after 10 seconds'
         WHEN 500 THEN 'Internal Server Error'
       END,
       c.started_at + make_interval(secs => c.duration_seconds + 4)
FROM calls c
JOIN campaigns cp ON cp.id = c.campaign_id
CROSS JOIN LATERAL (
  SELECT CASE
           -- Salesforce token expired overnight and nobody noticed until the morning
           WHEN cp.crm = 'salesforce'
                AND c.started_at >= TIMESTAMPTZ '2026-06-09 15:42+00'
                AND c.started_at <  TIMESTAMPTZ '2026-06-10 09:17+00' THEN 401
           WHEN cp.crm = 'hubspot' AND random() < 0.03 THEN 429
           WHEN random() < 0.01 THEN 500
         END AS fail
) f
WHERE c.agent_id IS NOT NULL AND cp.crm IS NOT NULL;

ANALYZE;
