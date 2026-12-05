-- ============================================================================
-- RunCare MVP — Database Schema (PostgreSQL / Supabase + SQLite/Drift Compatible)
-- Document ID: T05
-- Notes for SQLite/Drift local mapping:
--   - UUID        -> TEXT (UUID v4 generated client-side)
--   - TIMESTAMPTZ -> TEXT (ISO-8601 UTC) or INTEGER (epoch ms)
--   - JSONB       -> TEXT (JSON-encoded string)
--   - BOOLEAN     -> INTEGER (0/1)
--   - RLS policies & triggers below apply to Supabase PostgreSQL only.
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Shared trigger function to auto-update updated_at on PostgreSQL
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- 1. USER PROFILES (M1: Health Profile, HR Zones, Privacy & Disclaimer)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.user_profiles (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                 UUID NOT NULL UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
    display_name            TEXT,
    preferred_language      TEXT NOT NULL DEFAULT 'vi' CHECK (preferred_language IN ('vi', 'en')),
    gender                  TEXT NOT NULL CHECK (gender IN ('male', 'female', 'other')),
    birth_year              INTEGER NOT NULL CHECK (birth_year BETWEEN 1920 AND 2020),
    height_cm               DOUBLE PRECISION NOT NULL CHECK (height_cm BETWEEN 100 AND 250),
    weight_kg               DOUBLE PRECISION NOT NULL CHECK (weight_kg BETWEEN 25 AND 250),
    resting_hr              INTEGER NOT NULL DEFAULT 60 CHECK (resting_hr BETWEEN 30 AND 120),
    -- Cached physiology metrics (recalculated on profile update)
    bmi                     DOUBLE PRECISION,
    bmr_kcal                DOUBLE PRECISION,
    hr_max_tanaka           INTEGER,
    hr_zones_json           JSONB, -- {"z1":[min,max],"z2":[min,max],"z3":[min,max],"z4":[min,max],"z5":[min,max]}
    -- M6: Privacy Zones & Medical Disclaimer
    privacy_zones_json      JSONB NOT NULL DEFAULT '[]'::jsonb, -- [{"label":"Home","lat":10.7,"lng":106.6,"radius_m":300}]
    disclaimer_accepted     BOOLEAN NOT NULL DEFAULT FALSE,
    disclaimer_accepted_at  TIMESTAMPTZ,
    -- Sync metadata
    sync_status             TEXT NOT NULL DEFAULT 'synced' CHECK (sync_status IN ('pending', 'synced', 'failed')),
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_user_profiles_updated_at
    BEFORE UPDATE ON public.user_profiles
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- ============================================================================
-- 2. WEARABLE DEVICES (M2: Aolon Tetra 4 BLE + Apple HealthKit Bridge)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.wearable_devices (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                 UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    device_name             TEXT NOT NULL, -- e.g. 'Aolon Tetra 4'
    brand                   TEXT NOT NULL DEFAULT 'Aolon',
    connection_type         TEXT NOT NULL CHECK (connection_type IN ('ble_direct', 'apple_healthkit')),
    ble_identifier          TEXT,          -- CoreBluetooth peripheral UUID
    supports_hr_service     BOOLEAN NOT NULL DEFAULT TRUE, -- GATT 0x180D
    is_primary              BOOLEAN NOT NULL DEFAULT FALSE,
    last_connected_at       TIMESTAMPTZ,
    sync_status             TEXT NOT NULL DEFAULT 'synced' CHECK (sync_status IN ('pending', 'synced', 'failed')),
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_wearable_devices_user ON public.wearable_devices(user_id);

CREATE TRIGGER trg_wearable_devices_updated_at
    BEFORE UPDATE ON public.wearable_devices
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- ============================================================================
-- 3. SHOES (M6: Shoe Mileage Tracker)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.shoes (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                 UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    brand                   TEXT NOT NULL,
    model                   TEXT NOT NULL,
    nickname                TEXT,
    initial_distance_km     DOUBLE PRECISION NOT NULL DEFAULT 0 CHECK (initial_distance_km >= 0),
    logged_distance_km      DOUBLE PRECISION NOT NULL DEFAULT 0 CHECK (logged_distance_km >= 0),
    max_distance_km         DOUBLE PRECISION NOT NULL DEFAULT 600 CHECK (max_distance_km BETWEEN 200 AND 1500),
    is_default              BOOLEAN NOT NULL DEFAULT FALSE,
    is_retired              BOOLEAN NOT NULL DEFAULT FALSE,
    purchased_at            DATE,
    sync_status             TEXT NOT NULL DEFAULT 'synced' CHECK (sync_status IN ('pending', 'synced', 'failed')),
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at              TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_shoes_user ON public.shoes(user_id);

CREATE TRIGGER trg_shoes_updated_at
    BEFORE UPDATE ON public.shoes
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- ============================================================================
-- 4. RUN SESSIONS (M2 & M3: Core Activity Summary)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.run_sessions (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                 UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    shoe_id                 UUID REFERENCES public.shoes(id) ON DELETE SET NULL,
    wearable_device_id      UUID REFERENCES public.wearable_devices(id) ON DELETE SET NULL,
    title                   TEXT,
    workout_type            TEXT NOT NULL DEFAULT 'easy' CHECK (workout_type IN ('easy', 'recovery', 'tempo', 'intervals', 'long_run', 'race')),
    hr_source               TEXT NOT NULL DEFAULT 'none' CHECK (hr_source IN ('ble_direct', 'apple_healthkit', 'mixed', 'none')),
    started_at              TIMESTAMPTZ NOT NULL,
    ended_at                TIMESTAMPTZ NOT NULL,
    elapsed_seconds         INTEGER NOT NULL CHECK (elapsed_seconds >= 0),
    moving_seconds          INTEGER NOT NULL CHECK (moving_seconds >= 0),
    distance_meters         DOUBLE PRECISION NOT NULL DEFAULT 0 CHECK (distance_meters >= 0),
    avg_pace_sec_per_km     DOUBLE PRECISION,
    avg_cadence_spm         INTEGER,
    elevation_gain_m        DOUBLE PRECISION DEFAULT 0,
    calories_kcal           DOUBLE PRECISION DEFAULT 0,
    avg_hr                  INTEGER,
    max_hr                  INTEGER,
    -- M3: Coaching Analytics
    hr_zone_seconds_json    JSONB, -- {"z1":120,"z2":1400,"z3":200,"z4":0,"z5":0}
    trimp_load              DOUBLE PRECISION DEFAULT 0,
    cardiac_drift_pct       DOUBLE PRECISION, -- % decoupling between 1st & 2nd half
    cardiac_drift_flag      BOOLEAN NOT NULL DEFAULT FALSE,
    rpe_score               INTEGER CHECK (rpe_score BETWEEN 1 AND 10),
    notes                   TEXT,
    sync_status             TEXT NOT NULL DEFAULT 'synced' CHECK (sync_status IN ('pending', 'synced', 'failed')),
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at              TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_run_sessions_user_started ON public.run_sessions(user_id, started_at DESC);

CREATE TRIGGER trg_run_sessions_updated_at
    BEFORE UPDATE ON public.run_sessions
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- ============================================================================
-- 5. GPS POINTS (M2: Raw & Kalman-Filtered Trackpoints)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.gps_points (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id              UUID NOT NULL REFERENCES public.run_sessions(id) ON DELETE CASCADE,
    user_id                 UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    seq_index               INTEGER NOT NULL,
    recorded_at             TIMESTAMPTZ NOT NULL,
    latitude                DOUBLE PRECISION NOT NULL,
    longitude               DOUBLE PRECISION NOT NULL,
    altitude_m              DOUBLE PRECISION,
    accuracy_m              DOUBLE PRECISION,
    speed_mps               DOUBLE PRECISION,
    is_filtered             BOOLEAN NOT NULL DEFAULT TRUE, -- TRUE = post-Kalman smoothed
    is_masked_privacy       BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE INDEX IF NOT EXISTS idx_gps_points_session_seq ON public.gps_points(session_id, seq_index);
CREATE INDEX IF NOT EXISTS idx_gps_points_user ON public.gps_points(user_id);

-- ============================================================================
-- 6. HEART RATE POINTS (M2: Time-Series HR from BLE 0x180D or HealthKit)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.heart_rate_points (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id              UUID NOT NULL REFERENCES public.run_sessions(id) ON DELETE CASCADE,
    user_id                 UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    recorded_at             TIMESTAMPTZ NOT NULL,
    bpm                     INTEGER NOT NULL CHECK (bpm BETWEEN 30 AND 240),
    hr_zone                 INTEGER CHECK (hr_zone BETWEEN 1 AND 5),
    source                  TEXT NOT NULL CHECK (source IN ('ble_direct', 'apple_healthkit'))
);

CREATE INDEX IF NOT EXISTS idx_hr_points_session_time ON public.heart_rate_points(session_id, recorded_at);
CREATE INDEX IF NOT EXISTS idx_hr_points_user ON public.heart_rate_points(user_id);

-- ============================================================================
-- 7. COACHING RECOMMENDATIONS (M3: 80/20, ACWR, Cardiac Drift & Daily Plan)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.coaching_recommendations (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                 UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    generated_for_date      DATE NOT NULL,
    easy_ratio_pct          DOUBLE PRECISION, -- Target >= 80%
    hard_ratio_pct          DOUBLE PRECISION, -- Target <= 20%
    acute_load_7d           DOUBLE PRECISION,
    chronic_load_28d        DOUBLE PRECISION,
    acwr_ratio              DOUBLE PRECISION,
    acwr_status             TEXT CHECK (acwr_status IN ('undertraining', 'optimal', 'caution', 'high_risk')),
    suggested_workout_type  TEXT NOT NULL CHECK (suggested_workout_type IN ('rest', 'recovery', 'easy', 'tempo', 'intervals', 'long_run')),
    target_duration_min     INTEGER,
    target_hr_zone          INTEGER CHECK (target_hr_zone BETWEEN 1 AND 5),
    title_en                TEXT NOT NULL,
    title_vi                TEXT NOT NULL,
    rationale_en            TEXT NOT NULL,
    rationale_vi            TEXT NOT NULL,
    is_dismissed            BOOLEAN NOT NULL DEFAULT FALSE,
    sync_status             TEXT NOT NULL DEFAULT 'synced' CHECK (sync_status IN ('pending', 'synced', 'failed')),
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, generated_for_date)
);

CREATE INDEX IF NOT EXISTS idx_coaching_recs_user_date ON public.coaching_recommendations(user_id, generated_for_date DESC);

CREATE TRIGGER trg_coaching_recs_updated_at
    BEFORE UPDATE ON public.coaching_recommendations
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- ============================================================================
-- 8. KNOWLEDGE ARTICLES (M4 Academy & M5 Injury Reference — Bilingual EN/VI)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.knowledge_articles (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    slug                    TEXT NOT NULL UNIQUE,
    category                TEXT NOT NULL CHECK (category IN ('technique', 'injury', 'recovery', 'physiology')),
    body_region             TEXT CHECK (body_region IN ('anterior_knee', 'lateral_knee', 'shin', 'achilles', 'plantar_foot', NULL)),
    title_en                TEXT NOT NULL,
    title_vi                TEXT NOT NULL,
    summary_en              TEXT NOT NULL,
    summary_vi              TEXT NOT NULL,
    content_md_en           TEXT NOT NULL,
    content_md_vi           TEXT NOT NULL,
    red_flags_en            JSONB NOT NULL DEFAULT '[]'::jsonb,
    red_flags_vi            JSONB NOT NULL DEFAULT '[]'::jsonb,
    audio_cue_en            TEXT, -- Optional TTS cue script for M4
    audio_cue_vi            TEXT,
    medical_sources_json    JSONB NOT NULL DEFAULT '[]'::jsonb, -- [{"org":"BJSM","title":"...","year":2020,"url":"..."}]
    sort_order              INTEGER NOT NULL DEFAULT 0,
    is_published            BOOLEAN NOT NULL DEFAULT TRUE,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_knowledge_category ON public.knowledge_articles(category, sort_order);

CREATE TRIGGER trg_knowledge_articles_updated_at
    BEFORE UPDATE ON public.knowledge_articles
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- ============================================================================
-- 9. INJURY LOGS (M5: User Pain Tracking & Red Flag Triage History)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.injury_logs (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                 UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    session_id              UUID REFERENCES public.run_sessions(id) ON DELETE SET NULL,
    article_id              UUID REFERENCES public.knowledge_articles(id) ON DELETE SET NULL,
    body_region             TEXT NOT NULL CHECK (body_region IN ('anterior_knee', 'lateral_knee', 'shin', 'achilles', 'plantar_foot', 'other')),
    side                    TEXT NOT NULL DEFAULT 'both' CHECK (side IN ('left', 'right', 'both')),
    pain_vas_score          INTEGER NOT NULL CHECK (pain_vas_score BETWEEN 1 AND 10),
    red_flags_triggered     BOOLEAN NOT NULL DEFAULT FALSE,
    red_flags_selected_json JSONB NOT NULL DEFAULT '[]'::jsonb,
    status                  TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'recovering', 'resolved')),
    notes                   TEXT,
    logged_at               TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    resolved_at             TIMESTAMPTZ,
    sync_status             TEXT NOT NULL DEFAULT 'synced' CHECK (sync_status IN ('pending', 'synced', 'failed')),
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at              TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_injury_logs_user_logged ON public.injury_logs(user_id, logged_at DESC);

CREATE TRIGGER trg_injury_logs_updated_at
    BEFORE UPDATE ON public.injury_logs
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- ============================================================================
-- 10. ROW LEVEL SECURITY (RLS) POLICIES FOR SUPABASE
-- ============================================================================
ALTER TABLE public.user_profiles            ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wearable_devices         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shoes                    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.run_sessions             ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gps_points               ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.heart_rate_points        ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.coaching_recommendations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.knowledge_articles       ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.injury_logs              ENABLE ROW LEVEL SECURITY;

-- User-owned tables: strict owner-only CRUD via auth.uid() = user_id
CREATE POLICY "user_profiles_owner_all" ON public.user_profiles
    FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "wearable_devices_owner_all" ON public.wearable_devices
    FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "shoes_owner_all" ON public.shoes
    FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "run_sessions_owner_all" ON public.run_sessions
    FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "gps_points_owner_all" ON public.gps_points
    FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "heart_rate_points_owner_all" ON public.heart_rate_points
    FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "coaching_recommendations_owner_all" ON public.coaching_recommendations
    FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "injury_logs_owner_all" ON public.injury_logs
    FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- Public read-only access to published bilingual knowledge articles
CREATE POLICY "knowledge_articles_public_read" ON public.knowledge_articles
    FOR SELECT USING (is_published = TRUE);
