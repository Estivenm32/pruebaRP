-- Radiopolis: propuesta de esquema PostgreSQL/Supabase, no desplegada.
-- Ejecutar como propietario en un proyecto de desarrollo vacío.
-- Esquema privado: acceso de usuarios por backend, no por Data API directa.
BEGIN;
CREATE SCHEMA radiopolis;
REVOKE ALL ON SCHEMA radiopolis FROM PUBLIC, anon, authenticated;
SET LOCAL search_path = radiopolis, public;
CREATE TABLE areas (id smallint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, code text UNIQUE NOT NULL, name text NOT NULL);
INSERT INTO areas(code,name) VALUES ('COMERCIAL','Comercial'),('PAUTA','Pauta'),('BTL','BTL'),('TECNICA','Técnica'),('RADIO','Radio'),('DIGITAL','Digital');
CREATE TABLE profiles (id uuid PRIMARY KEY REFERENCES auth.users(id), display_name text NOT NULL, active boolean NOT NULL DEFAULT false);
CREATE TABLE user_areas (user_id uuid REFERENCES profiles(id), area_id smallint REFERENCES areas(id), PRIMARY KEY(user_id,area_id));
CREATE TABLE clients (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), name text NOT NULL, tax_id text UNIQUE);
CREATE TABLE events (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), name text NOT NULL, city text, location text, start_date date, end_date date, starts_at timestamptz, status text NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','planning','preparing','ready','running','finished','cancelled')), created_by uuid NOT NULL REFERENCES profiles(id), created_at timestamptz NOT NULL DEFAULT now(), CHECK(end_date >= start_date));
CREATE TABLE event_clients (event_id uuid REFERENCES events(id), client_id uuid REFERENCES clients(id), PRIMARY KEY(event_id,client_id));
CREATE TABLE event_areas (event_id uuid REFERENCES events(id), area_id smallint REFERENCES areas(id), owner_id uuid, status text NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','preparing','blocked','ready','not_applicable')), PRIMARY KEY(event_id,area_id), FOREIGN KEY(owner_id,area_id) REFERENCES user_areas(user_id,area_id));
CREATE TABLE advertising_orders (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), order_number text UNIQUE NOT NULL CHECK(order_number=btrim(order_number) AND order_number=upper(order_number) AND order_number<>''), client_id uuid NOT NULL REFERENCES clients(id), event_id uuid REFERENCES events(id), created_at timestamptz NOT NULL DEFAULT now(), FOREIGN KEY(event_id,client_id) REFERENCES event_clients(event_id,client_id));
CREATE TABLE documents (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), kind text NOT NULL CHECK(kind IN ('op','btl_quote','customer_order','other')), storage_key text UNIQUE NOT NULL, sha256 text UNIQUE NOT NULL CHECK(sha256 ~ '^[0-9a-f]{64}$'), original_name text NOT NULL, uploaded_by uuid NOT NULL REFERENCES profiles(id), uploaded_at timestamptz NOT NULL DEFAULT now(), status text NOT NULL DEFAULT 'uploaded' CHECK(status IN ('uploaded','processing','review','validated','rejected','error')));
CREATE TABLE event_documents (event_id uuid REFERENCES events(id), document_id uuid REFERENCES documents(id), PRIMARY KEY(event_id,document_id));
CREATE TABLE extraction_jobs (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), document_id uuid NOT NULL REFERENCES documents(id), status text NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','running','review','failed','completed')), attempts integer NOT NULL DEFAULT 0 CHECK(attempts>=0), model_name text, prompt_version text, schema_version text, raw_result jsonb, error_code text, created_at timestamptz NOT NULL DEFAULT now(), finished_at timestamptz);
CREATE TABLE order_versions (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), order_id uuid NOT NULL REFERENCES advertising_orders(id), document_id uuid NOT NULL UNIQUE REFERENCES documents(id), version_number integer NOT NULL CHECK(version_number>0), status text NOT NULL DEFAULT 'review' CHECK(status IN ('review','current','superseded','rejected')), issued_at date, period_start date, period_end date, agency_name text, reported_tax_id text, customer_order_number text, observations text, approved_by uuid REFERENCES profiles(id), approved_at timestamptz, UNIQUE(order_id,version_number), CHECK(period_end>=period_start), CHECK(status NOT IN ('current','superseded') OR (approved_by IS NOT NULL AND approved_at IS NOT NULL)));
CREATE UNIQUE INDEX one_current_order_version ON order_versions(order_id) WHERE status='current';
CREATE TABLE order_items (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), version_id uuid NOT NULL REFERENCES order_versions(id), line_number integer NOT NULL CHECK(line_number>0), media text NOT NULL, program text, format text NOT NULL, quantity integer NOT NULL CHECK(quantity>=0), duration_seconds integer CHECK(duration_seconds>=0), UNIQUE(version_id,line_number));
CREATE TABLE order_item_financials (item_id uuid PRIMARY KEY REFERENCES order_items(id), unit_price numeric(18,2) CHECK(unit_price>=0), total_before_discount numeric(18,2), discount_pct numeric(7,4) CHECK(discount_pct BETWEEN 0 AND 100), gross_amount numeric(18,2), agency_pct numeric(7,4) CHECK(agency_pct BETWEEN 0 AND 100), net_amount numeric(18,2));
CREATE TABLE order_version_financials (version_id uuid PRIMARY KEY REFERENCES order_versions(id), currency char(3) NOT NULL DEFAULT 'COP', gross_subtotal numeric(18,2), net_subtotal numeric(18,2), tax_amount numeric(18,2), declared_total numeric(18,2));
CREATE TABLE requirements (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), event_id uuid NOT NULL REFERENCES events(id), source_document_id uuid REFERENCES documents(id), source_item_id uuid REFERENCES order_items(id), title text NOT NULL, description text, critical boolean NOT NULL DEFAULT false, status text NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','confirmed','cancelled')), created_by uuid NOT NULL REFERENCES profiles(id), UNIQUE(id,event_id));
CREATE TABLE tasks (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), event_id uuid NOT NULL, area_id smallint NOT NULL, requirement_id uuid, assigned_to uuid, title text NOT NULL, due_at timestamptz, status text NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','in_progress','blocked','done','cancelled')), critical boolean NOT NULL DEFAULT false, FOREIGN KEY(event_id,area_id) REFERENCES event_areas(event_id,area_id), FOREIGN KEY(requirement_id,event_id) REFERENCES requirements(id,event_id), FOREIGN KEY(assigned_to,area_id) REFERENCES user_areas(user_id,area_id));
CREATE TABLE communications (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), event_id uuid NOT NULL, area_id smallint NOT NULL, version_id uuid REFERENCES order_versions(id), recipient_id uuid NOT NULL, payload jsonb NOT NULL, dedupe_key text UNIQUE NOT NULL, status text NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','sent','failed','superseded')), created_at timestamptz NOT NULL DEFAULT now(), sent_at timestamptz, FOREIGN KEY(event_id,area_id) REFERENCES event_areas(event_id,area_id), FOREIGN KEY(recipient_id,area_id) REFERENCES user_areas(user_id,area_id), UNIQUE(id,recipient_id));
CREATE TABLE acknowledgments (communication_id uuid PRIMARY KEY, user_id uuid NOT NULL, acknowledged_at timestamptz NOT NULL DEFAULT now(), FOREIGN KEY(communication_id,user_id) REFERENCES communications(id,recipient_id));
CREATE TABLE audit_log (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, actor_id uuid REFERENCES profiles(id), actor_type text NOT NULL CHECK(actor_type IN ('user','system')), entity_type text NOT NULL, entity_id uuid NOT NULL, action text NOT NULL, changes jsonb, created_at timestamptz NOT NULL DEFAULT now(), CHECK(actor_type<>'user' OR actor_id IS NOT NULL));
CREATE TABLE outbox (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), event_type text NOT NULL, entity_id uuid NOT NULL, dedupe_key text UNIQUE NOT NULL, payload jsonb NOT NULL, status text NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','processing','done','failed')), attempts integer NOT NULL DEFAULT 0 CHECK(attempts>=0), available_at timestamptz NOT NULL DEFAULT now(), lease_until timestamptz, created_at timestamptz NOT NULL DEFAULT now());
CREATE INDEX events_dates_idx ON events(start_date,status);
CREATE INDEX orders_event_idx ON advertising_orders(event_id);
CREATE INDEX orders_client_idx ON advertising_orders(client_id);
CREATE INDEX tasks_event_area_idx ON tasks(event_id,area_id,status);
CREATE INDEX tasks_due_idx ON tasks(due_at) WHERE status NOT IN ('done','cancelled');
CREATE INDEX communications_recipient_idx ON communications(recipient_id,status);
CREATE INDEX communications_version_idx ON communications(version_id);
CREATE INDEX outbox_pending_idx ON outbox(available_at) WHERE status IN ('pending','processing');
CREATE INDEX extraction_document_idx ON extraction_jobs(document_id);
CREATE INDEX audit_entity_idx ON audit_log(entity_type,entity_id,created_at);
-- Defense in depth: no direct grants/policies for browser users.
-- Backend roles, RLS policies or narrowly scoped RPCs must be added before production.
DO $$ DECLARE t record; BEGIN FOR t IN SELECT tablename FROM pg_tables WHERE schemaname='radiopolis' LOOP EXECUTE format('ALTER TABLE radiopolis.%I ENABLE ROW LEVEL SECURITY',t.tablename); END LOOP; END $$;
REVOKE ALL ON ALL TABLES IN SCHEMA radiopolis FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA radiopolis FROM PUBLIC, anon, authenticated;
COMMIT;
-- Pending: private Storage bucket/policies, least-privilege backend roles and grants,
-- transactional approval/publication/association functions, immutable audit controls,
-- document and communication cross-entity checks, state transitions, test fixtures.
-- This is a baseline DDL, not a complete production security implementation.
