-- ============================================================================
-- BREWWHILE - SUPABASE INITIALIZATION SCRIPT (DDL + RLS + TRIGGER + SEED)
-- Target: PostgreSQL (Supabase SQL Editor)
-- Version: 1.0 (Aligned with BREWWHILE_BRD_FINAL.md v2.1)
-- ============================================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE SCHEMA IF NOT EXISTS development;

-- ============================================================================
-- 1. MASTER ORIGINS (34 NUSANTARA + 15 WORLD BEAN BELT)
-- ============================================================================
CREATE TABLE IF NOT EXISTS development.master_origins (
  id TEXT PRIMARY KEY, -- '1'..'34' for Nusantara, 'W1'..'W15' for World
  origin_type TEXT NOT NULL CHECK (origin_type IN ('nusantara', 'international')),
  origin_name TEXT NOT NULL,
  region_or_province TEXT NOT NULL,
  island_or_continent TEXT NOT NULL,
  country_name TEXT NOT NULL DEFAULT 'Indonesia',
  flag_emoji TEXT NOT NULL DEFAULT '🇮🇩',
  min_elevation_masl INT,
  max_elevation_masl INT,
  map_x_pct NUMERIC(5,2) NOT NULL, -- 0.00 to 100.00
  map_y_pct NUMERIC(5,2) NOT NULL  -- 0.00 to 100.00
);

-- ============================================================================
-- 2. PROFILES & SUBSCRIPTION STATE
-- ============================================================================
CREATE TABLE IF NOT EXISTS development.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username TEXT UNIQUE NOT NULL,
  full_name TEXT NOT NULL,
  avatar_url TEXT,
  primary_role TEXT NOT NULL DEFAULT 'brewer' CHECK (primary_role IN ('brewer', 'roaster', 'farmer')),
  enable_brewer_mode BOOLEAN DEFAULT TRUE,
  preferred_grinder TEXT DEFAULT 'Timemore C2',
  preferred_dripper TEXT DEFAULT 'Hario V60 02',
  subscription_tier TEXT DEFAULT 'free' CHECK (subscription_tier IN ('free', 'weekly_pass', 'monthly_pro', 'annual_pro', 'lifetime')),
  subscription_expires_at TIMESTAMPTZ,
  ai_monthly_quota_used INT DEFAULT 0,
  ai_quota_reset_at TIMESTAMPTZ DEFAULT (date_trunc('month', NOW()) + INTERVAL '1 month'),
  token_quota_remaining INT DEFAULT 0,
  is_lifetime_founder BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- 3. FARMER LOTS (LINI 3 - TRACEABILITY)
-- ============================================================================
CREATE TABLE IF NOT EXISTS development.farmer_lots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  farmer_id UUID REFERENCES development.profiles(id) ON DELETE CASCADE,
  lot_code TEXT UNIQUE NOT NULL,
  origin_name TEXT NOT NULL,
  region TEXT NOT NULL,
  elevation_masl INT NOT NULL,
  process_type TEXT NOT NULL,
  moisture_rate NUMERIC(4,2),
  harvest_date DATE,
  q_score NUMERIC(4,2),
  stock_kg INT,
  weather_log JSONB,
  photo_url TEXT,
  sync_status TEXT DEFAULT 'synced',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- 4. ROASTER BATCHES (LINI 2 - GROWTH ENGINE & SEEDED CATALOG)
-- ============================================================================
CREATE TABLE IF NOT EXISTS development.roaster_batches (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  roaster_id UUID REFERENCES development.profiles(id) ON DELETE SET NULL,
  linked_lot_id UUID REFERENCES development.farmer_lots(id),
  roaster_name TEXT NOT NULL,
  batch_name TEXT NOT NULL,
  origin_id TEXT REFERENCES development.master_origins(id),
  origin_name TEXT NOT NULL,
  country_name TEXT DEFAULT 'Indonesia',
  roast_profile TEXT NOT NULL,
  agtron_number INT,
  roast_date DATE,
  dialin_grind_clicks INT DEFAULT 14,
  dialin_ratio TEXT DEFAULT '1:15',
  dialin_temp INT DEFAULT 90,
  tasting_notes TEXT[],
  tokopedia_url TEXT,
  shopee_url TEXT,
  qr_code_slug TEXT UNIQUE,
  is_verified_partner BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- 5. USER BEAN VAULT (LINI 1 - ACTIVE STOCK)
-- ============================================================================
CREATE TABLE IF NOT EXISTS development.user_beans (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES development.profiles(id) ON DELETE CASCADE,
  linked_batch_id UUID REFERENCES development.roaster_batches(id),
  bean_name TEXT NOT NULL,
  roaster_name TEXT NOT NULL,
  origin_name TEXT NOT NULL,
  country_name TEXT DEFAULT 'Indonesia',
  process_type TEXT,
  elevation_masl INT,
  initial_stock_g INT DEFAULT 100,
  current_stock_g INT DEFAULT 100,
  roast_date DATE,
  photo_url TEXT,
  is_partner_bean BOOLEAN DEFAULT FALSE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- 6. BREW LOGS (BREW JOURNALS & TASTE CALIBRATION)
-- ============================================================================
CREATE TABLE IF NOT EXISTS development.brew_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES development.profiles(id) ON DELETE CASCADE,
  bean_id UUID REFERENCES development.user_beans(id) ON DELETE SET NULL,
  grinder_model TEXT NOT NULL,
  grind_clicks INT NOT NULL,
  water_ratio TEXT NOT NULL,
  water_temp INT NOT NULL,
  brew_duration_sec INT NOT NULL DEFAULT 0,
  taste_evaluation TEXT CHECK (taste_evaluation IN ('sour', 'sweet_spot', 'bitter')),
  gram_deducted INT DEFAULT 15,
  is_manual_quick_flow BOOLEAN DEFAULT FALSE,
  moment_note TEXT,
  taste_note TEXT,
  story_template_used TEXT,
  photo_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- 7. USER PASSPORT STAMPS (NUSANTARA & WORLD ORIGIN + DYNAMIC FALLBACK)
-- ============================================================================
CREATE TABLE IF NOT EXISTS development.user_passport_stamps (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES development.profiles(id) ON DELETE CASCADE,
  origin_type TEXT NOT NULL DEFAULT 'nusantara' CHECK (origin_type IN ('nusantara', 'international')),
  master_origin_id TEXT REFERENCES development.master_origins(id),
  origin_name TEXT NOT NULL,
  country_name TEXT NOT NULL DEFAULT 'Indonesia',
  region_island TEXT,
  flag_emoji TEXT DEFAULT '🇮🇩',
  is_dynamic_stamp BOOLEAN DEFAULT FALSE,
  unlock_count INT DEFAULT 1,
  first_brewed_at TIMESTAMPTZ DEFAULT NOW(),
  last_brewed_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, origin_name)
);

-- ============================================================================
-- 8. PAYMENT TRANSACTIONS (REVENUECAT IAP WEBHOOK LOGS)
-- ============================================================================
CREATE TABLE IF NOT EXISTS development.payment_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES development.profiles(id) ON DELETE CASCADE,
  revenuecat_event_id TEXT UNIQUE NOT NULL,
  store_provider TEXT NOT NULL CHECK (store_provider IN ('apple_iap', 'google_play')),
  product_id TEXT NOT NULL,
  currency TEXT DEFAULT 'IDR',
  price_amount NUMERIC(12,2) NOT NULL,
  status TEXT DEFAULT 'completed' CHECK (status IN ('completed', 'renewed', 'cancelled', 'refunded')),
  purchased_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================
ALTER TABLE development.master_origins ENABLE ROW LEVEL SECURITY;
ALTER TABLE development.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE development.farmer_lots ENABLE ROW LEVEL SECURITY;
ALTER TABLE development.roaster_batches ENABLE ROW LEVEL SECURITY;
ALTER TABLE development.user_beans ENABLE ROW LEVEL SECURITY;
ALTER TABLE development.brew_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE development.user_passport_stamps ENABLE ROW LEVEL SECURITY;
ALTER TABLE development.payment_transactions ENABLE ROW LEVEL SECURITY;

-- Public Read for Master Data, Roaster Batches & Farmer Lots
CREATE POLICY "Public read master_origins" ON development.master_origins FOR SELECT USING (true);
CREATE POLICY "Public read roaster_batches" ON development.roaster_batches FOR SELECT USING (true);
CREATE POLICY "Public read farmer_lots" ON development.farmer_lots FOR SELECT USING (true);

-- Profiles: public read basic, owner update/delete
CREATE POLICY "Public read profiles" ON development.profiles FOR SELECT USING (true);
CREATE POLICY "Owner update profile" ON development.profiles FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Owner delete profile" ON development.profiles FOR DELETE USING (auth.uid() = id);

-- User Beans: owner full access
CREATE POLICY "Owner manage user_beans" ON development.user_beans FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- Brew Logs: owner manage, authenticated read for community leaderboard/feed
CREATE POLICY "Read brew_logs" ON development.brew_logs FOR SELECT USING (true);
CREATE POLICY "Owner manage brew_logs" ON development.brew_logs FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Owner update brew_logs" ON development.brew_logs FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Owner delete brew_logs" ON development.brew_logs FOR DELETE USING (auth.uid() = user_id);

-- Passport Stamps: owner full access
CREATE POLICY "Owner manage passport_stamps" ON development.user_passport_stamps FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- Payment Transactions: owner read only (writes happen via Edge Function service_role)
CREATE POLICY "Owner read transactions" ON development.payment_transactions FOR SELECT USING (auth.uid() = user_id);

-- Farmer Lots & Roaster Batches owner write
CREATE POLICY "Owner manage farmer_lots" ON development.farmer_lots FOR INSERT WITH CHECK (auth.uid() = farmer_id);
CREATE POLICY "Owner update farmer_lots" ON development.farmer_lots FOR UPDATE USING (auth.uid() = farmer_id);
CREATE POLICY "Owner manage roaster_batches" ON development.roaster_batches FOR INSERT WITH CHECK (auth.uid() = roaster_id);
CREATE POLICY "Owner update roaster_batches" ON development.roaster_batches FOR UPDATE USING (auth.uid() = roaster_id);

-- ============================================================================
-- AUTO-CREATE PROFILE TRIGGER ON AUTH.USERS SIGNUP
-- ============================================================================
CREATE OR REPLACE FUNCTION development.handle_new_user()
RETURNS TRIGGER AS $$
DECLARE
  default_username TEXT;
BEGIN
  default_username := COALESCE(
    NEW.raw_user_meta_data->>'username',
    'brewer_' || substr(NEW.id::text, 1, 8)
  );
  INSERT INTO development.profiles (id, username, full_name, avatar_url)
  VALUES (
    NEW.id,
    default_username,
    COALESCE(NEW.raw_user_meta_data->>'full_name', 'Coffee Brewer'),
    NEW.raw_user_meta_data->>'avatar_url'
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION development.handle_new_user();

-- ============================================================================
-- SEED DATA: 34 ORIGIN NUSANTARA + 15 ORIGIN WORLD BEAN BELT
-- ============================================================================
INSERT INTO development.master_origins
  (id, origin_type, origin_name, region_or_province, island_or_continent, country_name, flag_emoji, min_elevation_masl, max_elevation_masl, map_x_pct, map_y_pct)
VALUES
  -- 34 ORIGIN NUSANTARA
  ('1', 'nusantara', 'Gayo', 'Aceh Tengah & Bener Meriah', 'Sumatra', 'Indonesia', '🇮🇩', 1300, 1700, 9.0, 16.0),
  ('2', 'nusantara', 'Mandheling', 'Mandailing Natal, Sumut', 'Sumatra', 'Indonesia', '🇮🇩', 1100, 1500, 13.0, 26.0),
  ('3', 'nusantara', 'Lintong', 'Humbang Hasundutan, Sumut', 'Sumatra', 'Indonesia', '🇮🇩', 1300, 1550, 12.0, 23.0),
  ('4', 'nusantara', 'Sidikalang', 'Dairi, Sumatra Utara', 'Sumatra', 'Indonesia', '🇮🇩', 1200, 1500, 11.0, 21.0),
  ('5', 'nusantara', 'Simalungun', 'Simalungun, Sumatra Utara', 'Sumatra', 'Indonesia', '🇮🇩', 1200, 1450, 14.0, 22.0),
  ('6', 'nusantara', 'Karo / Sinabung', 'Tanah Karo, Sumatra Utara', 'Sumatra', 'Indonesia', '🇮🇩', 1300, 1600, 12.0, 19.0),
  ('7', 'nusantara', 'Solok Radjo', 'Solok Selatan, Sumbar', 'Sumatra', 'Indonesia', '🇮🇩', 1350, 1650, 17.0, 38.0),
  ('8', 'nusantara', 'Kerinci', 'Kayu Aro, Jambi', 'Sumatra', 'Indonesia', '🇮🇩', 1400, 1750, 18.0, 42.0),
  ('9', 'nusantara', 'Jangkat', 'Merangin, Jambi', 'Sumatra', 'Indonesia', '🇮🇩', 1200, 1500, 20.0, 44.0),
  ('10', 'nusantara', 'Pasemah / Pagaralam', 'Gunung Dempo, Sumsel', 'Sumatra', 'Indonesia', '🇮🇩', 1200, 1600, 22.0, 49.0),
  ('11', 'nusantara', 'Kepahiang', 'Bengkulu', 'Sumatra', 'Indonesia', '🇮🇩', 1000, 1400, 20.0, 48.0),
  ('12', 'nusantara', 'Liwa / Lampung Barat', 'Bukit Barisan Selatan, Lampung', 'Sumatra', 'Indonesia', '🇮🇩', 1000, 1350, 25.0, 56.0),
  ('13', 'nusantara', 'Halimun', 'Sukabumi–Bogor, Jawa Barat', 'Jawa', 'Indonesia', '🇮🇩', 1100, 1450, 30.0, 66.0),
  ('14', 'nusantara', 'Puntang', 'Banjaran, Bandung Selatan', 'Jawa', 'Indonesia', '🇮🇩', 1300, 1650, 33.0, 68.0),
  ('15', 'nusantara', 'Manglayang', 'Bandung Timur, Jawa Barat', 'Jawa', 'Indonesia', '🇮🇩', 1250, 1550, 34.0, 66.0),
  ('16', 'nusantara', 'Pangalengan', 'Bandung Selatan, Jawa Barat', 'Jawa', 'Indonesia', '🇮🇩', 1400, 1700, 32.0, 69.0),
  ('17', 'nusantara', 'Garut / Papandayan', 'Garut, Jawa Barat', 'Jawa', 'Indonesia', '🇮🇩', 1300, 1600, 35.0, 69.0),
  ('18', 'nusantara', 'Ciwidey', 'Rancabali, Jawa Barat', 'Jawa', 'Indonesia', '🇮🇩', 1400, 1650, 31.0, 68.0),
  ('19', 'nusantara', 'Temanggung', 'Sindoro–Sumbing, Jateng', 'Jawa', 'Indonesia', '🇮🇩', 1200, 1600, 39.0, 67.0),
  ('20', 'nusantara', 'Dieng / Wonosobo', 'Dataran Tinggi Dieng, Jateng', 'Jawa', 'Indonesia', '🇮🇩', 1500, 2000, 38.0, 66.0),
  ('21', 'nusantara', 'Muria', 'Kudus–Jepara, Jawa Tengah', 'Jawa', 'Indonesia', '🇮🇩', 900, 1300, 41.0, 64.0),
  ('22', 'nusantara', 'Merapi / Merbabu', 'Boyolali–Sleman, Jateng/DIY', 'Jawa', 'Indonesia', '🇮🇩', 1200, 1600, 41.0, 69.0),
  ('23', 'nusantara', 'Arjuno', 'Pasuruan–Malang, Jawa Timur', 'Jawa', 'Indonesia', '🇮🇩', 1300, 1650, 46.0, 69.0),
  ('24', 'nusantara', 'Argopuro', 'Situbondo–Probolinggo, Jatim', 'Jawa', 'Indonesia', '🇮🇩', 1350, 1650, 49.0, 70.0),
  ('25', 'nusantara', 'Ijen Raung', 'Bondowoso–Banyuwangi, Jatim', 'Jawa', 'Indonesia', '🇮🇩', 1250, 1600, 51.0, 71.0),
  ('26', 'nusantara', 'Kintamani', 'Bangli, Bali', 'Bali & NTT', 'Indonesia', '🇮🇩', 1200, 1500, 54.0, 72.0),
  ('27', 'nusantara', 'Sembalun / Rinjani', 'Lombok Timur, NTB', 'Bali & NTT', 'Indonesia', '🇮🇩', 1100, 1500, 57.0, 73.0),
  ('28', 'nusantara', 'Tambora', 'Dompu–Bima, NTB', 'Bali & NTT', 'Indonesia', '🇮🇩', 900, 1300, 61.0, 73.0),
  ('29', 'nusantara', 'Manggarai / Ruteng', 'Flores Barat, NTT', 'Bali & NTT', 'Indonesia', '🇮🇩', 1200, 1600, 65.0, 74.0),
  ('30', 'nusantara', 'Bajawa', 'Ngada, Flores, NTT', 'Bali & NTT', 'Indonesia', '🇮🇩', 1300, 1650, 67.0, 75.0),
  ('31', 'nusantara', 'Toraja', 'Tana Toraja & Toraja Utara', 'Sulawesi', 'Indonesia', '🇮🇩', 1400, 1850, 61.0, 48.0),
  ('32', 'nusantara', 'Enrekang / Kalosi', 'Enrekang, Sulawesi Selatan', 'Sulawesi', 'Indonesia', '🇮🇩', 1200, 1600, 60.0, 51.0),
  ('33', 'nusantara', 'Wamena', 'Lembah Baliem, Papua Pegunungan', 'Papua', 'Indonesia', '🇮🇩', 1500, 2000, 90.0, 54.0),
  ('34', 'nusantara', 'Moanemani / Dogiyai', 'Papua Tengah', 'Papua', 'Indonesia', '🇮🇩', 1400, 1800, 85.0, 52.0),

  -- 15 ORIGIN WORLD BEAN BELT
  ('W1', 'international', 'Ethiopia', 'Yirgacheffe, Guji, Sidama', 'Africa', 'Ethiopia', '🇪🇹', 1750, 2200, 58.0, 48.0),
  ('W2', 'international', 'Kenya', 'Nyeri, Kirinyaga, Murang''a', 'Africa', 'Kenya', '🇰🇪', 1500, 2100, 58.0, 54.0),
  ('W3', 'international', 'Rwanda', 'Nyamasheke, Gakenke', 'Africa', 'Rwanda', '🇷🇼', 1700, 2000, 55.0, 55.0),
  ('W4', 'international', 'Burundi', 'Kayanza, Ngozi', 'Africa', 'Burundi', '🇧🇮', 1700, 2050, 55.0, 57.0),
  ('W5', 'international', 'Yemen', 'Haraz, Bani Matar', 'Middle East', 'Yemen', '🇾🇪', 1800, 2400, 61.0, 44.0),
  ('W6', 'international', 'Colombia', 'Huila, Cauca, Tolima, Quindío', 'South America', 'Colombia', '🇨🇴', 1500, 2100, 27.0, 50.0),
  ('W7', 'international', 'Panama', 'Boquete, Volcán Barú', 'Central America', 'Panama', '🇵🇦', 1500, 1950, 24.0, 48.0),
  ('W8', 'international', 'Costa Rica', 'Tarrazú, Central Valley', 'Central America', 'Costa Rica', '🇨🇷', 1400, 1850, 22.0, 47.0),
  ('W9', 'international', 'Guatemala', 'Antigua, Huehuetenango', 'Central America', 'Guatemala', '🇬🇹', 1400, 1900, 19.0, 43.0),
  ('W10', 'international', 'El Salvador', 'Santa Ana, Apaneca-Ilamatepec', 'Central America', 'El Salvador', '🇸🇻', 1300, 1800, 20.0, 45.0),
  ('W11', 'international', 'Honduras', 'Copán, Marcala', 'Central America', 'Honduras', '🇭🇳', 1300, 1700, 21.0, 44.0),
  ('W12', 'international', 'Brazil', 'Cerrado Mineiro, Sul de Minas', 'South America', 'Brazil', '🇧🇷', 900, 1300, 34.0, 63.0),
  ('W13', 'international', 'Peru', 'Cajamarca, Cusco', 'South America', 'Peru', '🇵🇪', 1500, 2000, 26.0, 60.0),
  ('W14', 'international', 'Mexico', 'Chiapas, Oaxaca', 'North America', 'Mexico', '🇲🇽', 1200, 1700, 17.0, 40.0),
  ('W15', 'international', 'Vietnam / Thailand', 'Đà Lạt / Chiang Rai', 'Asia', 'Vietnam', '🇻🇳', 1200, 1600, 77.0, 45.0)
ON CONFLICT (id) DO NOTHING;

-- ============================================================================
-- 11. SCHEMA PERMISSIONS FOR SUPABASE API (POSTGREST) & EDGE FUNCTIONS
-- ============================================================================
GRANT USAGE ON SCHEMA development TO anon, authenticated, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA development TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA development TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA development GRANT ALL ON TABLES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA development GRANT ALL ON SEQUENCES TO anon, authenticated, service_role;