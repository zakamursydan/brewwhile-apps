# AI_CONTEXT.md — Brewwhile Project Handoff Guide

> **Instruksi untuk AI Assistant (di Laptop / Model Mana Pun):**  
> Baca file ini bersama `BREWWHILE_BRD_FINAL.md` sebelum menulis atau mengubah kode apa pun. Jangan mengubah warna, alur bisnis, atau stack tanpa persetujuan user.

---

## 1. Ringkasan Produk
**Brewwhile** adalah aplikasi mobile ekosistem kopi spesialti (Android & iOS) berbahasa Indonesia & Inggris (`bilingual` sejak hari ke-1).
- **Lini 1 (Home Brewer):** Fokus utama Fase 1 & V1.0. Kamera/AI Scan kemasan, Alur Cepat Foto+Manual (tanpa timer), AI Dial-in Grinder, Interactive Brew Timer HUD, Taste Compass, Peta Paspor Kopi (Nusantara + World Bean Belt), dan Generator IG Story 9:16 gratis.
- **Lini 2 (Roastery):** Gratis 100% di V1.0 sebagai *growth engine* (kartu rilis `#T4`, seeded catalog, QR stiker opsional). Monetisasi performance-based di V2+.
- **Lini 3 (Petani):** Gratis 100% di V2.0 (meja jemur offline SQLite, lot traceability). Fitur marketplace/komisi `#P5` **ditunda (Out of Scope)**.

---

## 2. Stack & Aturan Teknis Terkunci
- **Frontend:** Flutter (Dart), `flutter_riverpod`, `go_router`, `flutter_localizations` (`.arb` ID/EN), `RepaintBoundary` untuk ekspor Story 9:16 client-side.
- **Backend:** Supabase (`supabase_flutter`) — PostgreSQL + Auth (Apple & Google) + Storage + Edge Functions. Schema lengkap ada di `supabase_init.sql`.
- **AI Vision:** Google Gemini 1.5 Flash dipanggil **hanya melalui Supabase Edge Function `scan-bean`** (API key dilarang ada di Flutter).
- **Billing:** Apple In-App Purchase & Google Play Billing via **RevenueCat** (`purchases_flutter`) — **jangan gunakan Midtrans di dalam app mobile** agar lolos review Store.

---

## 3. Design System Tokens (Terkunci: Konsep A — Hardware Minimalist Dark)
- **Primary Accent:** `#FF9500` (`Color(0xFFFF9500)`), Hover `#E08400` (fokus pada logo, ikon aktif, radial/circular chart, dan CTA utama)
- **Background Canvas:** `#0B0D13`
- **Card Surface:** `#141720` (`BorderRadius.circular(24)`, border `rgba(255,255,255,0.07)`, elevasi matte bersih)
- **Logo & Header Home:** Logo putih BrewWhile di dalam kotak `#FF9500` (`rounded-xl`); pojok kanan atas Home hanya tombol **Notifikasi** (tanpa avatar profil karena Profil sudah ada di Bottom Nav).
- **Timer:** Circular Gauge Arc SVG/CustomPainter dengan progres oranye `#FF9500`.
- **Text:** `#FFFFFF` (utama), `#94A3B8` (sekunder)
- **Fonts:** `Plus Jakarta Sans` (UI) & `Space Mono` (data/timer/elevasi)
- **Icons:** Lucide Icons / Custom SVG (hindari emoji kartun di komponen UI).

---

## 4. Aturan Bisnis Penting (Jangan Sampai Salah)
1. **Story 9:16 Gratis 100%:** Semua template (`1. Cinematic`, `2. Dashboard`, `3. Editorial`) gratis tanpa paywall & tanpa watermark pengganggu.
2. **Alur Cepat Foto & Manual (`#B2` -> `#B2B` -> `#B5`):** User bisa langsung foto, tulis catatan manual, lalu share Story **tanpa melewati Timer, Dial-in, atau memotong kuota AI**.
3. **Kuota AI (5x/bulan gratis):**
   - Dipotong hanya saat AI sukses mengembalikan resep di `#B3`.
   - Jika foto buram (`confidence < 0.5`): tampilkan `"Label kurang jelas, silakan lengkapi manual"` ➔ arahkan ke `#B2B` **tanpa potong kuota**.
   - Biji dari Roastery Partner terverifikasi: **Gratis AI selamanya**.
4. **Paspor Kopi (Dual-Mode ID vs Global EN):**
   - Indonesia (`id`): **2 Tab** (`Nusantara (34 Origin)` | `Paspor Dunia (15+)`) dengan satuan `mdpl`.
   - Global (`en`): **Tanpa 2 Tab**, langsung **World Bean Belt** + **Horizontal Filter Chips 1-Tap** (`All World`, `Africa`, `LatAm`, `Asia-Pacific`, `✦ Indonesia (34)`) dengan satuan `MASL`.
   - Biji luar di luar katalog: otomatis dapat **Dynamic Country Stamp**.
5. **Empty State Home (`#B1`):** Jika 0 biji, tampilkan ajakan **"Tambah Biji Pertamamu"**.

---

## 5. Urutan Pengerjaan Terkunci (3 Sprint — Jangan Kerjakan 26 Layar Sekaligus)
1. **Sprint 1 — Core Brewer Loop (8 Layar):**
   `Auth (#01/#02)` → `Home (#B1)` → `Scan / Input Manual (#B2/#B2B)` → `AI Dial-in (#B3)` → `Circular Timer (#B4)` → `Taste 3-Tap (#B4B)` → `Story 9:16 (#B5)` → `Paspor (#PETA_01)`
2. **Sprint 2 — Monetisasi & Global:**
   `Paywall IAP (RevenueCat / .storekit lokal)` + `Bahasa ID/EN (l10n + Dual-Mode Paspor)` + `Hapus Akun (Apple Guideline 5.1.1)`
3. **Sprint 3 — Lini 2 & Lini 3:**
   `Roastery (#R1-#R4)` & `Petani Offline (#P1-#P4)` (note: `#P5` tetap ditunda ke V2+ Scope)

### Checklist Setup Awal
1. Jalankan `supabase_init.sql` di Supabase SQL Editor.
2. Buat project Flutter `mobile/` di `D:\MRSYDN\brewwhile-apps\mobile` (`flutter create --org com.brewwhile mobile`) dengan struktur **Feature-First** (`app/`, `core/`, `shared/`, `features/`).
3. Pasang dependencies (`flutter_riverpod`, `go_router`, `supabase_flutter`, `purchases_flutter`, `google_fonts`, `lucide_icons`, `camera`, `image_picker`, `flutter_svg`).
4. Tes iPhone gratis via Xcode **Personal Team** + `.storekit` lokal sebelum daftar Apple Developer \$99/tahun saat siap TestFlight/rilis.
