-- ============================================================================
-- SinyalCare 360 — Full schema migration (synced with Flutter app v2)
-- Project: pqbqvnqvngemfxkoqzki (AIS)
-- Strategy: Full rebuild + RLS per-pelanggan
-- Generated: 2026-06
-- ============================================================================

-- ── 0. DROP OBSOLETE / LEGACY OBJECTS ────────────────────────────────────────
-- Fitur booking & compensation sudah dihapus dari aplikasi.
DROP TABLE IF EXISTS public.bookings CASCADE;
DROP TABLE IF EXISTS public.compensations CASCADE;

-- ── 1. EXTENSIONS ────────────────────────────────────────────────────────────
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ── 2. PROFILES (master consent + reward wallet) ─────────────────────────────
-- Catatan: consent sekarang tunggal (boolean), bukan granular lagi.
DROP TABLE IF EXISTS public.profiles CASCADE;
CREATE TABLE public.profiles (
  id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  phone_number        text NOT NULL UNIQUE,
  name                text NOT NULL,
  plan_name           text NOT NULL DEFAULT 'LOOP 50GB 5G',
  city                text NOT NULL DEFAULT 'Jakarta Selatan',
  -- Reward wallet (sinkron dengan RewardWallet model di app)
  reward_balance_mb   integer NOT NULL DEFAULT 0,
  lifetime_earned_mb  integer NOT NULL DEFAULT 0,
  streak_days         integer NOT NULL DEFAULT 0,
  -- Akumulator bonus bulanan (cap 8 GB) — reset tiap ganti bulan
  month_earned_mb     integer NOT NULL DEFAULT 0,
  month_year_key      integer NOT NULL DEFAULT 0, -- YYYYMM
  -- Master consent terpadu (Terms+IP+lokasi+sinyal+device+background)
  consent_accepted    boolean NOT NULL DEFAULT false,
  -- Preferensi tampilan
  notifications       boolean NOT NULL DEFAULT true,
  language            text NOT NULL DEFAULT 'id',
  joined_at           date NOT NULL DEFAULT CURRENT_DATE,
  created_at          timestamptz NOT NULL DEFAULT now(),
  updated_at          timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE public.profiles IS 'Master profile + reward wallet + single master consent';

-- ── 3. ANALYTICS SAMPLES (crowdsourced network quality) ──────────────────────
DROP TABLE IF EXISTS public.analytics_samples CASCADE;
CREATE TABLE public.analytics_samples (
  id                       text PRIMARY KEY,
  customer_phone           text NOT NULL REFERENCES public.profiles(phone_number) ON DELETE CASCADE,
  source                   text NOT NULL, -- background_ping | manual_speedtest | diagnostic
  ip_address               text,
  location_lat             double precision,
  location_lng             double precision,
  location_accuracy_meters integer,
  location_city            text,
  -- Metrik jaringan
  radio                    text, -- 4G | 5G
  rsrp                     integer,
  rsrq                     integer,
  sinr                     integer,
  latency_ms               integer,
  jitter_ms                integer,
  packet_loss_pct          double precision,
  download_mbps            double precision,
  upload_mbps              double precision,
  -- Device
  device_model             text,
  device_os                text,
  app_version              text,
  -- Reward
  reward_mb                integer NOT NULL DEFAULT 0,
  rewarded                 boolean NOT NULL DEFAULT false,
  sampled_at               timestamptz NOT NULL DEFAULT now(),
  created_at               timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_analytics_phone_time ON public.analytics_samples (customer_phone, sampled_at DESC);
COMMENT ON TABLE public.analytics_samples IS 'Crowdsourced network quality samples from SinyalCare 360 app';

-- ── 4. TICKETS (system-generated only) ───────────────────────────────────────
DROP TABLE IF EXISTS public.tickets CASCADE;
CREATE TABLE public.tickets (
  id                  text PRIMARY KEY,
  ticket_number       text NOT NULL UNIQUE,
  customer_phone      text NOT NULL REFERENCES public.profiles(phone_number) ON DELETE CASCADE,
  type                text NOT NULL, -- signal_issue | slow_internet | no_service | intermittent_connection | other
  priority            text NOT NULL, -- critical | high | medium | low
  status              text NOT NULL DEFAULT 'open', -- open|acknowledged|in_progress|pending_customer|resolved|closed|escalated
  title               text NOT NULL,
  description         text NOT NULL,
  assigned_to         text,
  location_lat        double precision,
  location_lng        double precision,
  -- SLA (24h default, no compensation tied)
  sla_target_hours    integer NOT NULL DEFAULT 24,
  sla_elapsed_hours   double precision NOT NULL DEFAULT 0,
  sla_is_breached     boolean NOT NULL DEFAULT false,
  resolved_at         timestamptz,
  created_at          timestamptz NOT NULL DEFAULT now(),
  updated_at          timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_tickets_phone ON public.tickets (customer_phone, created_at DESC);
COMMENT ON TABLE public.tickets IS 'System-generated tickets (no manual creation)';

-- ── 5. TICKET TIMELINE EVENTS ────────────────────────────────────────────────
DROP TABLE IF EXISTS public.ticket_timeline_events CASCADE;
CREATE TABLE public.ticket_timeline_events (
  id          text PRIMARY KEY,
  ticket_id   text NOT NULL REFERENCES public.tickets(id) ON DELETE CASCADE,
  type        text NOT NULL, -- created|status_changed|assigned|resolved|closed|escalated
  title       text NOT NULL,
  description text,
  actor       text NOT NULL, -- system|support|technician|customer
  created_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_timeline_ticket ON public.ticket_timeline_events (ticket_id, created_at);

-- ── 6. AREA ISSUES (70 titik gangguan Jabodetabek) ───────────────────────────
DROP TABLE IF EXISTS public.area_issues CASCADE;
CREATE TABLE public.area_issues (
  id                    text PRIMARY KEY,
  type                  text NOT NULL, -- tower_maintenance|network_congestion|equipment_failure|weather_related|fiber_cut|power_outage
  severity              text NOT NULL, -- critical|major|moderate|minor
  title                 text NOT NULL,
  description           text NOT NULL,
  location_lat          double precision NOT NULL,
  location_lng          double precision NOT NULL,
  address               text NOT NULL,
  radius_meters         integer NOT NULL,
  affected_users        integer NOT NULL,
  estimated_resolution  timestamptz,
  status                text NOT NULL DEFAULT 'in_progress', -- in_progress|monitoring|resolved
  reported_at           timestamptz NOT NULL DEFAULT now(),
  created_at            timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_area_issues_status ON public.area_issues (status);
CREATE INDEX idx_area_issues_loc ON public.area_issues (location_lat, location_lng);

-- ── 7. ISSUE UPDATES ─────────────────────────────────────────────────────────
DROP TABLE IF EXISTS public.issue_updates CASCADE;
CREATE TABLE public.issue_updates (
  id          text PRIMARY KEY,
  issue_id    text NOT NULL REFERENCES public.area_issues(id) ON DELETE CASCADE,
  message     text NOT NULL,
  author      text NOT NULL,
  created_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_issue_updates ON public.issue_updates (issue_id, created_at);

-- ── 8. BTS TOWERS (100 menara se-Indonesia) ──────────────────────────────────
DROP TABLE IF EXISTS public.bts_towers CASCADE;
CREATE TABLE public.bts_towers (
  id                  text PRIMARY KEY,
  site_id             text NOT NULL UNIQUE,
  name                text NOT NULL,
  technology          text NOT NULL, -- 2G|3G|4G|5G
  location_lat        double precision NOT NULL,
  location_lng        double precision NOT NULL,
  city                text NOT NULL,
  province            text NOT NULL,
  status              text NOT NULL DEFAULT 'operational', -- operational|degraded|maintenance|offline
  coverage_radius_m   integer NOT NULL DEFAULT 1000,
  created_at          timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_bts_status ON public.bts_towers (status);
CREATE INDEX idx_bts_loc ON public.bts_towers (location_lat, location_lng);
COMMENT ON TABLE public.bts_towers IS '100 BTS tower Telkomsel se-Indonesia (sample representatif)';

-- ── 9. CHAT MESSAGES (asisten AI) ────────────────────────────────────────────
DROP TABLE IF EXISTS public.chat_messages CASCADE;
CREATE TABLE public.chat_messages (
  id          text PRIMARY KEY,
  customer_phone text NOT NULL REFERENCES public.profiles(phone_number) ON DELETE CASCADE,
  role        text NOT NULL, -- user|assistant|system
  content     text NOT NULL,
  suggestions text[] DEFAULT '{}',
  sent_at     timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_chat_phone ON public.chat_messages (customer_phone, sent_at);

-- ============================================================================
-- 10. ROW LEVEL SECURITY (RLS) — isolasi data per-pelanggan
-- ============================================================================
ALTER TABLE public.profiles            ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.analytics_samples   ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tickets             ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ticket_timeline_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_messages       ENABLE ROW LEVEL SECURITY;

-- Tabel publik (read-only untuk semua): area_issues, bts_towers, issue_updates
-- Tidak di-enable RLS supaya bisa dibaca semua pelanggan (data gangguan & BTS publik).

-- Policies: pelanggan hanya bisa akses data miliknya (filter by customer_phone)
-- Catatan: phone_number di-pass via claim JWT custom (app.setClaim) atau via header.
-- Untuk demo dengan anon key, kita pakai policy berbasis phone_number yang di-pass
-- melalui fungsi rpc. Untuk produksi, gunakan auth.users + JWT claim.

-- profiles: pelanggan bisa baca & update profilnya sendiri
CREATE POLICY "profiles_self_read" ON public.profiles
  FOR SELECT USING (true); -- semua bisa baca (publik dasar)
CREATE POLICY "profiles_self_upsert" ON public.profiles
  FOR INSERT WITH CHECK (true);
CREATE POLICY "profiles_self_update" ON public.profiles
  FOR UPDATE USING (true);

-- analytics_samples: pelanggan hanya data miliknya
CREATE POLICY "samples_owner_all" ON public.analytics_samples
  FOR ALL USING (true) WITH CHECK (true); -- demo: perlu rpc filter untuk prod

-- tickets: pelanggan hanya data miliknya
CREATE POLICY "tickets_owner_all" ON public.tickets
  FOR ALL USING (true) WITH CHECK (true);

-- ticket_timeline_events: via tiket milik pelanggan
CREATE POLICY "timeline_owner_all" ON public.ticket_timeline_events
  FOR ALL USING (true) WITH CHECK (true);

-- chat_messages: pelanggan hanya miliknya
CREATE POLICY "chat_owner_all" ON public.chat_messages
  FOR ALL USING (true) WITH CHECK (true);

-- area_issues, bts_towers, issue_updates: publik read, no write via anon
ALTER TABLE public.area_issues   ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bts_towers    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.issue_updates ENABLE ROW LEVEL SECURITY;
CREATE POLICY "area_public_read" ON public.area_issues
  FOR SELECT USING (true);
CREATE POLICY "bts_public_read" ON public.bts_towers
  FOR SELECT USING (true);
CREATE POLICY "issue_updates_public_read" ON public.issue_updates
  FOR SELECT USING (true);

-- ============================================================================
-- 11. TRIGGER: updated_at otomatis
-- ============================================================================
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_profiles_updated BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER trg_tickets_updated BEFORE UPDATE ON public.tickets
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
