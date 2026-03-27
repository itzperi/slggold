-- Run this FIRST in Supabase SQL Editor
-- Drop and recreate to ensure clean state

DROP TABLE IF EXISTS public.profiles CASCADE;

CREATE TABLE public.profiles (
  -- ── PRIMARY KEY ──────────────────────────────────────────────────────────
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,

  -- ── STEP 1 FIELDS (Personal Details) ────────────────────────────────────
  full_name             TEXT NOT NULL,
  dob                   DATE NOT NULL,
  age                   INTEGER NOT NULL,           -- auto-calculated from DOB, stored
  place_of_birth        TEXT NOT NULL,
  father_name           TEXT NOT NULL,
  gender                TEXT NOT NULL CHECK (gender IN ('male','female','other')),

  -- ── STEP 2 FIELDS (Account Setup) ────────────────────────────────────────
  username              TEXT NOT NULL UNIQUE,
  -- NOTE: password is stored in Supabase Auth (auth.users) — NOT here
  -- We store the hash only for PIN, never for password
  pin_hash              TEXT NOT NULL,              -- SHA-256 hash of PIN
  pin_length            INTEGER NOT NULL DEFAULT 6, -- 4 or 6
  pin_type_label        TEXT NOT NULL DEFAULT '6-Digit', -- "4-Digit" or "6-Digit"

  -- ── STEP 3 FIELDS (Identity Verification) ────────────────────────────────
  address               TEXT NOT NULL,
  aadhaar_number        TEXT NOT NULL,              -- stored as entered (12 digits)
  aadhaar_masked        TEXT NOT NULL,              -- "XXXX XXXX 1234" for display
  mobile_number         TEXT NOT NULL UNIQUE,
  mobile_verified       BOOLEAN NOT NULL DEFAULT false, -- true after OTP verified

  -- ── NOMINEE FIELDS ────────────────────────────────────────────────────────
  nominee_name          TEXT NOT NULL DEFAULT '',
  nominee_relationship  TEXT NOT NULL DEFAULT '',

  -- ── SYSTEM FIELDS ─────────────────────────────────────────────────────────
  role                  TEXT NOT NULL DEFAULT 'customer' CHECK (role IN ('customer','admin')),
  is_suspended          BOOLEAN NOT NULL DEFAULT false,
  kyc_verified          BOOLEAN NOT NULL DEFAULT false,
  biometric_enabled     BOOLEAN NOT NULL DEFAULT false,
  biometric_type        TEXT,                       -- 'touchId' | 'faceId' | null
  notification_enabled  BOOLEAN NOT NULL DEFAULT true,
  profile_photo_url     TEXT,
  member_since          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Auto-update updated_at
CREATE OR REPLACE FUNCTION fn_touch_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN NEW.updated_at = NOW(); RETURN NEW; END;
$$;

CREATE TRIGGER trg_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION fn_touch_updated_at();

-- Indexes for fast lookups
CREATE INDEX idx_profiles_username ON public.profiles(username);
CREATE INDEX idx_profiles_mobile   ON public.profiles(mobile_number);
CREATE INDEX idx_profiles_role     ON public.profiles(role);

-- Enable RLS
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Policies
CREATE POLICY "user_sees_own_profile"
  ON public.profiles FOR SELECT
  USING (auth.uid() = id OR EXISTS (
    SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin'
  ));

CREATE POLICY "user_inserts_own_profile"
  ON public.profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

CREATE POLICY "user_updates_own_profile"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- Verify table created
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'profiles' AND table_schema = 'public'
ORDER BY ordinal_position;
