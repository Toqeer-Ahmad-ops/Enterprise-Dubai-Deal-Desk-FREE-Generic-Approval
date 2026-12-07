-- Day13 Age ORD-1018 to 20 min ago - Reminder zone
UPDATE public.generic_approval_queue
SET created_at = NOW() - INTERVAL '20 minutes'
WHERE idempotency_key LIKE '%ORD-1018';

-- Day13 Age ORD-1019 to 40 min ago - Expired zone
UPDATE public.generic_approval_queue
SET created_at = NOW() - INTERVAL '40 minutes'
WHERE idempotency_key LIKE '%ORD-1019';
