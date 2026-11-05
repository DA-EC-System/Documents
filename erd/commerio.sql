-- Commerio: tạo nhanh 82 bảng của 6 schema để xem dữ liệu. Sinh từ drizzle snapshot 0015_snapshot.json bằng report/assets/erd/build_sql.mjs.
-- Không có RLS, quyền, seed. Không chạy lên database của backend hay staging.
CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS btree_gist;
CREATE SCHEMA IF NOT EXISTS core;
CREATE SCHEMA IF NOT EXISTS product;
CREATE SCHEMA IF NOT EXISTS "order";
CREATE SCHEMA IF NOT EXISTS finance;
CREATE SCHEMA IF NOT EXISTS channel;
CREATE SCHEMA IF NOT EXISTS insight;

CREATE TYPE channel.hidden_by AS ENUM ('platform', 'zero_stock');
CREATE TYPE channel.listing_mode AS ENUM ('mapped', 'unmanaged');
CREATE TYPE channel.listing_status AS ENUM ('pushing', 'push_failed', 'under_review', 'rejected', 'live', 'hidden', 'platform_hold', 'delisted');
CREATE TYPE channel.marketplace AS ENUM ('lazada', 'shopee', 'tiktok', 'mock');
CREATE TYPE channel.price_calc_status AS ENUM ('pending_confirm', 'confirmed', 'pushed', 'superseded');
CREATE TYPE channel.shop_status AS ENUM ('connecting', 'active', 'needs_reauth', 'disconnected');
CREATE TYPE channel.sync_state AS ENUM ('synced', 'pending', 'error');
CREATE TYPE channel.message_kind AS ENUM ('messenger', 'email', 'zalo_oa', 'tiktok_chat', 'shopee_chat');
CREATE TYPE channel.msg_direction AS ENUM ('inbound', 'outbound');
CREATE TYPE channel.send_status AS ENUM ('pending', 'sent', 'failed');
CREATE TYPE core.role_kind AS ENUM ('builtin', 'custom');
CREATE TYPE core.audit_action AS ENUM ('create', 'update', 'delete');
CREATE TYPE core.company_status AS ENUM ('active', 'locked');
CREATE TYPE core.module_code AS ENUM ('platform', 'identity', 'catalog', 'pricing', 'inventory', 'sales', 'fulfillment', 'finance', 'payment', 'notification', 'purchasing', 'channel', 'inbox', 'assistant', 'report');
CREATE TYPE core.transition_source AS ENUM ('user', 'marketplace', 'system');
CREATE TYPE core.invitation_status AS ENUM ('open', 'claimed', 'pending', 'approved', 'rejected');
CREATE TYPE core.membership_status AS ENUM ('active', 'suspended');
CREATE TYPE finance.settlement_batch_status AS ENUM ('running', 'done', 'failed');
CREATE TYPE finance.config_kind AS ENUM ('fee', 'tax_regime', 'tax_rules', 'mismatch_threshold', 'min_margin');
CREATE TYPE finance.config_status AS ENUM ('draft', 'pending_approval', 'rejected', 'scheduled', 'active', 'expired', 'cancelled');
CREATE TYPE finance.discrepancy_reason AS ENUM ('order_not_found', 'revenue_mismatch', 'formula_mismatch');
CREATE TYPE finance.invoice_status AS ENUM ('posted', 'reversed');
CREATE TYPE finance.ledger_kind AS ENUM ('revenue', 'platform_subsidy', 'shipping_income', 'shipping_cost', 'fee_fixed', 'fee_transaction', 'fee_service', 'fee_optional', 'withholding_tax', 'customer_refund', 'return_fee', 'lost_compensation', 'penalty', 'cogs', 'cogs_reversal', 'ads', 'opex', 'supplier_payment', 'supplier_refund', 'cod_collected', 'adjustment', 'withdrawal');
CREATE TYPE finance.match_status AS ENUM ('matched', 'discrepancy', 'refund_tagged');
CREATE TYPE finance.receipt_source AS ENUM ('gateway', 'cod', 'settlement', 'unmatched_assignment');
CREATE TYPE finance.settlement_line_kind AS ENUM ('order', 'adjustment', 'reserve');
CREATE TYPE finance.settlement_source AS ENUM ('api', 'file');
CREATE TYPE finance.settlement_state AS ENUM ('none', 'pending', 'settled', 'mismatch', 'resolved');
CREATE TYPE finance.unmatched_reason AS ENUM ('no_payment_code', 'amount_mismatch', 'order_cancelled');
CREATE TYPE finance.unmatched_status AS ENUM ('open', 'assigned', 'refunded');
CREATE TYPE finance.voucher_purpose AS ENUM ('supplier_payment', 'customer_refund', 'unmatched_refund');
CREATE TYPE finance.voucher_status AS ENUM ('draft', 'posted', 'reversed');
CREATE TYPE finance.gateway AS ENUM ('vnpay', 'momo', 'zalopay', 'vietqr');
CREATE TYPE finance.link_status AS ENUM ('active', 'paid', 'expired', 'cancelled');
CREATE TYPE finance.payment_status AS ENUM ('unpaid', 'paid', 'cod_pending', 'cod_collected', 'not_collected');
CREATE TYPE finance.refund_status AS ENUM ('none', 'pending_refund', 'refunded');
CREATE TYPE finance.txn_source AS ENUM ('webhook', 'query', 'sepay');
CREATE TYPE finance.txn_status AS ENUM ('pending', 'succeeded', 'failed', 'needs_review');
CREATE TYPE insight.doc_processing AS ENUM ('processing', 'ready', 'failed');
CREATE TYPE insight.order_source AS ENUM ('marketplace', 'inbox', 'manual');
CREATE TYPE "order".open_purpose AS ENUM ('cancel', 'edit', 'resplit');
CREATE TYPE "order".package_status AS ENUM ('backordered', 'reserved', 'packed', 'awaiting_pickup', 'self_delivering', 'in_transit', 'delivered', 'delivery_failed', 'returning', 'returned', 'lost', 'cancelled');
CREATE TYPE "order".unmatched_parcel_status AS ENUM ('open', 'attached', 'dismissed');
CREATE TYPE "order".channel_kind AS ENUM ('tiktok', 'shopee', 'lazada', 'mock', 'messenger', 'email', 'zalo_oa');
CREATE TYPE "order".order_outcome AS ENUM ('full', 'partial', 'none');
CREATE TYPE "order".order_source AS ENUM ('marketplace', 'inbox', 'manual');
CREATE TYPE "order".order_status AS ENUM ('unpaid', 'processing', 'completed', 'cancelled');
CREATE TYPE "order".payment_method AS ENUM ('prepaid', 'cod');
CREATE TYPE "order".return_close_result AS ENUM ('inspected', 'no_show', 'buyer_cancelled');
CREATE TYPE "order".return_status AS ENUM ('requested', 'rejected', 'refund_only', 'awaiting_return', 'received', 'closed');
CREATE TYPE product.business_status AS ENUM ('selling', 'paused', 'discontinued', 'archived');
CREATE TYPE product.reject_decision AS ENUM ('restock', 'supplier_return');
CREATE TYPE product.stock_bucket AS ENUM ('on_hand', 'quarantine');
CREATE TYPE product.stock_document_kind AS ENUM ('stocktake', 'write_off', 'to_quarantine', 'return_inspection', 'shipment', 'shipment_reversal');
CREATE TYPE product.stock_document_status AS ENUM ('draft', 'pending', 'posted', 'rejected', 'cancelled');
CREATE TYPE product.stock_source_type AS ENUM ('goods_receipt', 'stock_document', 'supplier_return');
CREATE TYPE product.cancel_decision AS ENUM ('restock', 'write_off');
CREATE TYPE product.delivery_mode AS ENUM ('driver_waiting', 'driver_left');
CREATE TYPE product.goods_receipt_status AS ENUM ('counting', 'matched', 'short', 'resolved', 'cancelled');
CREATE TYPE product.purchase_request_source AS ENUM ('manual', 'reorder', 'replacement');
CREATE TYPE product.purchase_request_status AS ENUM ('draft', 'pending_approval', 'changes_requested', 'rejected', 'approved', 'ordered', 'partially_received', 'received', 'closed_short', 'cancelled');
CREATE TYPE product.short_resolution AS ENUM ('follow_up', 'close_short', 'supplier_wrong');
CREATE TYPE product.supplier_return_source AS ENUM ('receipt_defect', 'quarantine', 'customer_return', 'write_off_rejected', 'manual');
CREATE TYPE product.supplier_return_status AS ENUM ('draft', 'pending_approval', 'sent', 'refunded', 'replaced', 'returned_to_us', 'cancelled');

CREATE TABLE channel.api_usage (
  platform "channel"."marketplace",
  day date,
  calls integer NOT NULL,
  PRIMARY KEY (platform, day)
);
CREATE TABLE channel.category_maps (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  platform "channel"."marketplace" NOT NULL,
  category_id uuid NOT NULL,
  external_category_id text NOT NULL,
  attributes jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT category_maps_company_id_platform_category_id_unique UNIQUE (company_id, platform, category_id)
);
CREATE TABLE channel.listings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  shop_id uuid NOT NULL,
  mode "channel"."listing_mode" NOT NULL DEFAULT 'mapped',
  variant_id uuid,
  external_product_id text,
  external_sku_id text,
  seller_sku text,
  status "channel"."listing_status" NOT NULL DEFAULT 'pushing',
  reject_reason text,
  push_error text,
  push_attempts integer NOT NULL DEFAULT 0,
  push_started_at timestamp with time zone,
  hidden_by "channel"."hidden_by",
  stock_sync "channel"."sync_state" NOT NULL DEFAULT 'pending',
  price_sync "channel"."sync_state" NOT NULL DEFAULT 'pending',
  platform_stock integer,
  stock_sync_error jsonb,
  price_sync_error jsonb,
  last_pushed_at timestamp with time zone,
  external_image_urls text[],
  listed_price numeric(18, 2),
  manual_price numeric(18, 2),
  price_calc_id uuid,
  delisted_by_disconnect boolean NOT NULL DEFAULT false,
  approved_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT listings_mode CHECK (("channel"."listings"."mode" = 'mapped') = ("channel"."listings"."variant_id" is not null)),
  CONSTRAINT listings_unmanaged_approved CHECK ("channel"."listings"."mode" = 'mapped' or "channel"."listings"."approved_by" is not null),
  CONSTRAINT listings_hidden_by CHECK ("channel"."listings"."hidden_by" is null or "channel"."listings"."status" in ('hidden', 'live')),
  CONSTRAINT listings_reject_reason CHECK ("channel"."listings"."status" <> 'rejected' or "channel"."listings"."reject_reason" is not null),
  CONSTRAINT listings_push_attempts CHECK ("channel"."listings"."push_attempts" >= 0),
  CONSTRAINT listings_prices CHECK ("channel"."listings"."listed_price" >= 0 and "channel"."listings"."manual_price" >= 0)
);
CREATE UNIQUE INDEX listings_shop_variant_uq ON channel.listings (shop_id, variant_id) WHERE "channel"."listings"."variant_id" is not null;
CREATE UNIQUE INDEX listings_shop_external_sku_uq ON channel.listings (shop_id, external_sku_id) WHERE "channel"."listings"."external_sku_id" is not null;
CREATE TABLE channel.price_calculations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  shop_id uuid NOT NULL,
  variant_id uuid NOT NULL,
  fee_version_id uuid,
  tax_version_id uuid,
  cost numeric(18, 2) NOT NULL,
  target_net numeric(18, 2) NOT NULL,
  raw_price numeric(18, 2) NOT NULL,
  rounded_price numeric(18, 2) NOT NULL,
  net_received numeric(18, 2) NOT NULL,
  margin_pct numeric(7, 2) NOT NULL,
  below_floor boolean NOT NULL,
  status "channel"."price_calc_status" NOT NULL DEFAULT 'pending_confirm',
  confirmed_by uuid,
  confirmed_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT price_calculations_floor CHECK (not "channel"."price_calculations"."below_floor" or "channel"."price_calculations"."status" in ('pending_confirm', 'superseded')),
  CONSTRAINT price_calculations_confirmed CHECK ("channel"."price_calculations"."status" not in ('confirmed', 'pushed') or "channel"."price_calculations"."confirmed_by" is not null)
);
CREATE TABLE channel.raw_orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  shop_id uuid NOT NULL,
  order_id uuid,
  external_order_id text NOT NULL,
  external_status text,
  payload jsonb NOT NULL,
  external_update_time timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT raw_orders_shop_id_external_order_id_unique UNIQUE (shop_id, external_order_id)
);
CREATE TABLE channel.shops (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  platform "channel"."marketplace" NOT NULL,
  external_shop_id text NOT NULL,
  shop_name text NOT NULL,
  region text,
  access_token_enc bytea,
  refresh_token_enc bytea,
  access_expires_at timestamp with time zone,
  refresh_expires_at timestamp with time zone,
  status "channel"."shop_status" NOT NULL DEFAULT 'connecting',
  order_cutoff_at timestamp with time zone,
  last_order_sync_at timestamp with time zone,
  settlement_cursor timestamp with time zone,
  last_error text,
  disconnected_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT shops_company_id_platform_external_shop_id_unique UNIQUE (company_id, platform, external_shop_id),
  CONSTRAINT shops_active_cutoff CHECK ("channel"."shops"."status" <> 'active' or "channel"."shops"."order_cutoff_at" is not null)
);
CREATE UNIQUE INDEX shops_platform_external_live_uq ON channel.shops (platform, external_shop_id) WHERE "channel"."shops"."status" <> 'disconnected';
CREATE TABLE channel.webhook_events (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  company_id uuid NOT NULL,
  platform "channel"."marketplace" NOT NULL,
  notification_id text NOT NULL,
  event_type text NOT NULL,
  payload jsonb NOT NULL,
  received_at timestamp with time zone NOT NULL DEFAULT now(),
  processed_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT webhook_events_company_id_platform_notification_id_unique UNIQUE (company_id, platform, notification_id)
);
CREATE TABLE channel.conversation_notes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  author_id uuid NOT NULL,
  body text NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1
);
CREATE TABLE channel.conversation_tags (
  conversation_id uuid,
  tag_id uuid,
  company_id uuid NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  PRIMARY KEY (conversation_id, tag_id)
);
CREATE TABLE channel.conversations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  message_channel_id uuid NOT NULL,
  customer_identity_id uuid,
  assignee_id uuid,
  external_conversation_id text,
  last_message_at timestamp with time zone,
  unread_count integer NOT NULL DEFAULT 0,
  reply_window_expires_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1
);
CREATE TABLE channel.message_channels (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  kind "channel"."message_kind" NOT NULL,
  external_account_id text NOT NULL,
  display_name text NOT NULL,
  shop_id uuid,
  access_token_enc bytea,
  status text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT message_channels_company_id_kind_external_account_id_unique UNIQUE (company_id, kind, external_account_id)
);
CREATE TABLE channel.messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  external_message_id text,
  direction "channel"."msg_direction" NOT NULL,
  type text NOT NULL,
  content jsonb NOT NULL,
  sender_id uuid,
  send_status "channel"."send_status",
  sent_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT messages_company_id_external_message_id_unique UNIQUE (company_id, external_message_id)
);
CREATE TABLE channel.tags (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  name text NOT NULL,
  color text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT tags_company_id_name_unique UNIQUE (company_id, name)
);
CREATE TABLE core.member_roles (
  membership_id uuid,
  role_id uuid,
  company_id uuid NOT NULL,
  PRIMARY KEY (membership_id, role_id)
);
CREATE TABLE core.permissions (
  code text PRIMARY KEY,
  module_code text NOT NULL,
  description text NOT NULL
);
CREATE TABLE core.role_permissions (
  role_id uuid,
  permission_code text,
  PRIMARY KEY (role_id, permission_code)
);
CREATE TABLE core.roles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid,
  name text NOT NULL,
  kind "core"."role_kind" NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT roles_company_id_name_unique UNIQUE NULLS NOT DISTINCT (company_id, name),
  CONSTRAINT roles_kind_company_check CHECK (("core"."roles"."kind" = 'builtin') = ("core"."roles"."company_id" is null))
);
CREATE TABLE core.audit_logs (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  company_id uuid,
  actor_id uuid,
  action "core"."audit_action" NOT NULL,
  entity_type text NOT NULL,
  entity_id uuid,
  before jsonb,
  after jsonb,
  created_at timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE core.attachments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  file_id uuid NOT NULL,
  entity_type text NOT NULL,
  entity_id uuid NOT NULL,
  purpose text,
  created_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1
);
CREATE TABLE core.files (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  storage_key text NOT NULL,
  file_name text NOT NULL,
  content_type text NOT NULL,
  size_bytes bigint NOT NULL,
  uploaded_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT files_storage_key_unique UNIQUE (storage_key)
);
CREATE TABLE core.refresh_tokens (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  account_id uuid NOT NULL,
  company_id uuid,
  token_hash text NOT NULL,
  expires_at timestamp with time zone NOT NULL,
  revoked_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT refresh_tokens_token_hash_unique UNIQUE (token_hash)
);
CREATE TABLE core.companies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  tax_code text NOT NULL,
  status "core"."company_status" NOT NULL DEFAULT 'active',
  lock_reason text,
  locked_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1
);
CREATE TABLE core.company_modules (
  company_id uuid,
  module_code "core"."module_code",
  enabled boolean NOT NULL DEFAULT true,
  enabled_by uuid,
  ai_consent_at timestamp with time zone,
  ai_consent_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  PRIMARY KEY (company_id, module_code)
);
CREATE TABLE core.outbox_messages (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  event_id uuid NOT NULL,
  company_id uuid,
  type text NOT NULL,
  topic text NOT NULL,
  key text NOT NULL,
  payload jsonb NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  published_at timestamp with time zone,
  CONSTRAINT outbox_messages_event_id_unique UNIQUE (event_id)
);
CREATE TABLE core.processed_events (
  consumer text,
  event_id uuid,
  processed_at timestamp with time zone NOT NULL DEFAULT now(),
  PRIMARY KEY (consumer, event_id)
);
CREATE TABLE core.state_transitions (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  company_id uuid NOT NULL,
  entity_type text NOT NULL,
  entity_id uuid NOT NULL,
  from_state text,
  to_state text NOT NULL,
  action text NOT NULL,
  actor_id uuid,
  source "core"."transition_source" NOT NULL,
  reason text,
  self_approved boolean NOT NULL DEFAULT false,
  at timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE core.accounts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text NOT NULL,
  full_name text NOT NULL,
  password_hash text,
  must_change_password boolean NOT NULL DEFAULT false,
  google_sub text,
  is_platform_admin boolean NOT NULL DEFAULT false,
  password_changed_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT accounts_email_unique UNIQUE (email),
  CONSTRAINT accounts_google_sub_unique UNIQUE (google_sub)
);
CREATE TABLE core.invitations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  role_ids uuid[] NOT NULL,
  created_by uuid NOT NULL,
  expires_at timestamp with time zone NOT NULL,
  status "core"."invitation_status" NOT NULL DEFAULT 'open',
  email text,
  full_name text,
  account_id uuid,
  password_hash text,
  otp_hash text,
  otp_expires_at timestamp with time zone,
  otp_attempts integer NOT NULL DEFAULT 0,
  otp_send_count integer NOT NULL DEFAULT 0,
  otp_requested_at timestamp with time zone,
  submitted_at timestamp with time zone,
  decided_by uuid,
  decided_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT invitations_role_ids_nonempty CHECK (cardinality("core"."invitations"."role_ids") >= 1),
  CONSTRAINT invitations_identity_present CHECK ("core"."invitations"."status" = 'open' or ("core"."invitations"."email" is not null and "core"."invitations"."full_name" is not null)),
  CONSTRAINT invitations_pending_shape CHECK ("core"."invitations"."status" <> 'pending' or ("core"."invitations"."submitted_at" is not null and (("core"."invitations"."password_hash" is not null)::int + ("core"."invitations"."account_id" is not null)::int) = 1)),
  CONSTRAINT invitations_approved_shape CHECK ("core"."invitations"."status" <> 'approved' or ("core"."invitations"."account_id" is not null and "core"."invitations"."decided_by" is not null and "core"."invitations"."decided_at" is not null)),
  CONSTRAINT invitations_rejected_shape CHECK ("core"."invitations"."status" <> 'rejected' or ("core"."invitations"."decided_by" is not null and "core"."invitations"."decided_at" is not null)),
  CONSTRAINT invitations_otp_counters_range CHECK ("core"."invitations"."otp_attempts" between 0 and 5 and "core"."invitations"."otp_send_count" between 0 and 5),
  CONSTRAINT invitations_decided_clean CHECK ("core"."invitations"."status" not in ('approved', 'rejected') or ("core"."invitations"."password_hash" is null and "core"."invitations"."otp_hash" is null))
);
CREATE UNIQUE INDEX invitations_one_pending_per_email ON core.invitations (company_id, email) WHERE "core"."invitations"."status" = 'pending';
CREATE TABLE core.memberships (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  account_id uuid NOT NULL,
  status "core"."membership_status" NOT NULL DEFAULT 'active',
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT memberships_company_id_account_id_unique UNIQUE (company_id, account_id)
);
CREATE TABLE finance.bank_matches (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  entry_id uuid NOT NULL,
  bank_ref text NOT NULL,
  matched_by uuid NOT NULL,
  matched_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT bank_matches_entry_uq UNIQUE (entry_id),
  CONSTRAINT bank_matches_ref CHECK (length(trim("finance"."bank_matches"."bank_ref")) > 0)
);
CREATE TABLE finance.config_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  kind "finance"."config_kind" NOT NULL,
  shop_id uuid,
  status "finance"."config_status" NOT NULL DEFAULT 'draft',
  payload jsonb NOT NULL,
  effective_from date,
  effective_to date,
  supersedes_id uuid,
  is_correction boolean NOT NULL DEFAULT false,
  retroactive_from date,
  dry_run_result jsonb,
  status_reason text,
  created_by uuid,
  approved_by uuid,
  approved_at timestamp with time zone,
  self_approved boolean NOT NULL DEFAULT false,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT config_versions_second_person CHECK ("finance"."config_versions"."approved_by" is null or "finance"."config_versions"."approved_by" is distinct from "finance"."config_versions"."created_by" or "finance"."config_versions"."self_approved"),
  CONSTRAINT config_versions_fee_shop CHECK (("finance"."config_versions"."kind" = 'fee') = ("finance"."config_versions"."shop_id" is not null)),
  CONSTRAINT config_versions_effective CHECK ("finance"."config_versions"."status" not in ('scheduled', 'active', 'expired') or "finance"."config_versions"."effective_from" is not null),
  CONSTRAINT config_versions_range CHECK ("finance"."config_versions"."effective_to" is null or "finance"."config_versions"."effective_to" >= "finance"."config_versions"."effective_from"),
  CONSTRAINT config_versions_retroactive CHECK ("finance"."config_versions"."retroactive_from" is null or "finance"."config_versions"."is_correction"),
  CONSTRAINT config_versions_approved CHECK ("finance"."config_versions"."status" not in ('scheduled', 'active', 'expired') or "finance"."config_versions"."approved_by" is not null)
);
CREATE TABLE finance.doc_counters (
  company_id uuid,
  doc_type text,
  period text DEFAULT '',
  next_number integer NOT NULL DEFAULT 1,
  PRIMARY KEY (company_id, doc_type, period)
);
CREATE TABLE finance.ledger_entries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  kind "finance"."ledger_kind" NOT NULL,
  amount numeric(18, 2) NOT NULL,
  is_estimate boolean NOT NULL,
  occurred_on date NOT NULL,
  order_id uuid,
  package_id uuid,
  return_request_id uuid,
  shop_id uuid,
  source_type text,
  source_id uuid,
  replaces_entry_id uuid,
  config_version_id uuid,
  settlement_line_id uuid,
  external_transaction_id text,
  reason text,
  created_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT ledger_entries_amount CHECK ("finance"."ledger_entries"."amount" <> 0),
  CONSTRAINT ledger_entries_actual_replaces CHECK ("finance"."ledger_entries"."replaces_entry_id" is null or not "finance"."ledger_entries"."is_estimate"),
  CONSTRAINT ledger_entries_adjustment_reason CHECK ("finance"."ledger_entries"."kind" <> 'adjustment' or "finance"."ledger_entries"."reason" is not null)
);
CREATE UNIQUE INDEX ledger_entries_replaces_uq ON finance.ledger_entries (replaces_entry_id) WHERE "finance"."ledger_entries"."replaces_entry_id" is not null;
CREATE UNIQUE INDEX ledger_entries_external_txn_uq ON finance.ledger_entries (company_id, external_transaction_id) WHERE "finance"."ledger_entries"."external_transaction_id" is not null;
CREATE TABLE finance.order_settlements (
  order_id uuid PRIMARY KEY,
  company_id uuid NOT NULL,
  shop_id uuid,
  status "finance"."settlement_state" NOT NULL DEFAULT 'none',
  estimated_total numeric(18, 2) NOT NULL DEFAULT '0',
  settled_total numeric(18, 2),
  diff numeric(18, 2),
  resolved_diff_base numeric(18, 2),
  resolved_by uuid,
  resolved_at timestamp with time zone,
  resolved_reason text,
  approved_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT order_settlements_resolved CHECK ("finance"."order_settlements"."status" <> 'resolved' or ("finance"."order_settlements"."resolved_by" is not null and "finance"."order_settlements"."resolved_reason" is not null)),
  CONSTRAINT order_settlements_settled CHECK ("finance"."order_settlements"."status" not in ('settled', 'resolved') or "finance"."order_settlements"."settled_total" is not null),
  CONSTRAINT order_settlements_approver CHECK ("finance"."order_settlements"."approved_by" is null or "finance"."order_settlements"."approved_by" is distinct from "finance"."order_settlements"."resolved_by")
);
CREATE TABLE finance.payment_vouchers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  number text NOT NULL,
  purpose "finance"."voucher_purpose" NOT NULL,
  supplier_invoice_id uuid,
  order_id uuid,
  unmatched_receipt_id uuid,
  amount numeric(18, 2) NOT NULL,
  paid_on date NOT NULL,
  note text,
  status "finance"."voucher_status" NOT NULL DEFAULT 'draft',
  created_by uuid NOT NULL,
  posted_by uuid,
  posted_at timestamp with time zone,
  reversal_of_id uuid,
  reversal_reason text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT payment_vouchers_reversal_of_id_unique UNIQUE (reversal_of_id),
  CONSTRAINT payment_vouchers_company_id_number_unique UNIQUE (company_id, number),
  CONSTRAINT payment_vouchers_one_source CHECK (num_nonnulls("finance"."payment_vouchers"."supplier_invoice_id", "finance"."payment_vouchers"."order_id", "finance"."payment_vouchers"."unmatched_receipt_id") <= 1),
  CONSTRAINT payment_vouchers_amount_sign CHECK ("finance"."payment_vouchers"."amount" <> 0 and ("finance"."payment_vouchers"."reversal_of_id" is null) = ("finance"."payment_vouchers"."amount" > 0)),
  CONSTRAINT payment_vouchers_reversal_reason CHECK (("finance"."payment_vouchers"."reversal_of_id" is null) = ("finance"."payment_vouchers"."reversal_reason" is null))
);
CREATE TABLE finance.receipts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  number text NOT NULL,
  order_id uuid,
  source "finance"."receipt_source" NOT NULL,
  payment_transaction_id uuid,
  unmatched_receipt_id uuid,
  settlement_line_id uuid,
  amount numeric(18, 2) NOT NULL,
  status "finance"."voucher_status" NOT NULL DEFAULT 'posted',
  posted_at timestamp with time zone NOT NULL DEFAULT now(),
  reversal_of_id uuid,
  reversal_reason text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT receipts_payment_transaction_id_unique UNIQUE (payment_transaction_id),
  CONSTRAINT receipts_settlement_line_id_unique UNIQUE (settlement_line_id),
  CONSTRAINT receipts_reversal_of_id_unique UNIQUE (reversal_of_id),
  CONSTRAINT receipts_company_id_number_unique UNIQUE (company_id, number),
  CONSTRAINT receipts_amount_sign CHECK ("finance"."receipts"."amount" <> 0 and ("finance"."receipts"."reversal_of_id" is null) = ("finance"."receipts"."amount" > 0)),
  CONSTRAINT receipts_reversal_reason CHECK (("finance"."receipts"."reversal_of_id" is null) = ("finance"."receipts"."reversal_reason" is null)),
  CONSTRAINT receipts_not_draft CHECK ("finance"."receipts"."status" <> 'draft')
);
CREATE TABLE finance.sales_invoice_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  invoice_id uuid NOT NULL,
  order_line_id uuid NOT NULL,
  variant_id uuid NOT NULL,
  quantity integer NOT NULL,
  unit_price numeric(18, 2) NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1
);
CREATE TABLE finance.sales_invoices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  number text NOT NULL,
  order_id uuid NOT NULL,
  status "finance"."invoice_status" NOT NULL DEFAULT 'posted',
  issued_at timestamp with time zone NOT NULL DEFAULT now(),
  total numeric(18, 2) NOT NULL,
  reversal_of_id uuid,
  reversal_reason text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT sales_invoices_reversal_of_id_unique UNIQUE (reversal_of_id),
  CONSTRAINT sales_invoices_company_id_number_unique UNIQUE (company_id, number),
  CONSTRAINT sales_invoices_reversal_reason CHECK (("finance"."sales_invoices"."reversal_of_id" is null) = ("finance"."sales_invoices"."reversal_reason" is null))
);
CREATE UNIQUE INDEX sales_invoices_one_posted_per_order ON finance.sales_invoices (order_id) WHERE "finance"."sales_invoices"."reversal_of_id" is null and "finance"."sales_invoices"."status" = 'posted';
CREATE TABLE finance.settlement_batches (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  shop_id uuid NOT NULL,
  source "finance"."settlement_source" NOT NULL,
  file_id uuid,
  period_from timestamp with time zone NOT NULL,
  period_to timestamp with time zone NOT NULL,
  status "finance"."settlement_batch_status" NOT NULL DEFAULT 'running',
  line_count integer NOT NULL DEFAULT 0,
  duplicates integer NOT NULL DEFAULT 0,
  wallet_diff numeric(18, 2),
  error text,
  created_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT settlement_batches_file CHECK (("finance"."settlement_batches"."source" = 'file') = ("finance"."settlement_batches"."file_id" is not null)),
  CONSTRAINT settlement_batches_period CHECK ("finance"."settlement_batches"."period_from" <= "finance"."settlement_batches"."period_to")
);
CREATE TABLE finance.settlement_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  statement_id uuid NOT NULL,
  kind "finance"."settlement_line_kind" NOT NULL,
  external_transaction_id text NOT NULL,
  order_id uuid,
  external_order_id text,
  revenue numeric(18, 2) NOT NULL,
  fees jsonb NOT NULL,
  shipping_cost numeric(18, 2) NOT NULL DEFAULT '0',
  adjustment numeric(18, 2) NOT NULL DEFAULT '0',
  settlement numeric(18, 2) NOT NULL,
  match_status "finance"."match_status" NOT NULL,
  discrepancy_reason "finance"."discrepancy_reason",
  raw jsonb NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT settlement_lines_company_id_external_transaction_id_unique UNIQUE (company_id, external_transaction_id),
  CONSTRAINT settlement_lines_discrepancy_reason CHECK (("finance"."settlement_lines"."match_status" = 'discrepancy') = ("finance"."settlement_lines"."discrepancy_reason" is not null))
);
CREATE TABLE finance.settlement_statements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  shop_id uuid NOT NULL,
  batch_id uuid,
  external_statement_id text NOT NULL,
  statement_time timestamp with time zone NOT NULL,
  settlement_amount numeric(18, 2) NOT NULL,
  payment_status text NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT settlement_statements_company_id_external_statement_id_unique UNIQUE (company_id, external_statement_id)
);
CREATE TABLE finance.supplier_invoices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  supplier_id uuid NOT NULL,
  purchase_request_id uuid,
  invoice_no text NOT NULL,
  invoice_date date NOT NULL,
  amount numeric(18, 2) NOT NULL,
  amount_due numeric(18, 2) NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT supplier_invoices_amount CHECK ("finance"."supplier_invoices"."amount" > 0)
);
CREATE TABLE finance.unmatched_receipts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  payment_transaction_id uuid,
  amount numeric(18, 2) NOT NULL,
  transfer_content text,
  reason "finance"."unmatched_reason" NOT NULL,
  status "finance"."unmatched_status" NOT NULL DEFAULT 'open',
  assigned_order_id uuid,
  received_at timestamp with time zone NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1
);
CREATE TABLE finance.gateway_configs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  gateway "finance"."gateway" NOT NULL,
  credentials_enc bytea,
  is_configured boolean NOT NULL DEFAULT false,
  webhook_receiver_key text,
  updated_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT gateway_configs_webhook_receiver_key_unique UNIQUE (webhook_receiver_key),
  CONSTRAINT gateway_configs_company_id_gateway_unique UNIQUE (company_id, gateway)
);
CREATE TABLE finance.order_payments (
  order_id uuid PRIMARY KEY,
  company_id uuid NOT NULL,
  status "finance"."payment_status" NOT NULL,
  refund_status "finance"."refund_status" NOT NULL DEFAULT 'none',
  paid_at timestamp with time zone,
  delivered_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1
);
CREATE TABLE finance.payment_links (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  order_id uuid NOT NULL,
  gateway "finance"."gateway" NOT NULL,
  payment_code text NOT NULL,
  gateway_order_ref text,
  amount numeric(18, 2) NOT NULL,
  pay_url text,
  qr_content text,
  expires_at timestamp with time zone NOT NULL,
  status "finance"."link_status" NOT NULL DEFAULT 'active',
  created_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT payment_links_payment_code_unique UNIQUE (payment_code),
  CONSTRAINT payment_links_amount CHECK ("finance"."payment_links"."amount" > 0)
);
CREATE UNIQUE INDEX payment_links_one_active_per_order ON finance.payment_links (order_id) WHERE "finance"."payment_links"."status" = 'active';
CREATE TABLE finance.payment_transactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  payment_link_id uuid,
  order_id uuid,
  gateway "finance"."gateway" NOT NULL,
  gateway_txn_id text NOT NULL,
  amount numeric(18, 2) NOT NULL,
  fee numeric(18, 2),
  source "finance"."txn_source" NOT NULL,
  status "finance"."txn_status" NOT NULL DEFAULT 'pending',
  raw_payload jsonb,
  occurred_at timestamp with time zone NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT payment_transactions_gateway_gateway_txn_id_unique UNIQUE (gateway, gateway_txn_id)
);
CREATE TABLE finance.webhook_events (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  company_id uuid NOT NULL,
  gateway "finance"."gateway" NOT NULL,
  event_key text NOT NULL,
  payload jsonb NOT NULL,
  received_at timestamp with time zone NOT NULL DEFAULT now(),
  processed_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT webhook_events_company_id_gateway_event_key_unique UNIQUE (company_id, gateway, event_key)
);
CREATE TABLE insight.document_chunks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  document_id uuid NOT NULL,
  chunk_index integer NOT NULL,
  content text NOT NULL,
  role_ids uuid[],
  embedding vector(1536),
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT document_chunks_document_id_chunk_index_unique UNIQUE (document_id, chunk_index)
);
CREATE TABLE insight.document_roles (
  document_id uuid,
  role_id uuid,
  company_id uuid NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  PRIMARY KEY (document_id, role_id)
);
CREATE TABLE insight.documents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  file_id uuid NOT NULL,
  title text NOT NULL,
  status "insight"."doc_processing" NOT NULL DEFAULT 'processing',
  uploaded_by uuid NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1
);
CREATE TABLE insight.daily_channel_summary (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  company_id uuid NOT NULL,
  day date NOT NULL,
  source "insight"."order_source" NOT NULL,
  shop_id uuid,
  revenue numeric(18, 2) NOT NULL DEFAULT '0',
  cash_collected numeric(18, 2) NOT NULL DEFAULT '0',
  platform_fee numeric(18, 2) NOT NULL DEFAULT '0',
  payment_fee numeric(18, 2) NOT NULL DEFAULT '0',
  shipping_fee numeric(18, 2) NOT NULL DEFAULT '0',
  cogs numeric(18, 2) NOT NULL DEFAULT '0',
  profit numeric(18, 2) NOT NULL DEFAULT '0',
  fees_pending boolean NOT NULL DEFAULT false,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT daily_channel_summary_company_id_day_source_shop_id_unique UNIQUE NULLS NOT DISTINCT (company_id, day, source, shop_id)
);
CREATE TABLE "order".package_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  package_id uuid NOT NULL,
  order_line_id uuid NOT NULL,
  variant_id uuid,
  quantity integer NOT NULL,
  reserved_qty integer NOT NULL DEFAULT 0,
  packed_qty integer NOT NULL DEFAULT 0,
  unit_cost numeric(18, 2),
  stock_deducted boolean NOT NULL DEFAULT false,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT package_lines_quantity CHECK ("order"."package_lines"."quantity" > 0),
  CONSTRAINT package_lines_reserved_whole CHECK ("order"."package_lines"."reserved_qty" in (0, "order"."package_lines"."quantity")),
  CONSTRAINT package_lines_packed CHECK ("order"."package_lines"."packed_qty" >= 0 and "order"."package_lines"."packed_qty" <= "order"."package_lines"."quantity"),
  CONSTRAINT package_lines_unmapped CHECK ("order"."package_lines"."variant_id" is not null or "order"."package_lines"."reserved_qty" = 0),
  CONSTRAINT package_lines_deducted_cost CHECK (not "order"."package_lines"."stock_deducted" or "order"."package_lines"."unit_cost" is not null)
);
CREATE TABLE "order".packages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  code text NOT NULL,
  order_id uuid NOT NULL,
  shop_id uuid,
  platform_package_code text,
  tracking_code text,
  self_delivery boolean NOT NULL DEFAULT false,
  status "order"."package_status" NOT NULL,
  needs_open boolean NOT NULL DEFAULT false,
  open_purpose "order"."open_purpose",
  needs_attention boolean NOT NULL DEFAULT false,
  flag_note text,
  ship_by timestamp with time zone,
  packed_by uuid,
  packed_at timestamp with time zone,
  handed_over_by uuid,
  handed_over_at timestamp with time zone,
  delivered_by uuid,
  delivered_at timestamp with time zone,
  cod_expected numeric(18, 2),
  cod_collected numeric(18, 2),
  cod_confirmed_by uuid,
  cod_confirmed_at timestamp with time zone,
  lost_reported_by uuid,
  lost_reported_at timestamp with time zone,
  lost_claim_code text,
  lost_confirmed_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT packages_company_id_code_unique UNIQUE (company_id, code),
  CONSTRAINT packages_open CHECK ("order"."packages"."needs_open" = ("order"."packages"."open_purpose" is not null)),
  CONSTRAINT packages_cod_second_person CHECK ("order"."packages"."cod_confirmed_by" is null or "order"."packages"."cod_confirmed_by" is distinct from "order"."packages"."delivered_by"),
  CONSTRAINT packages_lost_second_person CHECK ("order"."packages"."lost_confirmed_by" is null or "order"."packages"."lost_confirmed_by" is distinct from "order"."packages"."lost_reported_by"),
  CONSTRAINT packages_lost_report CHECK (("order"."packages"."lost_reported_by" is null) = ("order"."packages"."lost_claim_code" is null)),
  CONSTRAINT packages_handed_over CHECK ("order"."packages"."status" in ('backordered', 'reserved', 'packed', 'awaiting_pickup', 'cancelled') or "order"."packages"."handed_over_at" is not null),
  CONSTRAINT packages_cod CHECK ("order"."packages"."cod_expected" >= 0 and "order"."packages"."cod_collected" >= 0)
);
CREATE UNIQUE INDEX packages_platform_code_order_uq ON "order".packages (shop_id, platform_package_code, order_id) WHERE "order"."packages"."platform_package_code" is not null;
CREATE TABLE "order".unmatched_return_parcels (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  code text NOT NULL,
  scanned_code text NOT NULL,
  status "order"."unmatched_parcel_status" NOT NULL DEFAULT 'open',
  return_request_id uuid,
  note text,
  status_reason text,
  received_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT unmatched_return_parcels_company_id_code_unique UNIQUE (company_id, code),
  CONSTRAINT unmatched_return_parcels_attached CHECK (("order"."unmatched_return_parcels"."status" = 'attached') = ("order"."unmatched_return_parcels"."return_request_id" is not null)),
  CONSTRAINT unmatched_return_parcels_dismissed CHECK ("order"."unmatched_return_parcels"."status" <> 'dismissed' or "order"."unmatched_return_parcels"."status_reason" is not null)
);
CREATE TABLE "order".customer_identities (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  customer_id uuid NOT NULL,
  channel_kind "order"."channel_kind" NOT NULL,
  external_user_id text NOT NULL,
  display_name text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT customer_identities_company_id_channel_kind_external_user_id_unique UNIQUE (company_id, channel_kind, external_user_id)
);
CREATE TABLE "order".customers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  name text,
  phone text,
  email text,
  address text,
  note text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1
);
CREATE TABLE "order".doc_counters (
  company_id uuid,
  doc_type text,
  period text DEFAULT '',
  next_number integer NOT NULL DEFAULT 1,
  PRIMARY KEY (company_id, doc_type, period)
);
CREATE TABLE "order".order_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  order_id uuid NOT NULL,
  variant_id uuid,
  external_line_id text,
  external_sku text,
  sku text,
  product_name text NOT NULL,
  quantity integer NOT NULL,
  unit_price numeric(18, 2) NOT NULL,
  seller_discount numeric(18, 2) NOT NULL DEFAULT '0',
  platform_discount numeric(18, 2) NOT NULL DEFAULT '0',
  line_total numeric(18, 2) NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT order_lines_order_id_external_line_id_unique UNIQUE (order_id, external_line_id),
  CONSTRAINT order_lines_quantity CHECK ("order"."order_lines"."quantity" > 0),
  CONSTRAINT order_lines_unit_price CHECK ("order"."order_lines"."unit_price" >= 0),
  CONSTRAINT order_lines_item CHECK ("order"."order_lines"."variant_id" is not null or "order"."order_lines"."external_sku" is not null)
);
CREATE TABLE "order".orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  code text NOT NULL,
  customer_id uuid,
  source "order"."order_source" NOT NULL,
  shop_id uuid,
  external_order_id text,
  conversation_id uuid,
  payment_method "order"."payment_method",
  is_cod boolean NOT NULL DEFAULT false,
  status "order"."order_status" NOT NULL DEFAULT 'unpaid',
  outcome "order"."order_outcome",
  raw_marketplace_status text,
  placed_at timestamp with time zone,
  paid_at timestamp with time zone,
  ship_by timestamp with time zone,
  return_window_ends_at timestamp with time zone,
  completed_at timestamp with time zone,
  needs_attention boolean NOT NULL DEFAULT false,
  attention_note text,
  cancel_requested boolean NOT NULL DEFAULT false,
  cancelling boolean NOT NULL DEFAULT false,
  platform_cancelled boolean NOT NULL DEFAULT false,
  shop_disconnected boolean NOT NULL DEFAULT false,
  shipping_address jsonb,
  subtotal numeric(18, 2) NOT NULL,
  seller_discount numeric(18, 2) NOT NULL DEFAULT '0',
  platform_discount numeric(18, 2) NOT NULL DEFAULT '0',
  shipping_fee numeric(18, 2) NOT NULL DEFAULT '0',
  total numeric(18, 2) NOT NULL,
  cancel_reason text,
  invoice_number text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT orders_company_id_code_unique UNIQUE (company_id, code),
  CONSTRAINT orders_company_id_shop_id_external_order_id_unique UNIQUE (company_id, shop_id, external_order_id),
  CONSTRAINT orders_outcome CHECK (("order"."orders"."status" = 'completed') = ("order"."orders"."outcome" is not null)),
  CONSTRAINT orders_cod CHECK ("order"."orders"."source" = 'marketplace' or not "order"."orders"."is_cod"),
  CONSTRAINT orders_amounts CHECK ("order"."orders"."subtotal" >= 0 and "order"."orders"."total" >= 0 and "order"."orders"."shipping_fee" >= 0),
  CONSTRAINT orders_payment_method CHECK (("order"."orders"."source" = 'marketplace') = ("order"."orders"."payment_method" is null)),
  CONSTRAINT orders_marketplace_ref CHECK ("order"."orders"."source" <> 'marketplace' or ("order"."orders"."shop_id" is not null and "order"."orders"."external_order_id" is not null))
);
CREATE TABLE "order".return_request_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  request_id uuid NOT NULL,
  order_line_id uuid NOT NULL,
  package_id uuid,
  variant_id uuid,
  quantity integer NOT NULL,
  unit_price numeric(18, 2) NOT NULL,
  unit_cost numeric(18, 2),
  resell_qty integer,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT return_request_lines_quantity CHECK ("order"."return_request_lines"."quantity" > 0),
  CONSTRAINT return_request_lines_resell CHECK ("order"."return_request_lines"."resell_qty" >= 0 and "order"."return_request_lines"."resell_qty" <= "order"."return_request_lines"."quantity")
);
CREATE TABLE "order".return_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  code text NOT NULL,
  order_id uuid NOT NULL,
  source "order"."order_source" NOT NULL,
  shop_id uuid,
  external_return_id text,
  status "order"."return_status" NOT NULL DEFAULT 'requested',
  close_result "order"."return_close_result",
  reason text NOT NULL,
  status_reason text,
  return_tracking_code text,
  refund_amount numeric(18, 2) NOT NULL DEFAULT '0',
  refunded boolean NOT NULL DEFAULT false,
  resell_cost numeric(18, 2),
  inspection_id uuid,
  needs_attention boolean NOT NULL DEFAULT false,
  created_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT return_requests_company_id_code_unique UNIQUE (company_id, code),
  CONSTRAINT return_requests_shop_id_external_return_id_unique UNIQUE (shop_id, external_return_id),
  CONSTRAINT return_requests_closed CHECK (("order"."return_requests"."status" = 'closed') = ("order"."return_requests"."close_result" is not null)),
  CONSTRAINT return_requests_marketplace_ref CHECK ("order"."return_requests"."source" <> 'marketplace' or ("order"."return_requests"."shop_id" is not null and "order"."return_requests"."external_return_id" is not null)),
  CONSTRAINT return_requests_refund CHECK ("order"."return_requests"."refund_amount" >= 0)
);
CREATE TABLE product.attribute_values (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  attribute_id uuid NOT NULL,
  value text NOT NULL,
  code text NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT attribute_values_attribute_id_code_unique UNIQUE (attribute_id, code),
  CONSTRAINT attribute_values_code_format CHECK ("product"."attribute_values"."code" ~ '^[A-Z0-9]{1,6}$')
);
CREATE UNIQUE INDEX attribute_values_attribute_lower_value_uq ON product.attribute_values (attribute_id, lower("value"));
CREATE TABLE product.attributes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  name text NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1
);
CREATE UNIQUE INDEX attributes_company_lower_name_uq ON product.attributes (company_id, lower("name"));
CREATE TABLE product.categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  name text NOT NULL,
  sku_pattern text NOT NULL,
  sku_next_seq integer NOT NULL DEFAULT 1,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1
);
CREATE UNIQUE INDEX categories_company_lower_name_uq ON product.categories (company_id, lower("name"));
CREATE TABLE product.product_channel_specs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  product_id uuid NOT NULL,
  platform text NOT NULL,
  external_category_id text NOT NULL,
  attributes jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT product_channel_specs_product_id_platform_unique UNIQUE (product_id, platform)
);
CREATE TABLE product.product_images (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  product_id uuid NOT NULL,
  file_id uuid NOT NULL,
  position integer NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1
);
CREATE TABLE product.product_variants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  product_id uuid NOT NULL,
  sku text NOT NULL,
  business_status "product"."business_status" NOT NULL DEFAULT 'selling',
  archived_at timestamp with time zone,
  standard_price numeric(18, 2),
  target_net_price numeric(18, 2),
  min_margin_pct numeric(5, 2),
  weight_g integer,
  length_mm integer,
  width_mm integer,
  height_mm integer,
  source_request_line_id uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT product_variants_company_id_sku_unique UNIQUE (company_id, sku),
  CONSTRAINT product_variants_archived CHECK (("product"."product_variants"."business_status" = 'archived') = ("product"."product_variants"."archived_at" is not null)),
  CONSTRAINT product_variants_prices CHECK ("product"."product_variants"."standard_price" >= 0 and "product"."product_variants"."target_net_price" >= 0),
  CONSTRAINT product_variants_dimensions CHECK ("product"."product_variants"."weight_g" > 0 and "product"."product_variants"."length_mm" > 0 and "product"."product_variants"."width_mm" > 0 and "product"."product_variants"."height_mm" > 0)
);
CREATE TABLE product.products (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  category_id uuid NOT NULL,
  name text NOT NULL,
  description text,
  archived_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1
);
CREATE UNIQUE INDEX products_company_lower_name_uq ON product.products (company_id, lower("name")) WHERE "product"."products"."archived_at" is null;
CREATE TABLE product.variant_attribute_values (
  variant_id uuid,
  attribute_value_id uuid,
  position integer NOT NULL,
  company_id uuid NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  PRIMARY KEY (variant_id, attribute_value_id),
  CONSTRAINT variant_attribute_values_position CHECK ("product"."variant_attribute_values"."position" in (0, 1))
);
CREATE TABLE product.doc_counters (
  company_id uuid,
  doc_type text,
  period text DEFAULT '',
  next_number integer NOT NULL DEFAULT 1,
  PRIMARY KEY (company_id, doc_type, period)
);
CREATE TABLE product.stock_document_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  document_id uuid NOT NULL,
  variant_id uuid NOT NULL,
  quantity integer,
  book_qty integer,
  counted_qty integer,
  expected_qty integer,
  scanned_qty integer,
  resell_qty integer,
  damaged_qty integer,
  to_supplier_qty integer,
  actual_variant_id uuid,
  unit_cost numeric(18, 2),
  reason text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT stock_document_lines_quantity CHECK ("product"."stock_document_lines"."quantity" > 0),
  CONSTRAINT stock_document_lines_counted CHECK ("product"."stock_document_lines"."counted_qty" >= 0),
  CONSTRAINT stock_document_lines_inspection CHECK ("product"."stock_document_lines"."expected_qty" >= 0 and "product"."stock_document_lines"."scanned_qty" >= 0 and "product"."stock_document_lines"."resell_qty" >= 0 and "product"."stock_document_lines"."damaged_qty" >= 0
        and "product"."stock_document_lines"."to_supplier_qty" >= 0),
  CONSTRAINT stock_document_lines_inspection_sum CHECK ("product"."stock_document_lines"."scanned_qty" is null or "product"."stock_document_lines"."resell_qty" + "product"."stock_document_lines"."damaged_qty" + "product"."stock_document_lines"."to_supplier_qty" = "product"."stock_document_lines"."scanned_qty")
);
CREATE TABLE product.stock_documents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  number text NOT NULL,
  kind "product"."stock_document_kind" NOT NULL,
  status "product"."stock_document_status" NOT NULL DEFAULT 'draft',
  area "product"."stock_bucket" NOT NULL DEFAULT 'on_hand',
  counted_at timestamp with time zone,
  is_opening boolean NOT NULL DEFAULT false,
  source_type text,
  source_id uuid,
  claim_flag boolean NOT NULL DEFAULT false,
  reject_decision "product"."reject_decision",
  note text,
  status_reason text,
  created_by uuid,
  approved_by uuid,
  approved_at timestamp with time zone,
  self_approved boolean NOT NULL DEFAULT false,
  posted_by uuid,
  posted_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT stock_documents_company_id_number_unique UNIQUE (company_id, number),
  CONSTRAINT stock_documents_second_person CHECK ("product"."stock_documents"."approved_by" is null or "product"."stock_documents"."approved_by" is distinct from "product"."stock_documents"."created_by" or "product"."stock_documents"."self_approved"),
  CONSTRAINT stock_documents_shipment_source CHECK ("product"."stock_documents"."kind" not in ('shipment', 'shipment_reversal') or "product"."stock_documents"."source_type" is not distinct from 'package'),
  CONSTRAINT stock_documents_counted_at CHECK ("product"."stock_documents"."kind" <> 'stocktake' or "product"."stock_documents"."counted_at" is not null),
  CONSTRAINT stock_documents_opening CHECK (not "product"."stock_documents"."is_opening" or "product"."stock_documents"."kind" = 'stocktake'),
  CONSTRAINT stock_documents_posted CHECK (("product"."stock_documents"."status" = 'posted') = ("product"."stock_documents"."posted_at" is not null))
);
CREATE TABLE product.stock_levels (
  variant_id uuid,
  company_id uuid,
  on_hand integer NOT NULL DEFAULT 0,
  reserved integer NOT NULL DEFAULT 0,
  quarantine integer NOT NULL DEFAULT 0,
  avg_cost numeric(18, 2) NOT NULL DEFAULT '0',
  min_qty integer,
  invariant_broken boolean NOT NULL DEFAULT false,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  PRIMARY KEY (company_id, variant_id),
  CONSTRAINT stock_levels_reserved CHECK ("product"."stock_levels"."reserved" >= 0),
  CONSTRAINT stock_levels_quarantine CHECK ("product"."stock_levels"."quarantine" >= 0),
  CONSTRAINT stock_levels_min_qty CHECK ("product"."stock_levels"."min_qty" >= 0),
  CONSTRAINT stock_levels_invariant CHECK (("product"."stock_levels"."on_hand" >= 0 and "product"."stock_levels"."reserved" <= "product"."stock_levels"."on_hand") or "product"."stock_levels"."invariant_broken")
);
CREATE TABLE product.stock_moves (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  company_id uuid NOT NULL,
  variant_id uuid NOT NULL,
  bucket "product"."stock_bucket" NOT NULL,
  qty_change integer NOT NULL,
  balance_after integer NOT NULL,
  unit_cost numeric(18, 2),
  source_type "product"."stock_source_type" NOT NULL,
  source_id uuid NOT NULL,
  source_line_id uuid,
  done_at timestamp with time zone NOT NULL DEFAULT now(),
  done_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT stock_moves_qty_change CHECK ("product"."stock_moves"."qty_change" <> 0)
);
CREATE TABLE product.goods_receipt_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  receipt_id uuid NOT NULL,
  request_line_id uuid NOT NULL,
  variant_id uuid NOT NULL,
  declared_qty integer NOT NULL DEFAULT 0,
  accepted_qty integer NOT NULL DEFAULT 0,
  defective_qty integer NOT NULL DEFAULT 0,
  returned_on_spot_qty integer NOT NULL DEFAULT 0,
  shortage_qty integer GENERATED ALWAYS AS (declared_qty - accepted_qty - defective_qty - returned_on_spot_qty) STORED,
  reason text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT goods_receipt_lines_receipt_id_request_line_id_unique UNIQUE (receipt_id, request_line_id),
  CONSTRAINT goods_receipt_lines_counts CHECK ("product"."goods_receipt_lines"."declared_qty" >= 0 and "product"."goods_receipt_lines"."accepted_qty" >= 0 and "product"."goods_receipt_lines"."defective_qty" >= 0 and "product"."goods_receipt_lines"."returned_on_spot_qty" >= 0),
  CONSTRAINT goods_receipt_lines_within_declared CHECK ("product"."goods_receipt_lines"."accepted_qty" + "product"."goods_receipt_lines"."defective_qty" + "product"."goods_receipt_lines"."returned_on_spot_qty" <= "product"."goods_receipt_lines"."declared_qty")
);
CREATE TABLE product.goods_receipts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  number text NOT NULL,
  request_id uuid NOT NULL,
  delivery_mode "product"."delivery_mode" NOT NULL,
  box_count integer,
  status "product"."goods_receipt_status" NOT NULL DEFAULT 'counting',
  check_deadline timestamp with time zone,
  short_resolution "product"."short_resolution",
  follow_up_receipt_id uuid,
  resolution_note text,
  resolved_by uuid,
  resolved_at timestamp with time zone,
  note text,
  status_reason text,
  created_by uuid,
  posted_by uuid,
  posted_at timestamp with time zone,
  self_approved boolean NOT NULL DEFAULT false,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT goods_receipts_company_id_number_unique UNIQUE (company_id, number),
  CONSTRAINT goods_receipts_box_count CHECK ("product"."goods_receipts"."box_count" > 0),
  CONSTRAINT goods_receipts_resolved CHECK (("product"."goods_receipts"."status" = 'resolved') = ("product"."goods_receipts"."short_resolution" is not null)),
  CONSTRAINT goods_receipts_follow_up CHECK (("product"."goods_receipts"."short_resolution" = 'follow_up') = ("product"."goods_receipts"."follow_up_receipt_id" is not null)),
  CONSTRAINT goods_receipts_posted CHECK (("product"."goods_receipts"."status" in ('matched', 'short', 'resolved')) = ("product"."goods_receipts"."posted_at" is not null))
);
CREATE TABLE product.purchase_request_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  request_id uuid NOT NULL,
  variant_id uuid,
  new_product_name text,
  new_category_id uuid,
  new_variant_attrs jsonb,
  ordered_qty integer NOT NULL,
  received_qty integer NOT NULL DEFAULT 0,
  defective_qty integer NOT NULL DEFAULT 0,
  closed_short_qty integer NOT NULL DEFAULT 0,
  unit_price numeric(18, 2) NOT NULL,
  excluded boolean NOT NULL DEFAULT false,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT purchase_request_lines_request_variant_uq UNIQUE (request_id, variant_id),
  CONSTRAINT purchase_request_lines_item CHECK ("product"."purchase_request_lines"."variant_id" is not null or "product"."purchase_request_lines"."new_product_name" is not null),
  CONSTRAINT purchase_request_lines_ordered CHECK ("product"."purchase_request_lines"."ordered_qty" > 0),
  CONSTRAINT purchase_request_lines_counts CHECK ("product"."purchase_request_lines"."received_qty" >= 0 and "product"."purchase_request_lines"."defective_qty" >= 0 and "product"."purchase_request_lines"."closed_short_qty" >= 0),
  CONSTRAINT purchase_request_lines_outstanding CHECK ("product"."purchase_request_lines"."ordered_qty" - "product"."purchase_request_lines"."received_qty" - "product"."purchase_request_lines"."defective_qty" - "product"."purchase_request_lines"."closed_short_qty" >= 0),
  CONSTRAINT purchase_request_lines_unit_price CHECK ("product"."purchase_request_lines"."unit_price" >= 0)
);
CREATE TABLE product.purchase_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  number text NOT NULL,
  supplier_id uuid,
  status "product"."purchase_request_status" NOT NULL DEFAULT 'draft',
  source "product"."purchase_request_source" NOT NULL DEFAULT 'manual',
  source_return_id uuid,
  expected_delivery_date date,
  note text,
  status_reason text,
  created_by uuid,
  approved_by uuid,
  approved_at timestamp with time zone,
  self_approved boolean NOT NULL DEFAULT false,
  ordered_by uuid,
  ordered_at timestamp with time zone,
  closed_by uuid,
  closed_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT purchase_requests_company_id_number_unique UNIQUE (company_id, number),
  CONSTRAINT purchase_requests_second_person CHECK ("product"."purchase_requests"."approved_by" is null or "product"."purchase_requests"."approved_by" is distinct from "product"."purchase_requests"."created_by" or "product"."purchase_requests"."self_approved"),
  CONSTRAINT purchase_requests_supplier CHECK ("product"."purchase_requests"."status" in ('draft', 'cancelled') or "product"."purchase_requests"."supplier_id" is not null),
  CONSTRAINT purchase_requests_replacement CHECK (("product"."purchase_requests"."source" = 'replacement') = ("product"."purchase_requests"."source_return_id" is not null))
);
CREATE TABLE product.supplier_return_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  return_id uuid NOT NULL,
  variant_id uuid NOT NULL,
  quantity integer NOT NULL,
  unit_cost numeric(18, 2),
  source_line_id uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT supplier_return_lines_quantity CHECK ("product"."supplier_return_lines"."quantity" > 0)
);
CREATE TABLE product.supplier_returns (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  number text NOT NULL,
  supplier_id uuid,
  status "product"."supplier_return_status" NOT NULL DEFAULT 'draft',
  source "product"."supplier_return_source" NOT NULL,
  source_id uuid,
  refund_amount numeric(18, 2),
  replacement_request_id uuid,
  cancel_decision "product"."cancel_decision",
  note text,
  status_reason text,
  created_by uuid,
  approved_by uuid,
  approved_at timestamp with time zone,
  self_approved boolean NOT NULL DEFAULT false,
  sent_by uuid,
  sent_at timestamp with time zone,
  result_by uuid,
  result_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  CONSTRAINT supplier_returns_company_id_number_unique UNIQUE (company_id, number),
  CONSTRAINT supplier_returns_second_person CHECK ("product"."supplier_returns"."approved_by" is null or "product"."supplier_returns"."approved_by" is distinct from "product"."supplier_returns"."created_by" or "product"."supplier_returns"."self_approved"),
  CONSTRAINT supplier_returns_supplier CHECK ("product"."supplier_returns"."status" in ('draft', 'cancelled') or "product"."supplier_returns"."supplier_id" is not null),
  CONSTRAINT supplier_returns_refund CHECK (("product"."supplier_returns"."status" = 'refunded') = ("product"."supplier_returns"."refund_amount" is not null)),
  CONSTRAINT supplier_returns_refund_amount CHECK ("product"."supplier_returns"."refund_amount" >= 1),
  CONSTRAINT supplier_returns_cancel CHECK (("product"."supplier_returns"."status" = 'cancelled') = ("product"."supplier_returns"."cancel_decision" is not null)),
  CONSTRAINT supplier_returns_result_by CHECK ("product"."supplier_returns"."result_by" is null or "product"."supplier_returns"."result_by" is distinct from "product"."supplier_returns"."sent_by")
);
CREATE TABLE product.suppliers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL,
  name text NOT NULL,
  phone text,
  email text,
  address text,
  note text,
  active boolean NOT NULL DEFAULT true,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1
);
CREATE UNIQUE INDEX suppliers_company_lower_name_uq ON product.suppliers (company_id, lower("name"));

ALTER TABLE channel.listings ADD CONSTRAINT listings_shop_id_shops_id_fk FOREIGN KEY (shop_id) REFERENCES channel.shops (id);
ALTER TABLE channel.price_calculations ADD CONSTRAINT price_calculations_shop_id_shops_id_fk FOREIGN KEY (shop_id) REFERENCES channel.shops (id);
ALTER TABLE channel.raw_orders ADD CONSTRAINT raw_orders_shop_id_shops_id_fk FOREIGN KEY (shop_id) REFERENCES channel.shops (id);
ALTER TABLE channel.conversation_notes ADD CONSTRAINT conversation_notes_conversation_id_conversations_id_fk FOREIGN KEY (conversation_id) REFERENCES channel.conversations (id);
ALTER TABLE channel.conversation_tags ADD CONSTRAINT conversation_tags_conversation_id_conversations_id_fk FOREIGN KEY (conversation_id) REFERENCES channel.conversations (id);
ALTER TABLE channel.conversation_tags ADD CONSTRAINT conversation_tags_tag_id_tags_id_fk FOREIGN KEY (tag_id) REFERENCES channel.tags (id);
ALTER TABLE channel.conversations ADD CONSTRAINT conversations_message_channel_id_message_channels_id_fk FOREIGN KEY (message_channel_id) REFERENCES channel.message_channels (id);
ALTER TABLE channel.messages ADD CONSTRAINT messages_conversation_id_conversations_id_fk FOREIGN KEY (conversation_id) REFERENCES channel.conversations (id);
ALTER TABLE core.member_roles ADD CONSTRAINT member_roles_role_id_roles_id_fk FOREIGN KEY (role_id) REFERENCES core.roles (id);
ALTER TABLE core.role_permissions ADD CONSTRAINT role_permissions_role_id_roles_id_fk FOREIGN KEY (role_id) REFERENCES core.roles (id);
ALTER TABLE core.role_permissions ADD CONSTRAINT role_permissions_permission_code_permissions_code_fk FOREIGN KEY (permission_code) REFERENCES core.permissions (code);
ALTER TABLE core.attachments ADD CONSTRAINT attachments_file_id_files_id_fk FOREIGN KEY (file_id) REFERENCES core.files (id);
ALTER TABLE core.invitations ADD CONSTRAINT invitations_created_by_accounts_id_fk FOREIGN KEY (created_by) REFERENCES core.accounts (id);
ALTER TABLE core.invitations ADD CONSTRAINT invitations_account_id_accounts_id_fk FOREIGN KEY (account_id) REFERENCES core.accounts (id);
ALTER TABLE core.invitations ADD CONSTRAINT invitations_decided_by_accounts_id_fk FOREIGN KEY (decided_by) REFERENCES core.accounts (id);
ALTER TABLE core.memberships ADD CONSTRAINT memberships_account_id_accounts_id_fk FOREIGN KEY (account_id) REFERENCES core.accounts (id);
ALTER TABLE finance.bank_matches ADD CONSTRAINT bank_matches_entry_id_ledger_entries_id_fk FOREIGN KEY (entry_id) REFERENCES finance.ledger_entries (id);
ALTER TABLE finance.config_versions ADD CONSTRAINT config_versions_supersedes_id_config_versions_id_fk FOREIGN KEY (supersedes_id) REFERENCES finance.config_versions (id);
ALTER TABLE finance.ledger_entries ADD CONSTRAINT ledger_entries_replaces_entry_id_ledger_entries_id_fk FOREIGN KEY (replaces_entry_id) REFERENCES finance.ledger_entries (id);
ALTER TABLE finance.ledger_entries ADD CONSTRAINT ledger_entries_settlement_line_id_settlement_lines_id_fk FOREIGN KEY (settlement_line_id) REFERENCES finance.settlement_lines (id);
ALTER TABLE finance.payment_vouchers ADD CONSTRAINT payment_vouchers_supplier_invoice_id_supplier_invoices_id_fk FOREIGN KEY (supplier_invoice_id) REFERENCES finance.supplier_invoices (id);
ALTER TABLE finance.payment_vouchers ADD CONSTRAINT payment_vouchers_unmatched_receipt_id_unmatched_receipts_id_fk FOREIGN KEY (unmatched_receipt_id) REFERENCES finance.unmatched_receipts (id);
ALTER TABLE finance.payment_vouchers ADD CONSTRAINT payment_vouchers_reversal_of_id_payment_vouchers_id_fk FOREIGN KEY (reversal_of_id) REFERENCES finance.payment_vouchers (id);
ALTER TABLE finance.receipts ADD CONSTRAINT receipts_unmatched_receipt_id_unmatched_receipts_id_fk FOREIGN KEY (unmatched_receipt_id) REFERENCES finance.unmatched_receipts (id);
ALTER TABLE finance.receipts ADD CONSTRAINT receipts_settlement_line_id_settlement_lines_id_fk FOREIGN KEY (settlement_line_id) REFERENCES finance.settlement_lines (id);
ALTER TABLE finance.receipts ADD CONSTRAINT receipts_reversal_of_id_receipts_id_fk FOREIGN KEY (reversal_of_id) REFERENCES finance.receipts (id);
ALTER TABLE finance.sales_invoice_lines ADD CONSTRAINT sales_invoice_lines_invoice_id_sales_invoices_id_fk FOREIGN KEY (invoice_id) REFERENCES finance.sales_invoices (id);
ALTER TABLE finance.sales_invoices ADD CONSTRAINT sales_invoices_reversal_of_id_sales_invoices_id_fk FOREIGN KEY (reversal_of_id) REFERENCES finance.sales_invoices (id);
ALTER TABLE finance.settlement_lines ADD CONSTRAINT settlement_lines_statement_id_settlement_statements_id_fk FOREIGN KEY (statement_id) REFERENCES finance.settlement_statements (id);
ALTER TABLE finance.settlement_statements ADD CONSTRAINT settlement_statements_batch_id_settlement_batches_id_fk FOREIGN KEY (batch_id) REFERENCES finance.settlement_batches (id);
ALTER TABLE finance.payment_transactions ADD CONSTRAINT payment_transactions_payment_link_id_payment_links_id_fk FOREIGN KEY (payment_link_id) REFERENCES finance.payment_links (id);
ALTER TABLE insight.document_chunks ADD CONSTRAINT document_chunks_document_id_documents_id_fk FOREIGN KEY (document_id) REFERENCES insight.documents (id);
ALTER TABLE insight.document_roles ADD CONSTRAINT document_roles_document_id_documents_id_fk FOREIGN KEY (document_id) REFERENCES insight.documents (id);
ALTER TABLE "order".package_lines ADD CONSTRAINT package_lines_package_id_packages_id_fk FOREIGN KEY (package_id) REFERENCES "order".packages (id);
ALTER TABLE "order".customer_identities ADD CONSTRAINT customer_identities_customer_id_customers_id_fk FOREIGN KEY (customer_id) REFERENCES "order".customers (id);
ALTER TABLE "order".order_lines ADD CONSTRAINT order_lines_order_id_orders_id_fk FOREIGN KEY (order_id) REFERENCES "order".orders (id);
ALTER TABLE "order".orders ADD CONSTRAINT orders_customer_id_customers_id_fk FOREIGN KEY (customer_id) REFERENCES "order".customers (id);
ALTER TABLE "order".return_request_lines ADD CONSTRAINT return_request_lines_request_id_return_requests_id_fk FOREIGN KEY (request_id) REFERENCES "order".return_requests (id);
ALTER TABLE "order".return_request_lines ADD CONSTRAINT return_request_lines_order_line_id_order_lines_id_fk FOREIGN KEY (order_line_id) REFERENCES "order".order_lines (id);
ALTER TABLE "order".return_requests ADD CONSTRAINT return_requests_order_id_orders_id_fk FOREIGN KEY (order_id) REFERENCES "order".orders (id);
ALTER TABLE product.attribute_values ADD CONSTRAINT attribute_values_attribute_id_attributes_id_fk FOREIGN KEY (attribute_id) REFERENCES product.attributes (id);
ALTER TABLE product.product_channel_specs ADD CONSTRAINT product_channel_specs_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES product.products (id);
ALTER TABLE product.product_images ADD CONSTRAINT product_images_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES product.products (id);
ALTER TABLE product.product_variants ADD CONSTRAINT product_variants_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES product.products (id);
ALTER TABLE product.products ADD CONSTRAINT products_category_id_categories_id_fk FOREIGN KEY (category_id) REFERENCES product.categories (id);
ALTER TABLE product.variant_attribute_values ADD CONSTRAINT variant_attribute_values_variant_id_product_variants_id_fk FOREIGN KEY (variant_id) REFERENCES product.product_variants (id);
ALTER TABLE product.variant_attribute_values ADD CONSTRAINT variant_attribute_values_attribute_value_id_attribute_values_id_fk FOREIGN KEY (attribute_value_id) REFERENCES product.attribute_values (id);
ALTER TABLE product.stock_document_lines ADD CONSTRAINT stock_document_lines_document_id_stock_documents_id_fk FOREIGN KEY (document_id) REFERENCES product.stock_documents (id);
ALTER TABLE product.goods_receipt_lines ADD CONSTRAINT goods_receipt_lines_receipt_id_goods_receipts_id_fk FOREIGN KEY (receipt_id) REFERENCES product.goods_receipts (id);
ALTER TABLE product.goods_receipt_lines ADD CONSTRAINT goods_receipt_lines_request_line_id_purchase_request_lines_id_fk FOREIGN KEY (request_line_id) REFERENCES product.purchase_request_lines (id);
ALTER TABLE product.goods_receipts ADD CONSTRAINT goods_receipts_request_id_purchase_requests_id_fk FOREIGN KEY (request_id) REFERENCES product.purchase_requests (id);
ALTER TABLE product.purchase_request_lines ADD CONSTRAINT purchase_request_lines_request_id_purchase_requests_id_fk FOREIGN KEY (request_id) REFERENCES product.purchase_requests (id);
ALTER TABLE product.purchase_requests ADD CONSTRAINT purchase_requests_supplier_id_suppliers_id_fk FOREIGN KEY (supplier_id) REFERENCES product.suppliers (id);
ALTER TABLE product.supplier_return_lines ADD CONSTRAINT supplier_return_lines_return_id_supplier_returns_id_fk FOREIGN KEY (return_id) REFERENCES product.supplier_returns (id);
ALTER TABLE product.supplier_returns ADD CONSTRAINT supplier_returns_supplier_id_suppliers_id_fk FOREIGN KEY (supplier_id) REFERENCES product.suppliers (id);
