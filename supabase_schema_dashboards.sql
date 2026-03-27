-- SLG Golds Realtime Schema

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. PROFILES (Updates to existing or fresh table)
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    dob DATE,
    age INTEGER,
    place_of_birth TEXT,
    father_name TEXT,
    gender TEXT,
    username TEXT UNIQUE NOT NULL,
    pin_hash TEXT,
    pin_length INTEGER DEFAULT 6,
    pin_type_label TEXT,
    address TEXT,
    aadhaar_number TEXT UNIQUE,
    aadhaar_masked TEXT,
    mobile_number TEXT UNIQUE NOT NULL,
    mobile_verified BOOLEAN DEFAULT false,
    nominee_name TEXT,
    nominee_relationship TEXT,
    role TEXT DEFAULT 'customer' CHECK (role IN ('customer', 'admin')),
    is_suspended BOOLEAN DEFAULT false,
    kyc_verified BOOLEAN DEFAULT false,
    biometric_enabled BOOLEAN DEFAULT false,
    notification_enabled BOOLEAN DEFAULT true,
    member_since DATE DEFAULT current_date,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- 2. SCHEMES
CREATE TABLE IF NOT EXISTS public.schemes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    description TEXT NOT NULL,
    min_amount NUMERIC NOT NULL DEFAULT 100,
    duration_months INTEGER NOT NULL DEFAULT 12,
    bonus_description TEXT,
    metal_type TEXT NOT NULL CHECK (metal_type IN ('gold', 'silver', 'combo')),
    is_active BOOLEAN DEFAULT true,
    is_featured BOOLEAN DEFAULT false,
    is_new BOOLEAN DEFAULT false,
    display_order INTEGER DEFAULT 0,
    created_by UUID REFERENCES auth.users(id),
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- 3. ENROLLMENTS
CREATE TABLE IF NOT EXISTS public.enrollments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    customer_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    scheme_id UUID REFERENCES public.schemes(id) NOT NULL,
    monthly_amount NUMERIC NOT NULL,
    payment_day INTEGER NOT NULL,
    status TEXT DEFAULT 'active' CHECK (status IN ('active', 'completed', 'cancelled')),
    months_paid INTEGER DEFAULT 0,
    consecutive_skips INTEGER DEFAULT 0,
    total_skips INTEGER DEFAULT 0,
    total_gold_grams NUMERIC(10,4) DEFAULT 0,
    total_silver_grams NUMERIC(10,4) DEFAULT 0,
    total_gross_invested NUMERIC DEFAULT 0,
    total_net_invested NUMERIC DEFAULT 0,
    total_gst_paid NUMERIC DEFAULT 0,
    completion_bonus_paid BOOLEAN DEFAULT false,
    enrolled_at TIMESTAMPTZ DEFAULT now(),
    completed_at TIMESTAMPTZ,
    cancelled_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- 4. TRANSACTIONS (Immutable Ledger)
CREATE TABLE IF NOT EXISTS public.transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    enrollment_id UUID REFERENCES public.enrollments(id) ON DELETE RESTRICT,
    customer_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    scheme_id UUID REFERENCES public.schemes(id),
    transaction_type TEXT NOT NULL CHECK (transaction_type IN ('investment', 'bonus', 'refund', 'direct_purchase')),
    gross_amount NUMERIC NOT NULL,
    gst_rate NUMERIC NOT NULL,
    gst_amount NUMERIC NOT NULL,
    net_amount NUMERIC NOT NULL,
    metal_price_per_gram NUMERIC(10,2) NOT NULL,
    grams_purchased NUMERIC(10,4) NOT NULL,
    metal_type TEXT NOT NULL CHECK (metal_type IN ('gold', 'silver')),
    month_number INTEGER,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- 5. GST SETTINGS (Append Only)
CREATE TABLE IF NOT EXISTS public.gst_settings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    rate NUMERIC NOT NULL,
    changed_by UUID REFERENCES auth.users(id),
    reason TEXT,
    effective_from TIMESTAMPTZ DEFAULT now(),
    created_at TIMESTAMPTZ DEFAULT now()
);

-- 6. METAL PRICE CACHE
CREATE TABLE IF NOT EXISTS public.metal_price_cache (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    metal TEXT NOT NULL CHECK (metal IN ('gold', 'silver')),
    price_per_gram_inr NUMERIC(10,2) NOT NULL,
    price_per_troy_oz_inr NUMERIC(10,2),
    open_price_gram NUMERIC(10,2),
    high_price_gram NUMERIC(10,2),
    low_price_gram NUMERIC(10,2),
    prev_close_gram NUMERIC(10,2),
    change_amount NUMERIC(10,2),
    change_percent NUMERIC(10,2),
    fetched_at TIMESTAMPTZ DEFAULT now()
);

-- 7. NOTIFICATIONS
CREATE TABLE IF NOT EXISTS public.notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    customer_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    type TEXT,
    is_read BOOLEAN DEFAULT false,
    deep_link TEXT,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- 8. ADMIN AUDIT LOG
CREATE TABLE IF NOT EXISTS public.admin_audit_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    admin_id UUID REFERENCES auth.users(id) NOT NULL,
    action TEXT NOT NULL,
    target_table TEXT NOT NULL,
    target_id UUID,
    old_values JSONB,
    new_values JSONB,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Setup RLS (Row Level Security)
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.schemes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.enrollments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gst_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.metal_price_cache ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_audit_log ENABLE ROW LEVEL SECURITY;

-- Helper to check if user is admin
CREATE OR REPLACE FUNCTION public.is_admin(user_id UUID) RETURNS BOOLEAN AS $$
  SELECT EXISTS (SELECT 1 FROM public.profiles WHERE id = user_id AND role = 'admin');
$$ LANGUAGE sql SECURITY DEFINER;

-- Profiles Policies
CREATE POLICY "View own profile or admins view all" ON profiles
    FOR SELECT USING (auth.uid() = id OR is_admin(auth.uid()));
CREATE POLICY "Users edit own profile or admins edit all" ON profiles
    FOR UPDATE USING (auth.uid() = id OR is_admin(auth.uid()));

-- Schemes Policies
CREATE POLICY "Anyone can view active schemes" ON schemes
    FOR SELECT USING (is_active = true OR is_admin(auth.uid()));
CREATE POLICY "Only admins can insert schemes" ON schemes
    FOR INSERT WITH CHECK (is_admin(auth.uid()));
CREATE POLICY "Only admins can update schemes" ON schemes
    FOR UPDATE USING (is_admin(auth.uid()));

-- Enrollments Policies
CREATE POLICY "View own enrollments or admins view all" ON enrollments
    FOR SELECT USING (customer_id = auth.uid() OR is_admin(auth.uid()));
CREATE POLICY "Users can create own enrollments" ON enrollments
    FOR INSERT WITH CHECK (customer_id = auth.uid() OR is_admin(auth.uid()));
CREATE POLICY "Only admins can edit enrollments" ON enrollments
    FOR UPDATE USING (is_admin(auth.uid()));

-- Transactions Policies
CREATE POLICY "View own transactions or admins view all" ON transactions
    FOR SELECT USING (customer_id = auth.uid() OR is_admin(auth.uid()));
-- Transactions are append only (insert via edge function usually)
CREATE POLICY "Users can insert transactions" ON transactions
    FOR INSERT WITH CHECK (customer_id = auth.uid() OR is_admin(auth.uid()));

-- GST Settings
CREATE POLICY "Anyone can read GST" ON gst_settings FOR SELECT USING (true);
CREATE POLICY "Admins can insert GST" ON gst_settings FOR INSERT WITH CHECK (is_admin(auth.uid()));

-- Metal Prices
CREATE POLICY "Anyone can read prices" ON metal_price_cache FOR SELECT USING (true);
-- Insert/Update handled by edge function using service_role key

-- Notifications
CREATE POLICY "View own notifications or admins view all" ON notifications
    FOR SELECT USING (customer_id = auth.uid() OR is_admin(auth.uid()));
CREATE POLICY "Users can update own notifications" ON notifications
    FOR UPDATE USING (customer_id = auth.uid());
CREATE POLICY "Admins can insert notifications" ON notifications
    FOR INSERT WITH CHECK (is_admin(auth.uid()));

-- Enable Realtime for all the requested tables!
BEGIN;
  DROP PUBLICATION IF EXISTS supabase_realtime;
  CREATE PUBLICATION supabase_realtime;
COMMIT;
ALTER PUBLICATION supabase_realtime ADD TABLE profiles;
ALTER PUBLICATION supabase_realtime ADD TABLE schemes;
ALTER PUBLICATION supabase_realtime ADD TABLE enrollments;
ALTER PUBLICATION supabase_realtime ADD TABLE transactions;
ALTER PUBLICATION supabase_realtime ADD TABLE metal_price_cache;
ALTER PUBLICATION supabase_realtime ADD TABLE notifications;

-- Insert initial admin user reference
-- Note: User MUST register an account with 'admin@slggolds.com' through Flutter Auth, 
-- and then we manually set 'admin' role, or we create a trigger.
