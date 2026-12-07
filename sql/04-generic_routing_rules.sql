create table public.generic_routing_rules (
  id uuid not null default gen_random_uuid (),
  keyword text not null,
  request_type text not null,
  approver text not null,
  priority text not null,
  is_active boolean null default true,
  constraint generic_routing_rules_pkey primary key (id),
  constraint generic_routing_rules_keyword_key unique (keyword)
) TABLESPACE pg_default;
