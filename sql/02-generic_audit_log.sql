-- Day13 - generic_audit_log - every decision audited
create table public.generic_audit_log (
  id uuid not null default gen_random_uuid (),
  approval_id uuid null,
  business_id text not null,
  event text not null,
  old_status text null,
  new_status text null,
  actor text null,
  detail text null,
  created_at timestamp with time zone null default now(),
  constraint generic_audit_log_pkey primary key (id),
  constraint generic_audit_log_approval_id_fkey foreign key (approval_id) references public.generic_approval_queue (id)
);
