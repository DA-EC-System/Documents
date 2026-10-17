-- Commerio — tạo bảng chính (10 phân hệ luôn bật). Chạy file này trước.
-- Sinh từ report/assets/erd/*.json bằng build_sql.mjs, không sửa tay. Chạy được nhiều lần (if not exists).
-- Quy ước: docs/17 (mỗi module một schema), docs/19 (D1: khoá ngoại thật chỉ trong cùng module).
-- RLS: mỗi bảng chỉ thấy dòng có company_id = current_setting('app.company_id'). Backend đặt giá trị này
--      bằng `set local app.company_id = '<uuid>'` đầu mỗi giao dịch. Role postgres và service_role của
--      Supabase bỏ qua RLS; muốn thử RLS thì dùng role khác hoặc `alter table ... force row level security`.

create extension if not exists pgcrypto;

create schema if not exists "sales";
create schema if not exists "fulfillment";
create schema if not exists "inventory";
create schema if not exists "platform";
create schema if not exists "staff";
create schema if not exists "access";
create schema if not exists "identity";
create schema if not exists "audit";
create schema if not exists "files";
create schema if not exists "catalog";
create schema if not exists "pricing";
create schema if not exists "finance";
create schema if not exists "payment";

do $$ begin
  create type public.channel_kind as enum ('tiktok', 'shopee', 'lazada', 'mock', 'messenger', 'email', 'zalo_oa');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.order_source as enum ('marketplace', 'inbox', 'manual');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.payment_method as enum ('prepaid', 'cod');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.fulfillment_status as enum ('pending_confirmation', 'confirmed', 'picking', 'packing', 'issued', 'in_transit', 'delivered', 'delivery_failed', 'cancelled');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.change_source as enum ('user', 'marketplace', 'system');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.batch_status as enum ('open', 'picking', 'packed', 'done');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.receipt_kind as enum ('purchase', 'manual', 'delivery_return');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.doc_status as enum ('draft', 'done', 'cancelled');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.issue_kind as enum ('manual', 'order');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.reservation_status as enum ('active', 'consumed', 'released');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.company_status as enum ('active', 'locked');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.module_code as enum ('platform', 'identity', 'staff', 'access', 'audit', 'files', 'catalog', 'pricing', 'inventory', 'purchasing', 'sales', 'fulfillment', 'finance', 'payment', 'channel', 'inbox', 'notification', 'assistant', 'report');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.membership_status as enum ('active', 'suspended');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.role_kind as enum ('builtin', 'custom');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.audit_action as enum ('create', 'update', 'delete');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.pricelist_type as enum ('standard', 'channel');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.invoice_status as enum ('posted', 'reversed');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.unmatched_reason as enum ('no_payment_code', 'amount_mismatch', 'order_cancelled');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.unmatched_status as enum ('open', 'assigned', 'refunded');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.receipt_source as enum ('gateway', 'cod', 'settlement', 'unmatched_assignment');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.voucher_status as enum ('draft', 'posted', 'reversed');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.voucher_purpose as enum ('supplier_payment', 'customer_refund', 'unmatched_refund');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.payment_status as enum ('unpaid', 'paid', 'cod_pending', 'cod_collected', 'not_collected');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.refund_status as enum ('none', 'pending_refund', 'refunded');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.gateway as enum ('vnpay', 'momo', 'zalopay', 'vietqr');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.link_status as enum ('active', 'paid', 'expired', 'cancelled');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.txn_source as enum ('webhook', 'query', 'sepay');
exception when duplicate_object then null;
end $$;
do $$ begin
  create type public.txn_status as enum ('pending', 'succeeded', 'failed', 'needs_review');
exception when duplicate_object then null;
end $$;

create table if not exists "sales"."customers" (
  id uuid default gen_random_uuid() not null,
  name text,
  phone text,
  email text,
  address text,
  note text,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id)
);
alter table "sales"."customers" enable row level security;
drop policy if exists company_isolation on "sales"."customers";
create policy company_isolation on "sales"."customers" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "sales"."customer_identities" (
  id uuid default gen_random_uuid() not null,
  customer_id uuid,
  channel_kind public.channel_kind,
  external_user_id text,
  display_name text,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, channel_kind, external_user_id),
  foreign key (customer_id) references "sales"."customers" (id)
);
create index if not exists customer_identities_customer_id_idx on "sales"."customer_identities" (customer_id);
alter table "sales"."customer_identities" enable row level security;
drop policy if exists company_isolation on "sales"."customer_identities";
create policy company_isolation on "sales"."customer_identities" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "sales"."orders" (
  id uuid default gen_random_uuid() not null,
  code text,
  customer_id uuid,
  source public.order_source,
  shop_id uuid,
  external_order_id text,
  conversation_id uuid,
  payment_method public.payment_method,
  status public.fulfillment_status,
  is_short_stock boolean not null default false,
  shipping_address jsonb,
  subtotal numeric(18,2),
  shipping_fee numeric(18,2),
  total numeric(18,2),
  cancel_reason text,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, code),
  unique (company_id, shop_id, external_order_id),
  check (source = 'marketplace' or payment_method is not null),
  check (source <> 'marketplace' or (shop_id is not null and external_order_id is not null)),
  foreign key (customer_id) references "sales"."customers" (id)
);
create index if not exists orders_customer_id_idx on "sales"."orders" (customer_id);
create index if not exists orders_shop_id_idx on "sales"."orders" (shop_id);
create index if not exists orders_conversation_id_idx on "sales"."orders" (conversation_id);
alter table "sales"."orders" enable row level security;
drop policy if exists company_isolation on "sales"."orders";
create policy company_isolation on "sales"."orders" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "sales"."order_lines" (
  id uuid default gen_random_uuid() not null,
  order_id uuid,
  variant_id uuid,
  sku text,
  product_name text,
  quantity integer,
  unit_price numeric(18,2),
  line_total numeric(18,2),
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  check (quantity > 0),
  check (unit_price >= 0),
  foreign key (order_id) references "sales"."orders" (id)
);
create index if not exists order_lines_order_id_idx on "sales"."order_lines" (order_id);
create index if not exists order_lines_variant_id_idx on "sales"."order_lines" (variant_id);
alter table "sales"."order_lines" enable row level security;
drop policy if exists company_isolation on "sales"."order_lines";
create policy company_isolation on "sales"."order_lines" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "fulfillment"."order_status_history" (
  id bigint generated always as identity not null,
  order_id uuid,
  from_status public.fulfillment_status,
  to_status public.fulfillment_status,
  actor_id uuid,
  source public.change_source,
  reason text,
  at timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  primary key (id)
);
create index if not exists order_status_history_order_id_idx on "fulfillment"."order_status_history" (order_id);
create index if not exists order_status_history_actor_id_idx on "fulfillment"."order_status_history" (actor_id);
alter table "fulfillment"."order_status_history" enable row level security;
drop policy if exists company_isolation on "fulfillment"."order_status_history";
create policy company_isolation on "fulfillment"."order_status_history" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "fulfillment"."pick_batches" (
  id uuid default gen_random_uuid() not null,
  code text,
  status public.batch_status,
  created_by uuid,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, code)
);
create index if not exists pick_batches_created_by_idx on "fulfillment"."pick_batches" (created_by);
alter table "fulfillment"."pick_batches" enable row level security;
drop policy if exists company_isolation on "fulfillment"."pick_batches";
create policy company_isolation on "fulfillment"."pick_batches" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "fulfillment"."pick_batch_orders" (
  order_id uuid not null,
  batch_id uuid,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (order_id),
  foreign key (batch_id) references "fulfillment"."pick_batches" (id)
);
create index if not exists pick_batch_orders_batch_id_idx on "fulfillment"."pick_batch_orders" (batch_id);
alter table "fulfillment"."pick_batch_orders" enable row level security;
drop policy if exists company_isolation on "fulfillment"."pick_batch_orders";
create policy company_isolation on "fulfillment"."pick_batch_orders" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "inventory"."stock_receipts" (
  id uuid default gen_random_uuid() not null,
  number text,
  kind public.receipt_kind,
  purchase_order_id uuid,
  order_id uuid,
  status public.doc_status,
  note text,
  created_by uuid,
  posted_by uuid,
  posted_at timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, number),
  check ((kind = 'purchase') = (purchase_order_id is not null)),
  check ((kind = 'delivery_return') = (order_id is not null))
);
create index if not exists stock_receipts_purchase_order_id_idx on "inventory"."stock_receipts" (purchase_order_id);
create index if not exists stock_receipts_order_id_idx on "inventory"."stock_receipts" (order_id);
create index if not exists stock_receipts_created_by_idx on "inventory"."stock_receipts" (created_by);
create index if not exists stock_receipts_posted_by_idx on "inventory"."stock_receipts" (posted_by);
create unique index if not exists stock_receipts_one_return_per_order on "inventory"."stock_receipts" (order_id) where kind = 'delivery_return' and status <> 'cancelled';
alter table "inventory"."stock_receipts" enable row level security;
drop policy if exists company_isolation on "inventory"."stock_receipts";
create policy company_isolation on "inventory"."stock_receipts" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "inventory"."stock_receipt_lines" (
  id uuid default gen_random_uuid() not null,
  receipt_id uuid,
  variant_id uuid,
  quantity integer,
  unit_cost numeric(18,2),
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  check (quantity > 0),
  foreign key (receipt_id) references "inventory"."stock_receipts" (id)
);
create index if not exists stock_receipt_lines_receipt_id_idx on "inventory"."stock_receipt_lines" (receipt_id);
create index if not exists stock_receipt_lines_variant_id_idx on "inventory"."stock_receipt_lines" (variant_id);
alter table "inventory"."stock_receipt_lines" enable row level security;
drop policy if exists company_isolation on "inventory"."stock_receipt_lines";
create policy company_isolation on "inventory"."stock_receipt_lines" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "inventory"."stock_levels" (
  variant_id uuid not null,
  on_hand integer,
  reserved integer,
  avg_cost numeric(18,2),
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (variant_id),
  check (on_hand >= 0),
  check (reserved >= 0),
  check (reserved <= on_hand)
);
alter table "inventory"."stock_levels" enable row level security;
drop policy if exists company_isolation on "inventory"."stock_levels";
create policy company_isolation on "inventory"."stock_levels" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "inventory"."stock_issues" (
  id uuid default gen_random_uuid() not null,
  number text,
  kind public.issue_kind,
  order_id uuid,
  status public.doc_status,
  note text,
  created_by uuid,
  posted_by uuid,
  posted_at timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, number),
  check ((kind = 'order') = (order_id is not null))
);
create index if not exists stock_issues_order_id_idx on "inventory"."stock_issues" (order_id);
create index if not exists stock_issues_created_by_idx on "inventory"."stock_issues" (created_by);
create index if not exists stock_issues_posted_by_idx on "inventory"."stock_issues" (posted_by);
create unique index if not exists stock_issues_one_per_order on "inventory"."stock_issues" (order_id) where status <> 'cancelled';
alter table "inventory"."stock_issues" enable row level security;
drop policy if exists company_isolation on "inventory"."stock_issues";
create policy company_isolation on "inventory"."stock_issues" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "inventory"."stock_issue_lines" (
  id uuid default gen_random_uuid() not null,
  issue_id uuid,
  variant_id uuid,
  quantity integer,
  unit_cost numeric(18,2),
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  check (quantity > 0),
  foreign key (issue_id) references "inventory"."stock_issues" (id)
);
create index if not exists stock_issue_lines_issue_id_idx on "inventory"."stock_issue_lines" (issue_id);
create index if not exists stock_issue_lines_variant_id_idx on "inventory"."stock_issue_lines" (variant_id);
alter table "inventory"."stock_issue_lines" enable row level security;
drop policy if exists company_isolation on "inventory"."stock_issue_lines";
create policy company_isolation on "inventory"."stock_issue_lines" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "inventory"."stock_moves" (
  id bigint generated always as identity not null,
  variant_id uuid,
  qty_change integer,
  on_hand_after integer,
  receipt_line_id uuid,
  issue_line_id uuid,
  unit_cost numeric(18,2),
  done_at timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  primary key (id),
  check (qty_change <> 0),
  check (on_hand_after >= 0),
  check (num_nonnulls(receipt_line_id, issue_line_id) = 1),
  foreign key (receipt_line_id) references "inventory"."stock_receipt_lines" (id),
  foreign key (issue_line_id) references "inventory"."stock_issue_lines" (id)
);
create index if not exists stock_moves_variant_id_idx on "inventory"."stock_moves" (variant_id);
create index if not exists stock_moves_receipt_line_id_idx on "inventory"."stock_moves" (receipt_line_id);
create index if not exists stock_moves_issue_line_id_idx on "inventory"."stock_moves" (issue_line_id);
alter table "inventory"."stock_moves" enable row level security;
drop policy if exists company_isolation on "inventory"."stock_moves";
create policy company_isolation on "inventory"."stock_moves" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "inventory"."reservations" (
  id uuid default gen_random_uuid() not null,
  order_id uuid,
  variant_id uuid,
  quantity integer,
  status public.reservation_status,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, order_id, variant_id),
  check (quantity > 0)
);
create index if not exists reservations_order_id_idx on "inventory"."reservations" (order_id);
create index if not exists reservations_variant_id_idx on "inventory"."reservations" (variant_id);
alter table "inventory"."reservations" enable row level security;
drop policy if exists company_isolation on "inventory"."reservations";
create policy company_isolation on "inventory"."reservations" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "inventory"."reorder_rules" (
  id uuid default gen_random_uuid() not null,
  variant_id uuid,
  min_qty integer,
  alert_active boolean not null default false,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (variant_id),
  check (min_qty >= 0)
);
create index if not exists reorder_rules_variant_id_idx on "inventory"."reorder_rules" (variant_id);
alter table "inventory"."reorder_rules" enable row level security;
drop policy if exists company_isolation on "inventory"."reorder_rules";
create policy company_isolation on "inventory"."reorder_rules" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "platform"."companies" (
  id uuid default gen_random_uuid() not null,
  name text,
  tax_code text,
  status public.company_status,
  lock_reason text,
  locked_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (id)
);

create table if not exists "platform"."company_modules" (
  company_id uuid not null,
  module_code public.module_code not null,
  enabled boolean not null default false,
  enabled_by uuid,
  ai_consent_at timestamptz,
  ai_consent_by uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (company_id, module_code),
  foreign key (company_id) references "platform"."companies" (id)
);
create index if not exists company_modules_company_id_idx on "platform"."company_modules" (company_id);
create index if not exists company_modules_enabled_by_idx on "platform"."company_modules" (enabled_by);
create index if not exists company_modules_ai_consent_by_idx on "platform"."company_modules" (ai_consent_by);
alter table "platform"."company_modules" enable row level security;
drop policy if exists company_isolation on "platform"."company_modules";
create policy company_isolation on "platform"."company_modules" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "platform"."outbox_messages" (
  id bigint generated always as identity not null,
  company_id uuid,
  topic text,
  key text,
  payload jsonb,
  created_at timestamptz,
  published_at timestamptz,
  primary key (id)
);
alter table "platform"."outbox_messages" enable row level security;
drop policy if exists company_isolation on "platform"."outbox_messages";
create policy company_isolation on "platform"."outbox_messages" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "platform"."processed_events" (
  consumer text not null,
  event_id uuid not null,
  processed_at timestamptz,
  created_at timestamptz not null default now(),
  primary key (consumer, event_id)
);

create table if not exists "staff"."accounts" (
  id uuid default gen_random_uuid() not null,
  email text,
  full_name text,
  password_hash text,
  must_change_password boolean not null default false,
  google_sub text,
  is_platform_admin boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (id),
  unique (email),
  unique (google_sub)
);

create table if not exists "staff"."memberships" (
  id uuid default gen_random_uuid() not null,
  company_id uuid not null,
  account_id uuid,
  status public.membership_status,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  foreign key (account_id) references "staff"."accounts" (id)
);
create index if not exists memberships_company_id_idx on "staff"."memberships" (company_id);
create index if not exists memberships_account_id_idx on "staff"."memberships" (account_id);
alter table "staff"."memberships" enable row level security;
drop policy if exists company_isolation on "staff"."memberships";
create policy company_isolation on "staff"."memberships" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "access"."roles" (
  id uuid default gen_random_uuid() not null,
  company_id uuid,
  name text,
  kind public.role_kind,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id)
);
create index if not exists roles_company_id_idx on "access"."roles" (company_id);
alter table "access"."roles" enable row level security;
drop policy if exists company_isolation on "access"."roles";
create policy company_isolation on "access"."roles" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "access"."member_roles" (
  membership_id uuid not null,
  role_id uuid not null,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (membership_id, role_id),
  foreign key (role_id) references "access"."roles" (id)
);
create index if not exists member_roles_membership_id_idx on "access"."member_roles" (membership_id);
create index if not exists member_roles_role_id_idx on "access"."member_roles" (role_id);
alter table "access"."member_roles" enable row level security;
drop policy if exists company_isolation on "access"."member_roles";
create policy company_isolation on "access"."member_roles" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "access"."permissions" (
  code text not null,
  module_code public.module_code,
  description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (code)
);

create table if not exists "access"."role_permissions" (
  role_id uuid not null,
  permission_code text not null,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (role_id, permission_code),
  foreign key (role_id) references "access"."roles" (id),
  foreign key (permission_code) references "access"."permissions" (code)
);
create index if not exists role_permissions_role_id_idx on "access"."role_permissions" (role_id);
create index if not exists role_permissions_permission_code_idx on "access"."role_permissions" (permission_code);
alter table "access"."role_permissions" enable row level security;
drop policy if exists company_isolation on "access"."role_permissions";
create policy company_isolation on "access"."role_permissions" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "identity"."refresh_tokens" (
  id uuid default gen_random_uuid() not null,
  account_id uuid,
  company_id uuid not null,
  token_hash text,
  expires_at timestamptz,
  revoked_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, token_hash)
);
create index if not exists refresh_tokens_account_id_idx on "identity"."refresh_tokens" (account_id);
create index if not exists refresh_tokens_company_id_idx on "identity"."refresh_tokens" (company_id);
alter table "identity"."refresh_tokens" enable row level security;
drop policy if exists company_isolation on "identity"."refresh_tokens";
create policy company_isolation on "identity"."refresh_tokens" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "audit"."audit_logs" (
  id bigint generated always as identity not null,
  company_id uuid,
  actor_id uuid,
  action public.audit_action,
  entity_type text,
  entity_id uuid,
  before jsonb,
  after jsonb,
  created_at timestamptz,
  primary key (id)
);
create index if not exists audit_logs_company_id_idx on "audit"."audit_logs" (company_id);
create index if not exists audit_logs_actor_id_idx on "audit"."audit_logs" (actor_id);
alter table "audit"."audit_logs" enable row level security;
drop policy if exists company_isolation on "audit"."audit_logs";
create policy company_isolation on "audit"."audit_logs" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "files"."files" (
  id uuid default gen_random_uuid() not null,
  company_id uuid not null,
  storage_key text,
  file_name text,
  content_type text,
  size_bytes bigint,
  uploaded_by uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, storage_key)
);
create index if not exists files_company_id_idx on "files"."files" (company_id);
create index if not exists files_uploaded_by_idx on "files"."files" (uploaded_by);
alter table "files"."files" enable row level security;
drop policy if exists company_isolation on "files"."files";
create policy company_isolation on "files"."files" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "catalog"."categories" (
  id uuid default gen_random_uuid() not null,
  name text,
  sku_pattern text,
  sku_next_seq integer,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, name)
);
alter table "catalog"."categories" enable row level security;
drop policy if exists company_isolation on "catalog"."categories";
create policy company_isolation on "catalog"."categories" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "catalog"."products" (
  id uuid default gen_random_uuid() not null,
  category_id uuid,
  name text,
  description text,
  archived_at timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  foreign key (category_id) references "catalog"."categories" (id)
);
create index if not exists products_category_id_idx on "catalog"."products" (category_id);
alter table "catalog"."products" enable row level security;
drop policy if exists company_isolation on "catalog"."products";
create policy company_isolation on "catalog"."products" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "catalog"."product_images" (
  id uuid default gen_random_uuid() not null,
  product_id uuid,
  file_id uuid,
  position integer,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  foreign key (product_id) references "catalog"."products" (id)
);
create index if not exists product_images_product_id_idx on "catalog"."product_images" (product_id);
create index if not exists product_images_file_id_idx on "catalog"."product_images" (file_id);
alter table "catalog"."product_images" enable row level security;
drop policy if exists company_isolation on "catalog"."product_images";
create policy company_isolation on "catalog"."product_images" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "catalog"."product_variants" (
  id uuid default gen_random_uuid() not null,
  product_id uuid,
  sku text,
  archived_at timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, sku),
  foreign key (product_id) references "catalog"."products" (id)
);
create index if not exists product_variants_product_id_idx on "catalog"."product_variants" (product_id);
alter table "catalog"."product_variants" enable row level security;
drop policy if exists company_isolation on "catalog"."product_variants";
create policy company_isolation on "catalog"."product_variants" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "catalog"."attributes" (
  id uuid default gen_random_uuid() not null,
  name text,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, name)
);
alter table "catalog"."attributes" enable row level security;
drop policy if exists company_isolation on "catalog"."attributes";
create policy company_isolation on "catalog"."attributes" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "catalog"."attribute_values" (
  id uuid default gen_random_uuid() not null,
  attribute_id uuid,
  value text,
  code text,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, attribute_id, value),
  unique (company_id, attribute_id, code),
  foreign key (attribute_id) references "catalog"."attributes" (id)
);
create index if not exists attribute_values_attribute_id_idx on "catalog"."attribute_values" (attribute_id);
alter table "catalog"."attribute_values" enable row level security;
drop policy if exists company_isolation on "catalog"."attribute_values";
create policy company_isolation on "catalog"."attribute_values" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "catalog"."variant_attribute_values" (
  variant_id uuid not null,
  attribute_value_id uuid not null,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (variant_id, attribute_value_id),
  foreign key (variant_id) references "catalog"."product_variants" (id),
  foreign key (attribute_value_id) references "catalog"."attribute_values" (id)
);
create index if not exists variant_attribute_values_variant_id_idx on "catalog"."variant_attribute_values" (variant_id);
create index if not exists variant_attribute_values_attribute_value_id_idx on "catalog"."variant_attribute_values" (attribute_value_id);
alter table "catalog"."variant_attribute_values" enable row level security;
drop policy if exists company_isolation on "catalog"."variant_attribute_values";
create policy company_isolation on "catalog"."variant_attribute_values" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "pricing"."pricelists" (
  id uuid default gen_random_uuid() not null,
  name text,
  type public.pricelist_type,
  shop_id uuid,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (shop_id),
  check ((type = 'channel') = (shop_id is not null))
);
create index if not exists pricelists_shop_id_idx on "pricing"."pricelists" (shop_id);
create unique index if not exists pricelists_one_standard_per_company on "pricing"."pricelists" (company_id) where type = 'standard';
alter table "pricing"."pricelists" enable row level security;
drop policy if exists company_isolation on "pricing"."pricelists";
create policy company_isolation on "pricing"."pricelists" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "pricing"."pricelist_items" (
  id uuid default gen_random_uuid() not null,
  pricelist_id uuid,
  variant_id uuid,
  price numeric(18,2),
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, pricelist_id, variant_id),
  check (price >= 0),
  foreign key (pricelist_id) references "pricing"."pricelists" (id)
);
create index if not exists pricelist_items_pricelist_id_idx on "pricing"."pricelist_items" (pricelist_id);
create index if not exists pricelist_items_variant_id_idx on "pricing"."pricelist_items" (variant_id);
alter table "pricing"."pricelist_items" enable row level security;
drop policy if exists company_isolation on "pricing"."pricelist_items";
create policy company_isolation on "pricing"."pricelist_items" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "finance"."sales_invoices" (
  id uuid default gen_random_uuid() not null,
  number text,
  order_id uuid,
  status public.invoice_status,
  issued_at timestamptz,
  total numeric(18,2),
  reversal_of_id uuid,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, number),
  unique (order_id),
  foreign key (reversal_of_id) references "finance"."sales_invoices" (id)
);
create index if not exists sales_invoices_order_id_idx on "finance"."sales_invoices" (order_id);
create index if not exists sales_invoices_reversal_of_id_idx on "finance"."sales_invoices" (reversal_of_id);
alter table "finance"."sales_invoices" enable row level security;
drop policy if exists company_isolation on "finance"."sales_invoices";
create policy company_isolation on "finance"."sales_invoices" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "finance"."sales_invoice_lines" (
  id uuid default gen_random_uuid() not null,
  invoice_id uuid,
  order_line_id uuid,
  variant_id uuid,
  quantity integer,
  unit_price numeric(18,2),
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  foreign key (invoice_id) references "finance"."sales_invoices" (id)
);
create index if not exists sales_invoice_lines_invoice_id_idx on "finance"."sales_invoice_lines" (invoice_id);
create index if not exists sales_invoice_lines_order_line_id_idx on "finance"."sales_invoice_lines" (order_line_id);
create index if not exists sales_invoice_lines_variant_id_idx on "finance"."sales_invoice_lines" (variant_id);
alter table "finance"."sales_invoice_lines" enable row level security;
drop policy if exists company_isolation on "finance"."sales_invoice_lines";
create policy company_isolation on "finance"."sales_invoice_lines" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "finance"."unmatched_receipts" (
  id uuid default gen_random_uuid() not null,
  payment_transaction_id uuid,
  amount numeric(18,2),
  transfer_content text,
  reason public.unmatched_reason,
  status public.unmatched_status,
  assigned_order_id uuid,
  received_at timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id)
);
create index if not exists unmatched_receipts_payment_transaction_id_idx on "finance"."unmatched_receipts" (payment_transaction_id);
create index if not exists unmatched_receipts_assigned_order_id_idx on "finance"."unmatched_receipts" (assigned_order_id);
alter table "finance"."unmatched_receipts" enable row level security;
drop policy if exists company_isolation on "finance"."unmatched_receipts";
create policy company_isolation on "finance"."unmatched_receipts" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "finance"."receipts" (
  id uuid default gen_random_uuid() not null,
  number text,
  order_id uuid,
  source public.receipt_source,
  payment_transaction_id uuid,
  unmatched_receipt_id uuid,
  settlement_line_id uuid,
  amount numeric(18,2),
  status public.voucher_status,
  posted_at timestamptz,
  reversal_of_id uuid,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, number),
  unique (payment_transaction_id),
  unique (settlement_line_id),
  foreign key (unmatched_receipt_id) references "finance"."unmatched_receipts" (id),
  foreign key (reversal_of_id) references "finance"."receipts" (id)
);
create index if not exists receipts_order_id_idx on "finance"."receipts" (order_id);
create index if not exists receipts_payment_transaction_id_idx on "finance"."receipts" (payment_transaction_id);
create index if not exists receipts_unmatched_receipt_id_idx on "finance"."receipts" (unmatched_receipt_id);
create index if not exists receipts_settlement_line_id_idx on "finance"."receipts" (settlement_line_id);
create index if not exists receipts_reversal_of_id_idx on "finance"."receipts" (reversal_of_id);
alter table "finance"."receipts" enable row level security;
drop policy if exists company_isolation on "finance"."receipts";
create policy company_isolation on "finance"."receipts" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "finance"."payment_vouchers" (
  id uuid default gen_random_uuid() not null,
  number text,
  purpose public.voucher_purpose,
  supplier_invoice_id uuid,
  order_id uuid,
  unmatched_receipt_id uuid,
  amount numeric(18,2),
  paid_on date,
  status public.voucher_status,
  reversal_of_id uuid,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, number),
  check (amount > 0),
  check (num_nonnulls(supplier_invoice_id, order_id, unmatched_receipt_id) <= 1),
  foreign key (unmatched_receipt_id) references "finance"."unmatched_receipts" (id),
  foreign key (reversal_of_id) references "finance"."payment_vouchers" (id)
);
create index if not exists payment_vouchers_supplier_invoice_id_idx on "finance"."payment_vouchers" (supplier_invoice_id);
create index if not exists payment_vouchers_order_id_idx on "finance"."payment_vouchers" (order_id);
create index if not exists payment_vouchers_unmatched_receipt_id_idx on "finance"."payment_vouchers" (unmatched_receipt_id);
create index if not exists payment_vouchers_reversal_of_id_idx on "finance"."payment_vouchers" (reversal_of_id);
alter table "finance"."payment_vouchers" enable row level security;
drop policy if exists company_isolation on "finance"."payment_vouchers";
create policy company_isolation on "finance"."payment_vouchers" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "payment"."order_payments" (
  order_id uuid not null,
  status public.payment_status,
  refund_status public.refund_status,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (order_id)
);
alter table "payment"."order_payments" enable row level security;
drop policy if exists company_isolation on "payment"."order_payments";
create policy company_isolation on "payment"."order_payments" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "payment"."gateway_configs" (
  id uuid default gen_random_uuid() not null,
  gateway public.gateway,
  credentials_enc bytea,
  is_configured boolean not null default false,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, gateway)
);
alter table "payment"."gateway_configs" enable row level security;
drop policy if exists company_isolation on "payment"."gateway_configs";
create policy company_isolation on "payment"."gateway_configs" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "payment"."payment_links" (
  id uuid default gen_random_uuid() not null,
  order_id uuid,
  gateway public.gateway,
  payment_code text,
  gateway_order_ref text,
  amount numeric(18,2),
  pay_url text,
  qr_content text,
  expires_at timestamptz,
  status public.link_status,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, payment_code),
  check (amount > 0)
);
create index if not exists payment_links_order_id_idx on "payment"."payment_links" (order_id);
create unique index if not exists payment_links_one_active_per_order on "payment"."payment_links" (order_id) where status = 'active';
alter table "payment"."payment_links" enable row level security;
drop policy if exists company_isolation on "payment"."payment_links";
create policy company_isolation on "payment"."payment_links" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "payment"."payment_transactions" (
  id uuid default gen_random_uuid() not null,
  payment_link_id uuid,
  order_id uuid,
  gateway public.gateway,
  gateway_txn_id text,
  amount numeric(18,2),
  source public.txn_source,
  status public.txn_status,
  raw_payload jsonb,
  occurred_at timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  primary key (id),
  unique (company_id, gateway_txn_id),
  foreign key (payment_link_id) references "payment"."payment_links" (id)
);
create index if not exists payment_transactions_payment_link_id_idx on "payment"."payment_transactions" (payment_link_id);
create index if not exists payment_transactions_order_id_idx on "payment"."payment_transactions" (order_id);
alter table "payment"."payment_transactions" enable row level security;
drop policy if exists company_isolation on "payment"."payment_transactions";
create policy company_isolation on "payment"."payment_transactions" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);

create table if not exists "payment"."webhook_events" (
  id bigint generated always as identity not null,
  gateway public.gateway,
  event_key text,
  payload jsonb,
  received_at timestamptz,
  processed_at timestamptz,
  company_id uuid not null,
  created_at timestamptz not null default now(),
  primary key (id),
  unique (company_id, event_key)
);
alter table "payment"."webhook_events" enable row level security;
drop policy if exists company_isolation on "payment"."webhook_events";
create policy company_isolation on "payment"."webhook_events" using (company_id = nullif(current_setting('app.company_id', true), '')::uuid);
