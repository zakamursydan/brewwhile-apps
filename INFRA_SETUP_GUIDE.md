# Panduan Setup Infrastruktur & Kunci API — BrewWhile

Ikuti urutan langkah di bawah ini sebelum mulai menjalankan `flutter create` untuk Sprint 1.

---

## Langkah 1 — Buat Project Supabase & Jalankan Skema Database
1. Login ke [supabase.com](https://supabase.com) → klik **New Project** (pilih region terdekat: **Singapore `ap-southeast-1`**).
2. Buka menu **SQL Editor** → **New Query**, lalu jalankan secara berurutan:
   - File 1: `supabase_init.sql` (membuat tabel `master_origins`, `profiles`, `beans`, `brew_logs`, `roaster_batches`, `farmer_lots`, RLS, trigger user baru, dan seed 34 Origin Nusantara + 15 World Origin).
   - File 2: `supabase_global_filter_patch.sql` (menambah kolom `filter_group`: `indonesia`, `africa`, `latam`, `asia_pacific` untuk Horizontal Filter Chips Mode Global **EN**, sekaligus membuat Storage bucket `bean-scans`).

---

## Langkah 2 — Aktifkan Auth (Email & Google Sign-In)
1. Buka **Authentication → Providers**:
   - **Email:** Aktif secara default. Untuk testing cepat di dev, Anda bisa mematikan sementara *Confirm email* (aktifkan lagi saat rilis).
   - **Google:** Aktifkan toggle Google, isi **Client ID** dan **Client Secret** dari Google Cloud Console (OAuth 2.0 Web Client ID + iOS/Android Client ID).
2. Catat **Project URL** dan **anon public key** di **Project Settings → API** (ini aman dipakai di Flutter; **JANGAN** taruh `service_role` key atau `GEMINI_API_KEY` di Flutter).

---

## Langkah 3 — Siapkan Gemini API Key (Untuk Edge Function)
1. Buka Google AI Studio (`aistudio.google.com`) → klik **Create API Key**.
2. Simpan key tersebut hanya sebagai **Supabase Secret** (di Langkah 4).

---

## Langkah 4 — Deploy 2 Edge Functions (`ai-dial-in` & `delete-account`)
Pastikan **Supabase CLI** sudah terpasang (`npm install -g supabase` atau `scoop install supabase`), lalu jalankan dari folder `D:\MRSYDN\brewwhile-apps`:

```powershell
# 1. Login & link ke project Supabase Anda (ganti <PROJECT_REF> dari URL dashboard Supabase)
supabase login
supabase link --project-ref <PROJECT_REF>

# 2. Simpan Gemini API Key di server Supabase (bukan di Flutter)
supabase secrets set GEMINI_API_KEY="AIzaSy..."

# 3. Deploy kedua Edge Functions yang sudah disiapkan di folder supabase/functions/
supabase functions deploy ai-dial-in
supabase functions deploy delete-account
```

### Ringkasan Cara Kerja 2 Edge Functions:
- **`ai-dial-in`** (`supabase/functions/ai-dial-in/index.ts`):
  - Memverifikasi JWT user.
  - Mengecek kuota gratis `5/5` di tabel `profiles` (atau bypass jika Pro / Founder / Roastery Partner).
  - Memanggil Gemini 1.5 Flash Vision.
  - Jika label buram (`confidence < 0.5`), mengembalikan `status: "fallback_manual"` **tanpa memotong kuota**.
  - Jika sukses, memotong 1 kuota dan mengembalikan JSON resep Dial-in.
- **`delete-account`** (`supabase/functions/delete-account/index.ts`):
  - Memverifikasi JWT user.
  - Menghapus foto milik user di bucket `bean-scans`.
  - Menghapus akun via `auth.admin.deleteUser(user.id)` (otomatis *cascade* ke `profiles` & data user sesuai syarat **Apple App Store Guideline 5.1.1**).

---

## Langkah 5 — Verifikasi Query Filter Global di Flutter
Saat Mode Global (`EN`), Flutter cukup query:
```dart
// Chip: All World -> tanpa filter filter_group
// Chip: Africa / LatAm / Asia-Pacific / Indonesia (34)
final res = await supabase
  .from('master_origins')
  .select()
  .eq('filter_group', selectedGroup); // 'africa' | 'latam' | 'asia_pacific' | 'indonesia'
```
