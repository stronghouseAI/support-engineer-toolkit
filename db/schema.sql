-- Practice database: a fake outbound dialer platform.
-- Re-runnable: drops and recreates everything.

DROP TABLE IF EXISTS crm_sync_log, calls, customers, agents, campaigns CASCADE;

CREATE TABLE campaigns (
    id          SERIAL PRIMARY KEY,
    name        TEXT        NOT NULL,
    dial_mode   TEXT        NOT NULL CHECK (dial_mode IN ('predictive', 'progressive', 'preview')),
    status      TEXT        NOT NULL CHECK (status IN ('active', 'paused', 'archived')),
    crm         TEXT        CHECK (crm IN ('salesforce', 'hubspot')),
    start_date  DATE        NOT NULL
);

CREATE TABLE agents (
    id      SERIAL PRIMARY KEY,
    name    TEXT    NOT NULL,           -- watch out: not all names are clean
    team    TEXT    NOT NULL,
    is_ai   BOOLEAN NOT NULL DEFAULT FALSE,
    active  BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE customers (
    id                 SERIAL PRIMARY KEY,
    first_name         TEXT NOT NULL,
    last_name          TEXT NOT NULL,
    phone              TEXT,            -- free text: formats vary
    email              TEXT,
    postcode           TEXT,
    consent_marketing  BOOLEAN,
    created_at         TIMESTAMPTZ NOT NULL
);

CREATE TABLE calls (
    id                SERIAL PRIMARY KEY,
    customer_id       INT REFERENCES customers(id),
    campaign_id       INT NOT NULL REFERENCES campaigns(id),
    agent_id          INT REFERENCES agents(id),   -- NULL = call never reached an agent
    started_at        TIMESTAMPTZ NOT NULL,        -- stored in UTC
    duration_seconds  INT NOT NULL DEFAULT 0,
    disposition       TEXT,                        -- NULL = agent never set an outcome
    direction         TEXT NOT NULL DEFAULT 'outbound'
);

CREATE TABLE crm_sync_log (
    id             SERIAL PRIMARY KEY,
    call_id        INT NOT NULL REFERENCES calls(id),
    crm            TEXT NOT NULL,
    status         TEXT NOT NULL CHECK (status IN ('success', 'failed')),
    http_status    INT,
    error_message  TEXT,
    attempted_at   TIMESTAMPTZ NOT NULL
);

-- Deliberately NO index on calls.started_at or calls.customer_id (see Day 2, scenario F).
