# ✅🛡️ Day13-Generic-Approval-DXB – Enterprise Dubai Deal Desk – FREE Stack

![n8n 2.47.4](https://img.shields.io/badge/n8n-2.47.4-EA4B71?logo=n8n&logoColor=white)
![Supabase Postgres](https://img.shields.io/badge/Supabase-Postgres-3ECF8E?logo=supabase&logoColor=white)
![Telegram Bot API](https://img.shields.io/badge/Telegram-Bot_API-26A5E4?logo=telegram&logoColor=white)
![Whapi WhatsApp](https://img.shields.io/badge/Whapi-WhatsApp-25D366?logo=whatsapp&logoColor=white)
![Gemini Fallback](https://img.shields.io/badge/Gemini-2.5_Flash-4285F4?logo=google&logoColor=white)
![Human Approval](https://img.shields.io/badge/Human_Approval-Required-FF0000)
![Idempotency UNIQUE](https://img.shields.io/badge/Idempotency-UNIQUE_key-00C853)
![Generic Template](https://img.shields.io/badge/Generic-Any_Business-FFC107)
![FREE Stack](https://img.shields.io/badge/FREE_Stack-No_Cloud_API-00BFA5)
![Dubai UAE](https://img.shields.io/badge/Dubai-UAE-FF6D00)
![Multi-Agent Ready](https://img.shields.io/badge/Multi_Agent-Ready-9C27B0)
![No Auto Approve](https://img.shields.io/badge/No_Auto_Approve-Human_Only-D32F2F)

Prod-grade Dubai Deal Desk Day 13 — Generic Approval System — Any Business, Not Just Real Estate — n8n 2.47.4 + Supabase + Telegram + WhatsApp + Gemini

> Day 13/30 of 30-Day AI Sprint | FREE Stack | W1 Create + W2 Handler-Gate + W3 Timeout + W4 Routing | Telegram ✅ APPROVE / ❌ REJECT | WhatsApp outbound ✅ | 7/8 live checks PASS, 1 Deferred
Day 13/30 - Generic Approval System - Any business, not just real estate - n8n + Supabase + Telegram + WhatsApp + Human Approval + Idempotency + Reminder 20min + Expired 30min

## ✨ Features – Day 13 Upgrade (vs Day 12)

- ✅ **Generic Template – NEW Day 13** – `business_id` + `request_type` + `payload jsonb` — any business can use same 4 workflows. Day 12 was RE / Finance / Order only, Day 13 is generic.

- 📲 **W1 Request Approval – NEW Day 13** – Validate + `.trim()` idempotency + `Check Duplicate` BEFORE insert. `idempotency_key = business_id:external_ref` — 1st send = `Insert PENDING`, resend = `Respond Duplicate`, 0 spam.

- 🛡️ **W2 Handler-Gate – NEW Day 13** – `Get Approval` → `Is PENDING?` → `Is Authorized?` → `Update Status` → `Audit` → `Answer Callback` → `Telegram Confirm` + `Whapi Confirm`. Already-decided = `Already Decided`, no double-decide.

- ⏰ **W3 Timeout Escalation – NEW Day 13** – `Reminder 20 min` + `Expired 30 min`. System never auto-approves. Expired = `Auto-closed by SYSTEM`.

- 🧭 **W4 Routing Matrix – NEW Day 13** – Keyword match first (`discount`, `refund`, `urgent`) → Gemini fallback if no keyword. Picks `assigned_to` + `approver_chat_id`.

- 👤 **Human-in-the-Loop – Day 13** – Every request logs `generic_approval_queue PENDING` FIRST → Then Telegram + WhatsApp ask. No money / external action without human click.

- 🔁 **Reliability** – `Always Output Data ON` + `idempotency_key UNIQUE` + `Response: Immediately` — prevents workflow stop on empty duplicate check.
## 🏗 Architecture – Day 13

![Architecture Day 13 – Dark Version](screenshots/day13-hero.jpg)

```mermaid
flowchart TD
    subgraph TRIGGERS ["Phase 1: Request"]
        A[External System / Reqbin] --> B1[Day13-W1-Request-Approval]
    end
    subgraph GATE ["Phase 2: Idempotency + Create"]
        B1 --> C1[Validate + Trim idempotency_key]
        C1 --> D1{Check Duplicate?}
        D1 -->|TRUE| E1[Respond Duplicate]
        D1 -->|FALSE| F1[Insert PENDING + Telegram + WhatsApp]
    end
    subgraph HUMAN ["Phase 3: Human Decision"]
        F1 --> G[Human clicks APPROVE / REJECT in Telegram]
        G --> H[Day13-W2-Handler-Gate]
        H --> I{Is PENDING?}
        I -->|FALSE| J[Already Decided]
        I -->|TRUE| K[Is Authorized?]
        K -->|TRUE| L[Update Status + Audit + Confirm]
    end
    subgraph TIMEOUT ["Phase 4: Timeout"]
        F1 --> M[Day13-W3-Timeout-Escalation]
        M --> N{Age?}
        N -->|20 min| O[Reminder]
        N -->|30 min| P[Expired - Auto-closed by SYSTEM]
    end
    subgraph ROUTING ["Phase 5: Routing"]
        F1 --> Q[Day13-W4-Routing-Matrix]
        Q --> R{Keyword Match?}
        R -->|YES| S[Assign Approver]
        R -->|NO| T[Gemini Fallback]
    end
    classDef primary fill:#1e293b,stroke:#3b82f6,stroke-width:2px,color:#f8fafc;
    classDef success fill:#064e3b,stroke:#10b981,stroke-width:2px,color:#ecfdf5;
    classDef alert fill:#7f1d1d,stroke:#ef4444,stroke-width:2px,color:#fef2f2;
    class B1,C1,D1,H,I,K,Q,R primary;
    class F1,L,O,S,T success;
    class E1,J,P alert;
```

---

## 💾 Supabase Persistence Layer – Day 13

**Table `generic_approval_queue`:**
- `id`, `business_id`, `request_type`, `idempotency_key UNIQUE`, `payload jsonb`, `status PENDING → APPROVED / REJECTED / EXPIRED`, `approver_chat_id`, `decided_by`, `decision_note`, `priority`, `assigned_to`, `reminder_count`, `created_at`, `decided_at`, `expires_at`
- `external_ref` is NOT a column — it lives inside `payload` + `idempotency_key`

**Table `generic_audit_log`:**
- `id`, `approval_id FK → approval_queue`, `business_id`, `event CREATED / APPROVED / REJECTED / REMINDER / EXPIRED / ROUTED`, `old_status`, `new_status`, `actor`, `detail`, `created_at`
- FK rule: Delete audit first, then queue — else `ERROR 23503`

**Table `generic_business_config`:**
- `business_id UNIQUE`, `business_name`, `approver_chat_id`, `approver_whatsapp`, `reminder_after_minutes 20`, `expire_after_minutes 30`, `is_active`

**Table `generic_routing_rules`:**
- `business_id`, `keyword`, `request_type`, `assigned_to`, `approver_chat_id`, `priority`, `is_active`
- Seed: `discount`, `refund`, `urgent`

**SQL files:** See `sql/01-generic_approval_queue.sql` → `05-age-orders-for-W3-test.sql`

## ⏰ Idempotency Fix – Day 13 NEW

### Bug:
`idempotency_key` from Reqbin had trailing `\n` → 1st row `key_length: 48` (dirty) vs 2nd row `47` (clean) → `Check Duplicate` missed dirty row → duplicate inserted.

### Fix:
```sql
-- Validate node - trim before Check + Insert
-- idempotency_key = business_id + ":" + external_ref, then .trim()
-- Check Duplicate searches clean 47, finds clean 47
-- Check Duplicate: idempotency_key = business_id:external_ref (trimmed)
-- Empty = NOT duplicate -> Insert PENDING. 1 row = duplicate -> Respond Duplicate.
-- UNIQUE(idempotency_key) = DB-level backup, 409 if race.
```
>"Business Value: Resend same ORD-1015 = Respond Duplicate, NO 2nd Telegram, NO 2nd WhatsApp, NO 2nd row."

---

## 📊 Results – Day 13

### 🚀 Production Executions – All Green Nodes

| Workflow | Execution | Result | Proof |
| --- | --- | --- | --- |
| **Day13-W1-Request-Approval** | `ORD-1015 1st Send` | ✅ `Insert PENDING` `1 item` | `Telegram + WhatsApp 1 msg` |
| **Day13-W1-Request-Approval** | `ORD-1015 Resend` | ✅ `Respond Duplicate` `535ms` | `0 Spam` |
| **Day13-W2-Handler-Gate** | `ORD-1016 APPROVE` | ✅ `Is PENDING? TRUE` → `Update APPROVED` | `Telegram + WhatsApp ✅ APPROVED` |
| **Day13-W2-Handler-Gate** | `ORD-1015 2nd Click` | ✅ `Already Decided` | `No double-decide` |
| **Day13-W2-Handler-Gate** | `ORD-1017 REJECT` | ✅ `Update REJECTED` | `Telegram + WhatsApp ❌ REJECTED` |
| **Day13-W3-Timeout-Escalation** | `ORD-1018 + ORD-1019` | ✅ `Reminder + Expired` | `20 min Reminder, 40 min Expired` |
| **Day13-W4-Routing-Matrix** | `Keyword + Gemini` | ✅ `Keyword Match` / `Gemini Fallback` | `assigned_to correct` |

#### 📲 Day13-W1 – Duplicate Gate
> `Validate + Trim` → `Check Duplicate 0 rows` → `Insert PENDING` → `Telegram + WhatsApp` | Resend → `Check Duplicate 1 row` → `Respond Duplicate`

#### ✅ Day13-W2 – Approve TRUE Path
> `Get Approval PENDING` → `Is PENDING? TRUE` → `Is Authorized? TRUE` → `Update Status APPROVED` → `Audit APPROVED` → `Answer Callback` → `Telegram + Whapi Confirm`

#### ⏰ Day13-W3 – Reminder + Expired
> `Get Stuck PENDING 2 items` → `Is Expired?` per-item → ORD-1019 `TRUE → EXPIRED`, ORD-1018 `FALSE → Reminder`

### 📬 Telegram + WhatsApp Proof – Real

Subject: ✅ NEW APPROVAL REQUEST - ORD-1016
Approval ID: 339a05f5-... | Amount: 2500 | Customer: Test Customer

Subject:⏰ REMINDER - ORD-1018 - Waiting: 20 min - Action needed in 9 min

Subject: 🚨 TIMEOUT - APPROVAL EXPIRED - ORD-1019 - Waited: 40 min - Auto-closed by SYSTEM

## 🛠 Tech Stack – Day 13

| Technology | Version | Purpose |
| --- | --- | --- |
| **n8n** | 2.47.4 Self-Hosted Docker | W1 + W2 + W3 + W4 orchestration |
| **Supabase** | Postgres | generic_approval_queue, generic_audit_log, generic_business_config, generic_routing_rules |
| **Telegram** | Bot API | Primary approval channel - APPROVE / REJECT buttons |
| **Whapi** | WhatsApp Sandbox | Parallel outbound channel - approval + confirm + reminder + expired |
| **Gemini** | 2.5 Flash FREE | W4 fallback when no keyword match |
| **Docker** | 4.99.0 | n8n self-hosted |

## 📸 Screenshots – Day 13

### 1. Architecture Day 13 – Generic Approval System (Main)
![Architecture](screenshots/day13-hero.jpg)

### 2. W1 Duplicate Gate – 1st Send vs Resend
![W1 Duplicate](screenshots/day13-w1-duplicate.png)

### 3. W2 Approve TRUE Path – PENDING → APPROVED
![W2 Approve](screenshots/day13-w2-approve.png)

### 4. W2 Already Decided – 2nd Click Guard
![W2 Already Decided](screenshots/day13-w2-already-decided.png)

### 5. W4 Routing Matrix – Keyword + Gemini Fallback
![W4 Routing](screenshots/day13-w4-routing.png)

### 6. Supabase Audit Log – CREATED → REMINDER → EXPIRED + Telegram + WhatsApp Timeout
![Audit Log](screenshots/day13-audit-log.png)
![Telegram + WhatsApp Timeout](screenshots/day13-telegram-whatsapp-timeout.png)

## 🐛 Production Bugs Fixed – Day 12 vs Day 13

| # | Day 12 / Day 13 Early ❌ Problem | Day 13 ✅ Fix | Impact |
| --- | --- | --- | --- |
| 1 | **`external_ref` is not a column** – UPDATE with `WHERE external_ref = 'ORD-1018'` failed | Use `WHERE idempotency_key LIKE '%ORD-1018'` | **W3 test works** |
| 2 | **`idempotency_key` 48 vs 47** – Trailing `\n` from Reqbin → duplicate missed | `Validate .trim()` before Check + Insert | **Duplicate gate works** |
| 3 | **DELETE failed FK 23503** – `generic_audit_log` still references approval | Delete audit first, then queue | **Cleanup works** |
| 4 | **Telegram webhook localhost** – n8n shows `http://localhost:5678` | Use ngrok URL manually `https://rematch-extent-geology.ngrok-free.dev/webhook/...` | **Approve clicks reach W2** |
| 5 | **Whapi Check `""` UUID error** – Test ping has no `approval_id` → `invalid input syntax for type uuid: ""` | Ignore test ping, deferred to Day 14 | **Real approvals unaffected** |
| 6 | **Answer Callback transient** – `connection closed unexpectedly` on 1st ORD-1015 click | Retry click, status already APPROVED → Already Decided | **No logic bug** |

> **Key Patterns:** `Trim before Check` + `Check Duplicate BEFORE Insert` + `Delete audit before queue` + `Use ngrok URL, not localhost UI` prevents duplicate + FK + webhook bugs.

## 📊 Evaluation

See [Day 13 Evaluation Matrix](docs/Day13-Evaluation-Matrix.md) — Day 13 rows 1-8: 7 PASS, 1 Deferred (Check 6 WhatsApp inbound to Day 14).

| Check | Result |
| --- | --- |
| 1 Create | PASS |
| 2 Duplicate | PASS |
| 3 Approve Telegram | PASS |
| 4 Already Decided | PASS |
| 5 Reject Telegram | PASS |
| 6 WhatsApp Text Inbound | DEFERRED to Day 14 |
| 7 W3 Reminder + Expired | PASS |
| 8 W4 Routing | PASS |

**Final: 7/8 PASS, 1 Deferred = Day 13 PASS**

## 🔮 What's Next – Day 14 + Multi-Agent System

### Day 14 – WhatsApp Inbound + Multi-Agent
- WhatsApp text `APPROVE ORD-XXXX` → W2 Parse `messages[0]` branch + `Has Approval ID?` guard for test pings
- Multi-Agent: Supervisor routes to RE / Finance / Order agents

### Day 15+ – Production Hardening
- Retry for `Answer Callback` transient errors
- `WEBHOOK_URL` env in Docker so n8n UI shows ngrok URL

## 👨💻 Author
**Toqeer Ahmad** — AI Automation / n8n / AI Agent Engineer — Dubai, UAE
- GitHub: https://github.com/Toqeer-Ahmad-ops
- LinkedIn: https://www.linkedin.com/in/toqeer-ahmad-498800220

## 📄 License

See [LICENSE.md](LICENSE.md) — Same as Day 12. All rights reserved. No free copy / reuse without permission.

## 🔗 Related

- Day 12: [Enterprise-Dubai-Deal-Desk-FREE-Supervisor-Lite](https://github.com/Toqeer-Ahmad-ops/Enterprise-Dubai-Deal-Desk-FREE-Supervisor-Lite/tree/main)
- Day 13: This repo — Generic Approval System
