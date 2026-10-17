-- Commerio — tạo bảng phân hệ tuỳ chọn (Purchasing, Channel, Inbox, Assistant, Report, đối soát sàn, hoá đơn nhà cung cấp). Chạy sau supabase-core.sql.
-- Sinh từ report/assets/erd/*.json bằng build_sql.mjs, không sửa tay. Chạy được nhiều lần (if not exists).
-- Quy ước: docs/17 (mỗi module một schema), docs/19 (D1: khoá ngoại thật chỉ trong cùng module).
-- RLS: mỗi bảng chỉ thấy dòng có company_id = current_setting('app.company_id'). Backend đặt giá trị này
--      bằng `set local app.company_id = '<uuid>'` đầu mỗi giao dịch. Role postgres và service_role của
--      Supabase bỏ qua RLS; muốn thử RLS thì dùng role khác hoặc `alter table ... force row level security`.

create extension if not exists pgcrypto;
create extension if not exists vector;

create schema if not exists "channel";
create schema if not exists "inbox";
create schema if not exists "purchasing";
create schema if not exists "finance";
create schema if not exists "assistant";
create schema if not exists "report";

do $$ begin
  create type public.marketplace as enum ('tiktok', 'shopee', 'lazada', 'mock');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.shop_status as enum ('connected', 'expiring', 'deauthorized', 'disconnected');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.message_kind as enum ('messenger', 'email', 'zalo_oa', 'tiktok_chat', 'shopee_chat');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.msg_direction as enum ('inbound', 'outbound');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.send_status as enum ('pending', 'sent', 'failed');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.po_status as enum ('draft', 'pending_approval', 'approved', 'receiving', 'received', 'cancelled');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.po_source as enum ('manual', 'auto_reorder');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.match_status as enum ('matched', 'discrepancy', 'refund_tagged');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.doc_processing as enum ('processing', 'ready', 'failed');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.order_source as enum ('marketplace', 'inbox', 'manual');
exception when duplicate_object then null;
end $$;

create table if not exists "channel"."shops" (
  id uuid default gen_random_uuid() not null,
  platform public.marketplace,
  external_shop_id text,
  shop_name text,
  region text,
  access_token_enc bytea,
  refresh_token_enc bytea,
  access_expires_at timestamptz,
  status public.shop_status,
  last_order_sync_at timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, external_shop_id)
);
alter table "channel"."shops" enable row level security;
drop policy if exists company_isolation on "channel"."shops";
create policy company_isolation on "channel"."shops" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "channel"."channel_listings" (
  id uuid default gen_random_uuid() not null,
  shop_id uuid,
  variant_id uuid,
  external_product_id text,
  external_sku_id text,
  listing_status text,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, external_sku_id),
  foreign key (shop_id) references "channel"."shops" (id)
);
create index if not exists channel_listings_shop_id_idx on "channel"."channel_listings" (shop_id);
create index if not exists channel_listings_variant_id_idx on "channel"."channel_listings" (variant_id);
alter table "channel"."channel_listings" enable row level security;
drop policy if exists company_isolation on "channel"."channel_listings";
create policy company_isolation on "channel"."channel_listings" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "channel"."raw_orders" (
  id uuid default gen_random_uuid() not null,
  shop_id uuid,
  order_id uuid,
  external_order_id text,
  external_status text,
  payload jsonb,
  external_update_time timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, external_order_id),
  foreign key (shop_id) references "channel"."shops" (id)
);
create index if not exists raw_orders_shop_id_idx on "channel"."raw_orders" (shop_id);
create index if not exists raw_orders_order_id_idx on "channel"."raw_orders" (order_id);
alter table "channel"."raw_orders" enable row level security;
drop policy if exists company_isolation on "channel"."raw_orders";
create policy company_isolation on "channel"."raw_orders" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "channel"."webhook_events" (
  id bigint generated always as identity not null,
  platform public.marketplace,
  notification_id text,
  event_type text,
  payload jsonb,
  received_at timestamptz,
  processed_at timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  primary key (id),
  unique (company_id, notification_id)
);
alter table "channel"."webhook_events" enable row level security;
drop policy if exists company_isolation on "channel"."webhook_events";
create policy company_isolation on "channel"."webhook_events" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "inbox"."message_channels" (
  id uuid default gen_random_uuid() not null,
  kind public.message_kind,
  external_account_id text,
  display_name text,
  shop_id uuid,
  access_token_enc bytea,
  status text,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, external_account_id)
);
create index if not exists message_channels_shop_id_idx on "inbox"."message_channels" (shop_id);
alter table "inbox"."message_channels" enable row level security;
drop policy if exists company_isolation on "inbox"."message_channels";
create policy company_isolation on "inbox"."message_channels" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "inbox"."conversations" (
  id uuid default gen_random_uuid() not null,
  message_channel_id uuid,
  customer_identity_id uuid,
  assignee_id uuid,
  external_conversation_id text,
  last_message_at timestamptz,
  unread_count integer,
  reply_window_expires_at timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  foreign key (message_channel_id) references "inbox"."message_channels" (id)
);
create index if not exists conversations_message_channel_id_idx on "inbox"."conversations" (message_channel_id);
create index if not exists conversations_customer_identity_id_idx on "inbox"."conversations" (customer_identity_id);
create index if not exists conversations_assignee_id_idx on "inbox"."conversations" (assignee_id);
alter table "inbox"."conversations" enable row level security;
drop policy if exists company_isolation on "inbox"."conversations";
create policy company_isolation on "inbox"."conversations" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "inbox"."conversation_notes" (
  id uuid default gen_random_uuid() not null,
  conversation_id uuid,
  author_id uuid,
  body text,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  foreign key (conversation_id) references "inbox"."conversations" (id)
);
create index if not exists conversation_notes_conversation_id_idx on "inbox"."conversation_notes" (conversation_id);
create index if not exists conversation_notes_author_id_idx on "inbox"."conversation_notes" (author_id);
alter table "inbox"."conversation_notes" enable row level security;
drop policy if exists company_isolation on "inbox"."conversation_notes";
create policy company_isolation on "inbox"."conversation_notes" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "inbox"."messages" (
  id uuid default gen_random_uuid() not null,
  conversation_id uuid,
  external_message_id text,
  direction public.msg_direction,
  type text,
  content jsonb,
  sender_id uuid,
  send_status public.send_status,
  sent_at timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  primary key (id),
  unique (company_id, external_message_id),
  foreign key (conversation_id) references "inbox"."conversations" (id)
);
create index if not exists messages_conversation_id_idx on "inbox"."messages" (conversation_id);
create index if not exists messages_sender_id_idx on "inbox"."messages" (sender_id);
alter table "inbox"."messages" enable row level security;
drop policy if exists company_isolation on "inbox"."messages";
create policy company_isolation on "inbox"."messages" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "inbox"."tags" (
  id uuid default gen_random_uuid() not null,
  name text,
  color text,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, name)
);
alter table "inbox"."tags" enable row level security;
drop policy if exists company_isolation on "inbox"."tags";
create policy company_isolation on "inbox"."tags" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "inbox"."conversation_tags" (
  conversation_id uuid not null,
  tag_id uuid not null,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (conversation_id, tag_id),
  foreign key (conversation_id) references "inbox"."conversations" (id),
  foreign key (tag_id) references "inbox"."tags" (id)
);
create index if not exists conversation_tags_conversation_id_idx on "inbox"."conversation_tags" (conversation_id);
create index if not exists conversation_tags_tag_id_idx on "inbox"."conversation_tags" (tag_id);
alter table "inbox"."conversation_tags" enable row level security;
drop policy if exists company_isolation on "inbox"."conversation_tags";
create policy company_isolation on "inbox"."conversation_tags" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "purchasing"."suppliers" (
  id uuid default gen_random_uuid() not null,
  name text,
  phone text,
  email text,
  address text,
  archived_at timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id)
);
alter table "purchasing"."suppliers" enable row level security;
drop policy if exists company_isolation on "purchasing"."suppliers";
create policy company_isolation on "purchasing"."suppliers" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "purchasing"."purchase_orders" (
  id uuid default gen_random_uuid() not null,
  code text,
  supplier_id uuid,
  status public.po_status,
  status_reason text,
  source public.po_source,
  total numeric(18,2),
  created_by uuid,
  approved_by uuid,
  approved_at timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, code),
  check (status in ('draft', 'cancelled') or supplier_id is not null),
  foreign key (supplier_id) references "purchasing"."suppliers" (id)
);
create index if not exists purchase_orders_supplier_id_idx on "purchasing"."purchase_orders" (supplier_id);
create index if not exists purchase_orders_created_by_idx on "purchasing"."purchase_orders" (created_by);
create index if not exists purchase_orders_approved_by_idx on "purchasing"."purchase_orders" (approved_by);
alter table "purchasing"."purchase_orders" enable row level security;
drop policy if exists company_isolation on "purchasing"."purchase_orders";
create policy company_isolation on "purchasing"."purchase_orders" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "purchasing"."purchase_order_lines" (
  id uuid default gen_random_uuid() not null,
  po_id uuid,
  variant_id uuid,
  ordered_qty integer,
  received_qty integer,
  unit_price numeric(18,2),
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  check (ordered_qty is null or ordered_qty > 0),
  check (unit_price is null or unit_price >= 0),
  check (received_qty >= 0),
  foreign key (po_id) references "purchasing"."purchase_orders" (id)
);
create index if not exists purchase_order_lines_po_id_idx on "purchasing"."purchase_order_lines" (po_id);
create index if not exists purchase_order_lines_variant_id_idx on "purchasing"."purchase_order_lines" (variant_id);
alter table "purchasing"."purchase_order_lines" enable row level security;
drop policy if exists company_isolation on "purchasing"."purchase_order_lines";
create policy company_isolation on "purchasing"."purchase_order_lines" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "finance"."supplier_invoices" (
  id uuid default gen_random_uuid() not null,
  supplier_id uuid,
  purchase_order_id uuid,
  invoice_no text,
  invoice_date date,
  amount numeric(18,2),
  amount_due numeric(18,2),
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  check (amount > 0)
);
create index if not exists supplier_invoices_supplier_id_idx on "finance"."supplier_invoices" (supplier_id);
create index if not exists supplier_invoices_purchase_order_id_idx on "finance"."supplier_invoices" (purchase_order_id);
alter table "finance"."supplier_invoices" enable row level security;
drop policy if exists company_isolation on "finance"."supplier_invoices";
create policy company_isolation on "finance"."supplier_invoices" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "finance"."settlement_statements" (
  id uuid default gen_random_uuid() not null,
  shop_id uuid,
  external_statement_id text,
  statement_time timestamptz,
  settlement_amount numeric(18,2),
  payment_status text,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, external_statement_id)
);
create index if not exists settlement_statements_shop_id_idx on "finance"."settlement_statements" (shop_id);
alter table "finance"."settlement_statements" enable row level security;
drop policy if exists company_isolation on "finance"."settlement_statements";
create policy company_isolation on "finance"."settlement_statements" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "finance"."settlement_lines" (
  id uuid default gen_random_uuid() not null,
  statement_id uuid,
  order_id uuid,
  external_order_id text,
  revenue numeric(18,2),
  settlement numeric(18,2),
  fees jsonb,
  match_status public.match_status,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  foreign key (statement_id) references "finance"."settlement_statements" (id)
);
create index if not exists settlement_lines_statement_id_idx on "finance"."settlement_lines" (statement_id);
create index if not exists settlement_lines_order_id_idx on "finance"."settlement_lines" (order_id);
alter table "finance"."settlement_lines" enable row level security;
drop policy if exists company_isolation on "finance"."settlement_lines";
create policy company_isolation on "finance"."settlement_lines" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "assistant"."documents" (
  id uuid default gen_random_uuid() not null,
  file_id uuid,
  title text,
  status public.doc_processing,
  uploaded_by uuid,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id)
);
create index if not exists documents_file_id_idx on "assistant"."documents" (file_id);
create index if not exists documents_uploaded_by_idx on "assistant"."documents" (uploaded_by);
alter table "assistant"."documents" enable row level security;
drop policy if exists company_isolation on "assistant"."documents";
create policy company_isolation on "assistant"."documents" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "assistant"."document_chunks" (
  id uuid default gen_random_uuid() not null,
  document_id uuid,
  chunk_index integer,
  content text,
  role_ids uuid[],
  embedding vector(1536),
  company_id uuid not null,
  created_at timestamptz not null default now(),
  primary key (id),
  foreign key (document_id) references "assistant"."documents" (id)
);
create index if not exists document_chunks_document_id_idx on "assistant"."document_chunks" (document_id);
alter table "assistant"."document_chunks" enable row level security;
drop policy if exists company_isolation on "assistant"."document_chunks";
create policy company_isolation on "assistant"."document_chunks" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "assistant"."document_roles" (
  document_id uuid not null,
  role_id uuid not null,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (document_id, role_id),
  foreign key (document_id) references "assistant"."documents" (id)
);
create index if not exists document_roles_document_id_idx on "assistant"."document_roles" (document_id);
create index if not exists document_roles_role_id_idx on "assistant"."document_roles" (role_id);
alter table "assistant"."document_roles" enable row level security;
drop policy if exists company_isolation on "assistant"."document_roles";
create policy company_isolation on "assistant"."document_roles" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "report"."daily_channel_summary" (
  company_id uuid not null,
  day date not null,
  channel public.order_source not null,
  revenue numeric(18,2),
  cash_collected numeric(18,2),
  platform_fee numeric(18,2),
  payment_fee numeric(18,2),
  shipping_fee numeric(18,2),
  cogs numeric(18,2),
  profit numeric(18,2),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (company_id, day, channel)
);
alter table "report"."daily_channel_summary" enable row level security;
drop policy if exists company_isolation on "report"."daily_channel_summary";
create policy company_isolation on "report"."daily_channel_summary" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

-- Khoá ngoại từ bảng chính sang bảng mở rộng cùng module
do $$ begin
  alter table "finance"."receipts" add constraint receipts_settlement_line_id_fkey foreign key (settlement_line_id) references "finance"."settlement_lines" (id);
exception when duplicate_object then null;
end $$;
do $$ begin
  alter table "finance"."payment_vouchers" add constraint payment_vouchers_supplier_invoice_id_fkey foreign key (supplier_invoice_id) references "finance"."supplier_invoices" (id);
exception when duplicate_object then null;
end $$;
