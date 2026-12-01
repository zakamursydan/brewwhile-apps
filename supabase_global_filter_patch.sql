-- ============================================================================
-- BREWWHILE - PATCH GLOBAL FILTER GROUP & STORAGE BUCKET (bean-scans)
-- Jalankan di Supabase SQL Editor SETELAH supabase_init.sql
-- ============================================================================

-- 1. Tambah kolom filter_group untuk Horizontal Filter Chips Mode Global (EN)
ALTER TABLE development.master_origins
ADD COLUMN IF NOT EXISTS filter_group TEXT
CHECK (filter_group IN ('indonesia', 'africa', 'latam', 'asia_pacific'));

-- Isi otomatis berdasarkan origin_type & island_or_continent
UPDATE development.master_origins
SET filter_group = CASE
  WHEN origin_type = 'nusantara' THEN 'indonesia'
  WHEN island_or_continent ILIKE '%afri%' THEN 'africa'
  WHEN island_or_continent ILIKE '%ameri%' OR island_or_continent ILIKE '%lat%' THEN 'latam'
  ELSE 'asia_pacific'
END
WHERE filter_group IS NULL;

CREATE INDEX IF NOT EXISTS idx_master_origins_filter_group
  ON development.master_origins (filter_group);

-- 2. Buat Storage Bucket 'bean-scans' (Private/Authenticated)
INSERT INTO storage.buckets (id, name, public)
VALUES ('bean-scans', 'bean-scans', false)
ON CONFLICT (id) DO NOTHING;

-- Policy: User hanya boleh upload & baca foto miliknya sendiri (folder {user_id}/...)
DROP POLICY IF EXISTS "Users upload own bean scans" ON storage.objects;
CREATE POLICY "Users upload own bean scans"
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (
  bucket_id = 'bean-scans'
  AND (storage.foldername(name))[1] = auth.uid()::text
);

DROP POLICY IF EXISTS "Users read own bean scans" ON storage.objects;
CREATE POLICY "Users read own bean scans"
ON storage.objects FOR SELECT TO authenticated
USING (
  bucket_id = 'bean-scans'
  AND (storage.foldername(name))[1] = auth.uid()::text
);
