-- Day13 - generic_approval_queue - generic approval, any business
create table public.generic_approval_queue (
  id uuid not null default gen_random_uuid (),
  business_id text not null,
  request_type text not null,
  idempotency_key text not null,
  payload jsonb not null,
  status text null default 'PENDING'::text,
  approver_chat_id text null,
  decided_by text null,
  decision_note text null,
  priority text null default 'MEDIUM'::text,
  assigned_to text null,
  reminder_count integer null default 0,
  created_at timestamp with time zone null default now(),
  decided_at timestamp with time zone null,
  expires_at timestamp with time zone null,
  constraint generic_approval_queue_pkey primary key (id),
  constraint generic_approval_queue_idempotency_key_key unique (idempotency_key)
);
