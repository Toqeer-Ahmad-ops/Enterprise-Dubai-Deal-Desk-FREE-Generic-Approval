create table public.generic_business_config (
  business_id text not null,
  business_name text null,
  telegram_chat_id text null,
  whatsapp_number text null,
  approver_name text null,
  is_active boolean null default true,
  constraint generic_business_config_pkey primary key (business_id)
) TABLESPACE pg_default;
