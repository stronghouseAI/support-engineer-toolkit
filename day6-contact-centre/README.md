# Day 6 – Contact centre and integrations knowledge

No code today. Write [`notes.md`](notes.md) **in your own words**, as if you were explaining each topic to a new 1st liner. If you can't explain something simply, you don't know it yet.

Read and research however you like (including AI), but **close the tab before you write**.

## Topics

### Dialing
- Predictive vs progressive vs preview dialling: when would a client use each one?
- **Abandon rate** and Ofcom's persistent misuse rules (the 3% limit, the 2-second connection rule, information messages, caller ID)
- Answer machine detection (AMD): why it's useful, and why it causes false positives
- Dispositions / wrap codes, and why consistent ones matter (remember Day 2, Ticket B)

### Telephony basics
- What is SIP? What is a SIP trunk? (Remember the carrier-b failover from Day 5)
- Call quality: jitter, latency, packet loss, MOS score. What would you ask a customer who says "calls sound robotic"?
- Common SIP response codes: 180, 200, 403, 404, 486, 503

### Compliance (you know this side already, so make it shine)
- TPS/CTPS, consent, and calling frequency
- Call recording and GDPR: retention, subject access requests, PCI DSS (pausing recording during card payments)
- Why data sovereignty matters to clients in finance, healthcare and government

### Integrations
- CRM basics: objects, fields, field mapping, and what happens when a field is renamed
- Auth: API keys vs OAuth tokens, and why tokens expire (Day 2 Ticket C / Day 5)
- Zapier: triggers and actions
- Webhooks vs polling (Day 3)

### Conversational AI (Connex-style platforms)
- Speech-to-text (STT), text-to-speech (TTS), and how LLM agents fit into a call flow
- What can go wrong: STT mishearing accents or noise, the agent hallucinating, latency making conversations feel unnatural, and escalation to a human
- How you'd support a client who says "the AI agent keeps misunderstanding our customers". What would you look at first?

---

### Done?
`git commit -m "Day 6: contact centre, telephony, compliance and integration notes"`
