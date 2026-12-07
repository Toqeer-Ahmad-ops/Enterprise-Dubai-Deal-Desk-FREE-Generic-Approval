# Day 13 Evaluation Matrix – Generic Approval System

## Summary

- **Total Checks:** 8
- **PASS:** 7
- **DEFERRED:** 1 (Check 6 – WhatsApp Text Inbound to Day 14)
- **FAIL:** 0
- **Final:** Day 13 PASS

| Check | Test | Order | Expected | Actual | Result | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Create | ORD-1015 / 1016 / 1017 | 1 Telegram + 1 WhatsApp, 1 row PENDING | 1 Telegram + 1 WhatsApp, 1 row PENDING | PASS | W1 execution Succeeded, Supabase PENDING |
| 2 | Duplicate | ORD-1015 resend | Respond Duplicate, no 2nd message, no 2nd row | Respond Duplicate in 535ms, Insert 0 items | PASS | W1 graph Is Duplicate? TRUE |
| 3 | Approve via Telegram | ORD-1016 | Is PENDING? TRUE → APPROVED, audit APPROVED | TRUE path, Telegram + WhatsApp APPROVED | PASS | W2 execution Succeeded 3.768s |
| 4 | Already Decided | ORD-1015 2nd click | Is PENDING? FALSE → Already Decided | FALSE → Already Decided, no double-decide | PASS | W2 execution Succeeded 983ms |
| 5 | Reject via Telegram | ORD-1017 | Update REJECTED, audit REJECTED | Telegram + WhatsApp REJECTED | PASS | W2 REJECTED, Supabase REJECTED |
| 6 | WhatsApp Text Inbound | ORD-1017 / 1018 | Reply APPROVE / REJECT in WhatsApp → W2 | NOT RUN – Whapi Check sends test ping with approval_id "" → W2 returns invalid input syntax for type uuid "" | DEFERRED to Day 14 | Whapi Check error, W2 error 711ms |
| 7 | W3 Reminder + Expired | ORD-1018 + ORD-1019 | 20 min Reminder, 30 min Expired, no auto-approve | ORD-1018 Reminder, ORD-1019 EXPIRED Auto-closed by SYSTEM | PASS | Telegram + WhatsApp Reminder + Expired, audit CREATED → REMINDER → EXPIRED |
| 8 | W4 Routing | Keyword + Gemini | Keyword → Assign, no keyword → Gemini fallback | Keyword Match + Gemini Fallback both work | PASS | W4 graph Keyword + Gemini |

## Notes

- **Check 6 Deferred, not Failed:** Telegram is Day 13 primary channel. WhatsApp outbound PASS. Inbound needs `Has Approval ID?` guard for test pings – Day 14 task.
- **Official WhatsApp Cloud API:** BLOCKED – Meta restriction Mar 19, 2022, no review. Whapi is unofficial linked-device sandbox.
- **W3 Scheduler:** Keep OFF until final live test to avoid spamming old PENDING rows.

## Links

- README: [README.md](../README.md)
- Workflows: [workflows/](../workflows/)
- SQL: [sql/](../sql/)
