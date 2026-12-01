# BUSINESS REQUIREMENT DOCUMENT (BRD) & SCOPE PENGEMBANGAN
## PROYEK: BREWWHILE (Multi-Lini Specialty Coffee Ecosystem)
**Versi:** 2.1 (Locked Technical Spec & Global-Ready)  
**Tanggal:** 15 November 2026  
**Target Platform:** Mobile (Android & iOS via Flutter — Bilingual ID/EN)  
**Backend:** Supabase (PostgreSQL, Auth, Storage, Edge Functions) + Google Gemini 1.5 Flash  
**Billing / Pembayaran:** Apple In-App Purchase & Google Play Billing (via RevenueCat)  
**Penyusun:** Antigravity AI & Solo Developer  

---

## DAFTAR ISI
1. [Eksekutif, Visi Produk & Diferensiasi Bisnis](#1-eksekutif-visi-produk--diferensiasi-bisnis)
2. [Model Bisnis & Arsitektur Monetisasi 3-Lini](#2-model-bisnis--arsitektur-monetisasi-3-lini)
3. [Profil Pengguna & Matriks Hak Akses](#3-profil-pengguna--matriks-hak-akses)
4. [Arsitektur Alur Bisnis (Cross-Lini Handshake Loop)](#4-arsitektur-alur-bisnis-cross-lini-handshake-loop)
5. [Katalog 25 Layar & Spesifikasi Fungsional](#5-katalog-25-layar--spesifikasi-fungsional)
6. [Spesifikasi Generator Story 9:16 (6 Template Bebas Watermark)](#6-spesifikasi-generator-story-916-6-template-bebas-watermark)
7. [Desain Skema Basis Data (Supabase PostgreSQL DDL)](#7-desain-skema-basis-data-supabase-postgresql-ddl)
8. [Scope Pengembangan Bertahap (Roadmap Solo Developer)](#8-scope-pengembangan-bertahap-roadmap-solo-developer)
   - [Fase 1: MVP Siap Testing (TestFlight & Closed Testing 20 Tester)](#fase-1-mvp-siap-testing-tahap-uji-coba-bulan-1)
   - [Fase 2: Rilis Publik V1.0 (Store Launch & Monetisasi Aktif)](#fase-2-rilis-publik-v10-peluncuran-pasar--monetisasi-bulan-2)
   - [Fase 3: Full Ecosystem V2.0 (Petani Offline & B2B Direct Trade)](#fase-3-full-ecosystem-v20-skala-penuh-bulan-3)
9. [Kebutuhan Non-Fungsional (NFR) & Standar Rilis](#9-kebutuhan-non-fungsional-nfr--standar-rilis)
10. [Lampiran Spesifikasi Teknis Terkunci & Kesiapan Pasar Global](#10-lampiran-spesifikasi-teknis-terkunci--kesiapan-pasar-global)
11. [Master Data Referensi V1 (34 Origin Nusantara, 15 World Bean Belt & Grinder)](#11-master-data-referensi-v1-peta-paspor--grinder)
12. [Design System Tokens, Arsitektur Flutter & Panduan Handoff](#12-design-system-tokens-arsitektur-flutter--panduan-handoff)

---

## 1. EKSEKUTIF, VISI PRODUK & DIFERENSIASI BISNIS

### 1.1 Latar Belakang Masalah
- **Home Brewer di Indonesia:** Boros biji kopi saat *trial-and-error* dial-in manual, bingung menghitung rasio/klik grinder, dan sering lupa profil rasa kopi yang pernah diseduh.
- **Kompetitor (BrewLogic):** Mematok biaya langganan bulanan kaku (Rp 29.900/bln s/d Rp 189.900/thn) murni untuk kalkulator resep AI tanpa ekosistem sosial, tanpa paspor origin, dan tanpa keterlibatan roastery/petani.
- **Roastery Lokal:** Sulit mengedukasi konsumen cara menyeduh kopi kemasannya secara konsisten, biaya cetak kemasan pintar mahal, dan sulit memverifikasi data meja jemur petani mitra.
- **Petani / Processor:** Terisolasi di kebun tanpa sinyal 4G saat musim panen, minim dokumentasi digital kadar air/fermentasi, dan kesulitan akses promosi sampel green bean langsung ke roastery nasional.

### 1.2 Proposisi Nilai (Unique Value Proposition) Brewwhile
1. **Model Bisnis Fleksibel & Ramah Kantong (Anti-Subscription Fatigue):** Menyediakan opsi Beli Putus Mikro (Rp 9.900 / 15x Seduh atau 7-Day Pass) dan Lifetime Pass (Rp 249.000) lewat QRIS, bukan hanya langganan bulanan yang ditakuti konsumen Indonesia.
2. **Katalis Viralitas Organik (Zero CAC):** Seluruh generator Instagram Story 9:16 (6 Template) digratiskan 100% untuk semua lini tanpa watermark kaku, menjadikan pengguna sebagai tim marketing organik harian.
3. **The Roastery Loophole (Trojan Horse):** Brewer yang menyeduh biji dari Roastery Partner resmi (scan QR fisik kemasan) mendapatkan **AI Dial-in GRATIS TANPA MEMOTONG KUOTA BULANAN**, memaksa roaster untuk bermitra dan mencetak QR Brewwhile.
4. **Gamifikasi Paspor Kopi (Nusantara & World Origin):** Melacak penjelajahan kopi dengan 2 buku paspor:
   - **Tab 1: Paspor Nusantara (34 Origin Indonesia):** Peta SVG kepulauan dengan stempel emas retro untuk gunung kopi lokal (Argopuro, Kerinci, Gayo, Toraja, Bajawa, dll.).
   - **Tab 2: Paspor Dunia (World Bean Belt):** Peta sabuk kopi global untuk biji impor populer (Ethiopia Yirgacheffe/Guji, Colombia Huila/Geisha, Kenya, Panama, Guatemala, Brazil, dll.) dengan stempel imigrasi visa internasional retro.
   - **Dynamic Country Stamp Fallback:** Jika pengguna menyeduh biji impor di luar katalog, AI secara dinamis membuatkan stempel visa negara tersebut berdasarkan label kemasan, memastikan tidak ada seduhan yang terlewat dari catatan paspor.
5. **Mode Kebun Pelosok Offline-First:** Petani tetap bisa mencatat data meja jemur tanpa sinyal 4G dengan auto-sync instan saat online.

---

## 2. MODEL BISNIS & ARSITEKTUR MONETISASI 3-LINI

Brewwhile menerapkan strategi **Dual-Engine Monetization** (fokus pendapatan di B2C Brewer sejak Hari ke-1 dan B2B Roastery di tahap lanjut, sementara Lini Petani 100% gratis tanpa komisi marketplace):

```
                   ┌──────────────────────────────────────────────┐
                   │               BREWWHILE REVENUE              │
                   └──────────────┬───────────────┬───────────────┘
                                  │               │
                    ┌─────────────┴─────┐   ┌─────┴────────────┐
                    │ 1. B2C (Brewer)   │   │ 2. B2B Roastery  │
                    │ Mikro & Lifetime  │   │ (Tahap V2+)      │
                    └───────────────────┘   └──────────────────┘
```

### 2.1 Monetisasi Lini 1: Home Brewer (B2C)
| Tipe Paket | Nama Paket | Harga (IDR) | Hak Akses & Fitur | Model Tagihan |
| :--- | :--- | :--- | :--- | :--- |
| **Gratis (Free Tier)** | Starter Brewer | **Rp 0** | • 5x AI Dial-in & Scan Kemasan / bulan.<br>• Alur Cepat Foto & Input Manual **Unlimited**.<br>• Story Generator 9:16 **100% Gratis**.<br>• Peta Paspor hingga 8 Origin Pertama.<br>• 1 Slot Biji Aktif di Rak. | Gratis Selamanya |
| **Beli Putus (Mikro)** | **7-Day Pass** atau **15x Seduh Token** | **Rp 9.900** | • Akses 7 Hari Unlimited AI Dial-in ATAU kuota 15x seduh tanpa kedaluwarsa.<br>• Cocok untuk menghabiskan 1 bungkus biji baru. | Sekali Bayar (QRIS) |
| **Langganan Bulanan** | Brewer Monthly Pro | **Rp 24.900 / bln** | • Unlimited AI Dial-in & OCR Scanner.<br>• Unlimited Rak Biji Aktif & Tracker *Peak Flavor*.<br>• Peta Paspor Full 34 Origin. | Bulanan (QRIS / E-Wallet) |
| **Langganan Tahunan** | Brewer Annual Master | **Rp 149.000 / thn** | • Seluruh fitur Pro selama 1 tahun (Hemat 50%).<br>• Lencana profil *Master Explorer*. | Tahunan |
| **Sekali Bayar Seumur Hidup** | **Lifetime Founder Pass** | **Rp 249.000** | • Akses Pro seumur hidup tanpa biaya langganan.<br>• Badge emas permanen `@handle (Founder)`.<br>• Dibatasi hanya untuk **100 Pembeli Pertama** (Suntikan Kas Awal). | Sekali Bayar Selamanya |

*Catatan Khusus B2C:* Jika brewer menyeduh biji dari Roastery Partner (scan QR kemasan `#R4`), fitur AI Dial-in **TIDAK MEMOTONG KUOTA**, gratis selamanya.

### 2.2 Strategi & Monetisasi Lini 2: Roastery Partner (B2B — Gratis di Awal, Monetisasi Berbasis Performa)
> **Prinsip Realistis Tahap Awal (0–2.000 User):** Roastery **TIDAK dikenakan biaya** di awal agar terhindar dari masalah *Chicken & Egg*. Di fase awal, Roastery difungsikan sebagai **mesin distribusi & promosi organik** (share kartu rilis `#T4` ke followers IG mereka) sekaligus pengisi katalog (*seeded catalog*).

| Tahap & Fitur | Harga (IDR) | Hak Akses & Mekanisme | Alasan Bisnis |
| :--- | :--- | :--- | :--- |
| **Tahap Awal (Growth Engine — V1.0)** | **Rp 0 (100% Gratis)** | • Profil Roastery, rilis batch unlimited, cetak kartu IG Story 9:16 (`#T4`), link Tokopedia/Shopee.<br>• **Seeded Catalog:** Admin menginput awal 10–20 roastery populer agar AI Scan kemasan langsung cocok; roastery tinggal *Claim Profile* gratis.<br>• QR Stiker Fisik (`#R4`) bersifat **opsional** (pembeli bisa langsung foto kemasan biasa via AI). | Menghilangkan friksi packaging dan meyakinkan roaster mempromosikan Brewwhile ke pembelinya secara gratis. |
| **Tahap Lanjut (V2.0+, Setelah Brewer Ramai):**<br>**1. Promoted / Featured Bean Slot** | **Berbasis Slot / Kampanye** | Muncul sebagai rekomendasi utama saat stok biji brewer di `#B1` hampir habis (`≤ 25g`) atau di tab Peta Paspor (`#PETA_02`). | Roastery hanya membayar iklan saat traffic & niat beli (*high-intent*) di aplikasi sudah terbukti tinggi. |
| **2. Affiliate / Komisi Penjualan** | **Komisi per Transaksi** | Roastery gratis pasang produk; Brewwhile mengambil komisi hanya ketika tombol `Re-Order` menghasilkan transaksi pembelian biji. | *Zero-risk* bagi roastery (hanya bayar jika kopinya laku). |
| **3. Roaster Analytics Pro** | **Rp 79.000 / bln** *(opsional V2+)* | Data demografi penyeduh (kota mana paling banyak seduh kopi mereka, persentase rating *Sweet Spot* vs *Asam*). | Bernilai tinggi untuk R&D roastery setelah data seduhan komunitas terkumpul masif. |

### 2.3 Lini 3: Petani & Koperasi Kebun (100% Gratis — Fokus Traceability)
| Komponen | Biaya untuk Petani | Mekanisme & Alasan |
| :--- | :--- | :--- |
| **Aplikasi & Fitur Meja Jemur** | **Rp 0 (100% Gratis Selamanya)** | Pendaftaran lot panen (`#P2`), mode offline pelosok (`#P4`), dan cetak Lot Harvest Card (`#P3`/`#T5`) bebas biaya untuk mendorong adopsi massal petani lokal serta memperkaya data *Origin-to-Cup*. |
| **Transaksi Marketplace / Komisi (`#P5`)** | **Ditunda (Out of Scope)** | Fitur checkout sampel B2B dengan komisi/escrow tidak disertakan terlebih dahulu agar solo developer terhindar dari kompleksitas logistik & pencairan dana. |

---

## 3. PROFIL PENGGUNA & MATRIKS HAK AKSES

| Fitur / Layar | Brewer Gratis | Brewer Pro / Token | Roaster (Tahap Awal V1) | Roaster Pro (V2+) | Petani (Semua) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Alur Cepat Foto & Manual (`#B2B`)** | **Bebas** | **Bebas** | **Bebas** | **Bebas** | **Bebas** |
| **Interactive Timer HUD (`#B4`)** | **Bebas** | **Bebas** | **Bebas** | **Bebas** | **Bebas** |
| **Story Generator 9:16 (`#B5`, `#T1-#T6`)** | **Bebas** | **Bebas** | **Bebas** | **Bebas** | **Bebas** |
| **AI Dial-in Grinder (`#B3`)** | 5x / bulan | **Unlimited** | 5x (Personal) | **Unlimited** | **Bebas (Seduh Sendiri)** |
| **Peta Paspor (Nusantara & Dunia)** | 8 Origin | **Full + Dynamic** | 8 Origin | Full + Dynamic | Full + Dynamic |
| **Rilis Batch & Kartu Story (`#R2`, `#R3`)** | ❌ | ❌ | **Gratis Unlimited** | **Gratis Unlimited** | ❌ |
| **QR Stiker Opsional & Link Toko (`#R4`)** | ❌ | ❌ | **Gratis** | **Gratis** | ❌ |
| **Featured Bean & Analitik Pasar** | ❌ | ❌ | ❌ | **Berbayar (V2+)** | ❌ |
| **Pencatatan Meja Jemur Offline (`#P4`)** | ❌ | ❌ | ❌ | ❌ | **Bebas** |
| **Registrasi Lot & Harvest Card (`#P2`, `#P3`)** | ❌ | ❌ | ❌ | ❌ | **Bebas** |

---

## 4. ARSITEKTUR ALUR BISNIS (CROSS-LINI HANDSHAKE LOOP)

```
[ PETANI: Meja Jemur Kebun ] 
  │  Mode Offline (#P4) ➔ Registrasi Lot Panen (#P2) ➔ Lot Harvest Card (#P3/#T5)
  │  (Menghasilkan Kode Lot: #AGP-26-W1)
  ▼
[ ROASTERY: Ruang Sangrai ]
  │  Klaim Kode Lot (#R2B) ➔ Auto-Pull Elevasi 1.400 mdpl, Kadar Air 10.8%, Varietas
  │  Input Profil Sangrai Agtron 74 & Rekomendasi Klik 14 ➔ Rilis Batch (#R2)
  │  Cetak Roast Release Card (#R3/#T4) & Cetak Stiker QR Kemasan 4x4 cm (#R4)
  ▼
[ KONSUMEN / HOME BREWER ]
  │  (A) Beli Kopi Roaster Partner ➔ Scan QR Kemasan Fisik ➔ AI Dial-in GRATIS UNLIMITED
  │  (B) Beli Kopi Bebas ➔ Scan Kemasan (Pakai Kuota 5x atau Token Rp 9.900)
  │  (C) Seduh Kasual / Kafe ➔ Foto Cepat + Catat Manual ➔ Langsung Share 9:16 (Tanpa Kuota)
  ▼
[ BREW TIMER & PASPOR GAMIFIKASI ]
  │  Timer Degassing, Pour, Drawdown (#B4) ➔ Kalibrasi Rasa & Auto-Deduct -15g (#B4B)
  │  Buka Stempel Paspor (#PETA_03) ➔ Bagikan Story 9:16 (#B5) ke Instagram
  ▼
[ VIRAL LOOP ]
  Teman di Instagram melihat Story ➔ Tertarik mencoba resep ➔ Download Brewwhile
```

---

## 5. KATALOG 25 LAYAR & SPESIFIKASI FUNGSIONAL

### 5.1 Modul Auth & Switch Peran (3 Layar)
1. **`#01_AUTH_LOGIN`:** Login Google One-Tap, Apple Sign-in, Email/Password, 3 tombol Quick Demo Switcher.
2. **`#02_AUTH_REGISTER`:** Registrasi nama, @handle, pemilihan peran (Brewer, Roaster, Petani) + checkbox *dual-role* seduh harian.
3. **`#03_PROFILE_SWITCH` (`#screen-profile`):** Tampilan profil aktif, tab switch perspektif 3-lini, daftar alat seduh (*My Brew Gear: Timemore C2, V60, Stagg*), tombol upgrade akun.

### 5.2 Modul Lini 1: Home Brewer (8 Layar Inti)
4. **`#B1_HOME_FEED`:** Story bubble origin, kartu biji aktif (-15g per seduh + badge Peak Flavor Day + tombol Re-Order), feed komunitas + tombol `Clone Resep`, floating bottom nav.
5. **`#B2_AI_SCANNER` (`#screen-scan`):** Viewfinder kamera 2-mode: Mode default `Foto & Share Cepat` (ke #B2B) vs Mode `Scan Biji (AI Dial-in)` (ke #B3).
6. **`#B2B_INPUT_MANUAL_&_KAFE` (`#screen-manual_cafe`):** Panel 1 Form Catatan Manual (Biji, Roaster, Momen, Rasa) dengan CTA Utama `Buat Story 9:16 & Share (#B5)` (skip timer & kuota) dan Panel 2 Check-in Kafe.
7. **`#B3_AI_DIAL_IN` (`#screen-dialin`):** Selector grinder, rekomendasi klik, rasio 1:15, suhu 90°C, pengecekan kuota gratis / badge roaster verified.
8. **`#B3B_COMMUNITY_DIALIN` (`#screen-comm_dialin`):** Leaderboard konsensus klik grinder komunitas (68% klik 14, dll.) + tombol `Terapkan Resep`.
9. **`#B4_BREW_TIMER` (`#screen-timer`):** Jam melingkar interaktif, fase multi-pour (Bloom, Pour, Drawdown), getaran haptic.
10. **`#B4B_TASTE_COMPASS` (`#screen-taste`):** Kompas evaluasi rasa 3 detik (Asam / Pas / Pahit) + feedback animasi pemotongan stok biji (-15g).
11. **`#B5_STORY_PASSPORT` (`#screen-story`):** Kanvas 9:16 dengan 3 template foto (Cinematic, Dashboard, Editorial) + tombol simpan galeri / share Instagram.

### 5.3 Modul Peta Paspor Kopi (Nusantara & World Origin) (4 Layar)
12. **`#PETA_01_ARCHIPELAGO_MAP` (`#screen-passport`):** 
    - **Tab 1: Paspor Nusantara:** Peta SVG kepulauan Indonesia + 14 pin radar gunung kopi aktif + filter regional pulau (Sumatra, Jawa, Bali-NTT, Sulawesi, Papua).
    - **Tab 2: Paspor Dunia (World Bean Belt):** Peta sabuk kopi global (Afrika, Amerika Latin, Asia Pasifik) dengan pin origin dunia (Ethiopia Guji/Yirgacheffe, Colombia Huila/Geisha, Kenya, Panama, Guatemala, Brazil) & stempel visa imigrasi retro.
13. **`#PETA_02_ORIGIN_INSPECTOR`:** Detail elevasi, varietas, partner roastery, tasting notes, dan tombol `Seduh Origin Ini` (berlaku untuk origin lokal maupun internasional).
14. **`#PETA_03_STAMPS_ALBUM`:** Grid album fisik digital 2 tab: Stempel Emas Gunung Nusantara (34 Slot) & Stempel Visa Paspor Dunia (Global Stamp Vault + Dynamic Stamp otomatis untuk origin import langka).
15. **`#PETA_04_GAMIFICATION_TIERS` (`#screen-passport_tiers`):** Milestone level penjelajah: *Penjelajah Jawa*, *Master Bukit Barisan*, *World Coffee Traveler*, *Global Connoisseur*.
16. **`#T6_PASSPORT_CERT` (`#screen-passport_cert`):** Sertifikat kelulusan penjelajah origin nusantara / dunia 9:16 dengan medali emas 3D.

### 5.4 Modul Lini 2: Roastery Partner (5 Layar)
17. **`#R1_ROASTERY_DASHBOARD` (`#screen-roast_home`):** Statistik batch sangrai aktif, katalog produk, counter pembeli.
18. **`#R2_BATCH_RELEASE_FORM` (`#screen-roast_form`):** Input profil sangrai Agtron, tasting notes, rekomendasi klik grinder.
19. **`#R2B_LOT_HANDSHAKE` (`#screen-roast_handshake`):** Lookup kode lot petani (#AGP-26-W1) untuk auto-import data kebun ke form batch.
20. **`#R3_ROAST_RELEASE_CARD` (`#screen-roast_card`):** Preview Roast Release Card 9:16 (`#T4`) berlogo verified roastery.
21. **`#R4_QR_&_MARKETPLACE` (`#screen-roast_qr`):** Generator stiker QR kemasan 4x4 cm + pilihan link toko (Tokopedia, Shopee, WA) + simulasi scan pembeli.

### 5.5 Modul Lini 3: Petani & Processor Kebun (5 Layar)
22. **`#P1_FARMER_DASHBOARD` (`#screen-proc_home`):** Meja jemur aktif, status lot ceri, tombol *dual-role* `Seduh Sendiri`.
23. **`#P2_LOT_RELEASE_FORM` (`#screen-proc_form`):** Registrasi kode lot, elevasi kebun, kadar air %, metode pengolahan.
24. **`#P3_LOT_HARVEST_CARD` (`#screen-proc_card`):** Sertifikat meja jemur 9:16 (`#T5`) lengkap dengan strip cuaca dan nama koperasi.
25. **`#P4_OFFLINE_&_WEATHER` (`#screen-proc_offline`):** Mode offline draft lokal, log suhu meja jemur (24°C/16°C), kelembaban RH 65%, auto-sync online.
26. **`#P5_B2B_SAMPLE_INQUIRY` (`#screen-proc_b2b` — *Ditunda / Future Scope*):** Kartu profil skor Q-Grader SCA & info kontak koperasi (tanpa sistem checkout/komisi in-app terlebih dahulu).

---

## 6. SPESIFIKASI GENERATOR STORY 9:16 (6 TEMPLATE BEBAS WATERMARK)

Semua template diekspor dalam resolusi standar **1080 × 1920 px (9:16)** menggunakan `RepaintBoundary` Flutter:
- **`#T1_CINEMATIC` (Brewer):** Foto seduhan mendominasi layar penuh, badge Paspor #Origin, badge `DIAL-IN` / `MANUAL NOTE`, 4 parameter seduh transparan.
- **`#T2_DASHBOARD_HUD` (Brewer):** Vektor topografi kontur SVG, kurva ekstraksi seduh SVG, target waktu 02:18, barcode telemetri, cyber yellow theme.
- **`#T3_EDITORIAL` (Brewer):** Layout majalah minimalis estetik (*Kinfolk style*), frame polaroid, stempel origin tinta emas retro.
- **`#T4_ROAST_RELEASE` (Roastery):** Watermark resmi roastery, spesifikasi Agtron, rekomendasi klik grinder, tombol hijau direct buy Tokopedia/Shopee.
- **`#T5_LOT_HARVEST` (Petani):** Badge verifikasi koperasi, nomor lot unik, elevasi MASL, widget strip cuaca & kelembaban meja jemur.
- **`#T6_PASSPORT_CERT` (Paspor):** Sertifikat penjelajah nusantara berbingkai emas, nama pengguna, gelar resmi, sebaran pulau.

---

## 7. DESAIN SKEMA BASIS DATA (SUPABASE POSTGRESQL DDL)

```sql
-- 1. TABEL PROFIL & SUBSCRIPTION STATE
CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username TEXT UNIQUE NOT NULL,
  full_name TEXT NOT NULL,
  avatar_url TEXT,
  primary_role TEXT NOT NULL DEFAULT 'brewer' CHECK (primary_role IN ('brewer', 'roaster', 'farmer')),
  enable_brewer_mode BOOLEAN DEFAULT TRUE,
  subscription_tier TEXT DEFAULT 'free' CHECK (subscription_tier IN ('free', 'weekly_pass', 'monthly_pro', 'annual_pro', 'lifetime')),
  subscription_expires_at TIMESTAMPTZ,
  ai_monthly_quota_used INT DEFAULT 0,
  token_quota_remaining INT DEFAULT 0,
  is_lifetime_founder BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. TABEL LOT PANEN PETANI (LINI 3)
CREATE TABLE farmer_lots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  farmer_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  lot_code TEXT UNIQUE NOT NULL,
  origin_name TEXT NOT NULL,
  region TEXT NOT NULL,
  elevation_masl INT NOT NULL,
  process_type TEXT NOT NULL,
  moisture_rate NUMERIC(4,2),
  harvest_date DATE,
  q_score NUMERIC(4,2),
  stock_kg INT,
  sample_price_idr INT DEFAULT 65000,
  weather_log JSONB,
  photo_url TEXT,
  sync_status TEXT DEFAULT 'synced',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. TABEL BATCH ROASTERY (LINI 2)
CREATE TABLE roaster_batches (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  roaster_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  linked_lot_id UUID REFERENCES farmer_lots(id),
  batch_name TEXT NOT NULL,
  roast_profile TEXT NOT NULL,
  agtron_number INT,
  roast_date DATE NOT NULL,
  dialin_grind_clicks INT,
  dialin_ratio TEXT DEFAULT '1:15',
  dialin_temp INT DEFAULT 90,
  tasting_notes TEXT[],
  tokopedia_url TEXT,
  shopee_url TEXT,
  qr_code_svg TEXT,
  is_paid_release BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. TABEL RAK BIJI BREWER (LINI 1)
CREATE TABLE user_beans (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  linked_batch_id UUID REFERENCES roaster_batches(id),
  bean_name TEXT NOT NULL,
  roaster_name TEXT NOT NULL,
  origin_name TEXT NOT NULL,
  initial_stock_g INT DEFAULT 100,
  current_stock_g INT DEFAULT 100,
  roast_date DATE,
  photo_url TEXT,
  is_partner_bean BOOLEAN DEFAULT FALSE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. TABEL LOG SEDUH (BREW JOURNALS)
CREATE TABLE brew_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  bean_id UUID REFERENCES user_beans(id),
  grinder_model TEXT NOT NULL,
  grind_clicks INT NOT NULL,
  water_ratio TEXT NOT NULL,
  water_temp INT NOT NULL,
  brew_duration_sec INT NOT NULL,
  taste_evaluation TEXT CHECK (taste_evaluation IN ('sour', 'sweet_spot', 'bitter')),
  gram_deducted INT DEFAULT 15,
  is_manual_quick_flow BOOLEAN DEFAULT FALSE,
  story_template_used TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 6. TABEL STEMPEL PASPOR & GAMIFIKASI (NUSANTARA & INTERNASIONAL)
CREATE TABLE user_passport_stamps (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  origin_type TEXT NOT NULL DEFAULT 'nusantara' CHECK (origin_type IN ('nusantara', 'international')),
  origin_id INT,                  -- 1 sampai 34 untuk nusantara, atau ID origin dunia
  origin_name TEXT NOT NULL,      -- Argopuro, Kerinci, Yirgacheffe, Huila, dll.
  country_name TEXT NOT NULL DEFAULT 'Indonesia', -- Indonesia, Ethiopia, Colombia, dll.
  region_island TEXT,             -- Sumatra, Jawa / Oromia, Huila, Nyeri
  flag_emoji TEXT DEFAULT '🇮🇩',   -- 🇮🇩, 🇪🇹, 🇨🇴, 🇰🇪, 🇵🇦
  is_dynamic_stamp BOOLEAN DEFAULT FALSE, -- True jika origin langka di luar katalog standar
  unlock_count INT DEFAULT 1,
  first_brewed_at TIMESTAMPTZ DEFAULT NOW(),
  last_brewed_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, origin_name)
);

-- 7. TABEL TRANSAKSI & ENTITLEMENT IAP (REVENUECAT WEBHOOK)
CREATE TABLE payment_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  revenuecat_event_id TEXT UNIQUE NOT NULL,
  store_provider TEXT NOT NULL CHECK (store_provider IN ('apple_iap', 'google_play')),
  product_id TEXT NOT NULL, -- 'bw_token_15x', 'bw_7day_pass', 'bw_monthly_pro', 'bw_annual_pro', 'bw_lifetime_founder'
  currency TEXT DEFAULT 'IDR',
  price_amount NUMERIC(12,2) NOT NULL,
  status TEXT DEFAULT 'completed' CHECK (status IN ('completed', 'renewed', 'cancelled', 'refunded')),
  purchased_at TIMESTAMPTZ DEFAULT NOW()
);
```

---

## 8. SCOPE PENGEMBANGAN BERTAHAP (ROADMAP SOLO DEVELOPER)

Agar Anda tidak *burnout* dan bisa menguji aplikasi secepat mungkin, pengembangan dibagi ke dalam **3 Fase Terukur**:

```
[ FASE 1: MVP SIAP TESTING ] ──► [ FASE 2: RILIS PUBLIK V1.0 ] ──► [ FASE 3: FULL ECOSYSTEM V2.0 ]
  • Fokus: Lini 1 Brewer Core      • Fokus: Store Launch & Payment   • Fokus: Lini 3 Petani Offline
  • Closed Testing 20 Tester       • In-App Purchase & QRIS Live     • Lini 2 Roaster QR Komersial
  • TestFlight iOS (Mac)           • Full 34 Origin Paspor           • B2B Direct Trade 500g
```

---

### FASE 1: MVP SIAP TESTING (Tahap Uji Coba - Bulan 1)
**Tujuan Utama:** Menghasilkan file APK/AAB dan TestFlight yang stabil untuk memenuhi syarat **Closed Testing 20 Tester selama 14 hari di Google Play Console** dan uji coba di iPhone teman via TestFlight.

#### Fitur yang Masuk Scope Fase 1:
1. **Autentikasi & Setup Akun:**
   - Sign-in with Apple & Google One-Tap via Supabase Auth.
   - Layar profil sederhana & setting alat seduh (Grinder & Dripper).
2. **Kamera 2-Mode & Alur Cepat Foto (`#B2` & `#B2B`):**
   - Mode `Foto & Share Cepat` (Ambil foto / pilih galeri ➔ isi form manual ➔ langsung share Story 9:16).
   - Mode `Scan Biji AI Dial-in` (Foto kemasan ➔ diproses oleh Supabase Edge Function + Google Gemini 1.5 Flash).
3. **AI Dial-in & Brew Timer Interaktif (`#B3` & `#B4`):**
   - Rekomendasi klik untuk Timemore C2, Comandante, Kingrinder.
   - Jam melingkar multi-pour (Bloom, Pour, Drawdown) dengan animasi dan getaran haptic.
   - Kompas Rasa 3 Detik (`#B4B`) & simulasi pemotongan stok biji (-15g).
4. **Pabrik Story 9:16 Gratis (`#B5`):**
   - 3 Template Foto Utama: *1. Cinematic*, *2. Dashboard (Kurva Ekstraksi & Topo)*, *3. Editorial*.
   - Ekspor gambar client-side via `RepaintBoundary` langsung ke galeri / Instagram.
5. **Peta Paspor Nusantara (Versi Uji Coba):**
   - Peta kepulauan SVG dengan 8 origin pertama aktif.
   - Buka stempel otomatis setelah seduhan selesai.
6. **Sistem Kuota & Sandbox Payment:**
   - Kuota gratis 5x AI Dial-in / bulan.
   - Pop-up simulasi upgrade saat kuota habis (Sandbox Midtrans QRIS Rp 9.900).

#### Milestone Selesai Fase 1:
- [x] Aplikasi di-build sukses via Mac (`flutter build ipa` & `flutter build appbundle`).
- [x] Di-upload ke Google Play Console (Closed Testing) & Apple TestFlight.
- [x] 20 tester menguji aplikasi selama 14 hari tanpa crash fatal.

---

### FASE 2: RILIS PUBLIK V1.0 (Peluncuran Pasar & Monetisasi - Bulan 2)
**Tujuan Utama:** Aplikasi lolos review resmi dan terbit di Google Play Store & Apple App Store secara publik dengan sistem pembayaran riil aktif.

#### Fitur yang Masuk Scope Fase 2:
1. **Sistem Pembayaran Produksi (Payment Live):**
   - Integrasi Midtrans / Xendit QRIS resmi untuk pasar Indonesia.
   - Produk Aktif:
     - *7-Day Brew Pass (Rp 9.900)*
     - *Token 15x Seduh (Rp 9.900)*
     - *Monthly Pro (Rp 24.900/bln)*
     - *Lifetime Founder Pass (Rp 249.000) - Terbatas 100 Pembeli*.
2. **Peta Paspor Nusantara Lengkap (34 Origin):**
   - 34 pin gunung kopi di seluruh pulau (Sumatra, Jawa, Bali-NTT, Sulawesi, Papua).
   - Layar Inspector Origin (`#PETA_02`) dan Album 34 Stempel (`#PETA_03`).
   - Sertifikat Kelulusan Milestone Explorer 9:16 (`#T6_PASSPORT_CERT`).
3. **Komunitas & Konsensus Dial-in (`#B3B`):**
   - Histogram persentase klik grinder yang dipakai user lain.
   - Fitur `Clone Resep` langsung dari postingan feed teman di `#B1`.
4. **Lini 2: Roastery Partner (Gratis 100% sebagai Growth Engine):**
   - Dashboard Roastery (`#R1`) & Form Rilis Batch (`#R2`) gratis tanpa batas kuota di awal.
   - **Seeded Catalog:** Admin memasukkan 10–20 biji populer dari roastery Indonesia agar AI Scan kemasan langsung mengenali biji sejak hari pertama, dan roastery bisa melakukan *Claim Profile*.
   - Generator Stiker QR Kemasan Fisik 4x4 cm (`#R4`) opsional & link toko online gratis.
   - **Fitur The Loophole Aktif:** Pembeli foto/scan kemasan roaster mitra ➔ seduh AI 100% gratis tanpa potong kuota!

#### Milestone Selesai Fase 2:
- [x] App berstatus **LIVE** di Google Play Store dan Apple App Store.
- [x] Transaksi QRIS pertama dari **Brewer (Lini 1)** berhasil masuk ke rekening bank Anda.
- [x] Minimal 5–10 Roastery lokal mengklaim profilnya & membagikan kartu `#T4` ke followers IG mereka.

---

### FASE 3: FULL ECOSYSTEM V2.0 (Skala Penuh - Bulan 3+)
**Tujuan Utama:** Menghubungkan seluruh rantai hulu-hilir kopi serta mengaktifkan monetisasi B2B berbasis performa setelah basis user Brewer sudah ramai (>2.000 MAU).

#### Fitur yang Masuk Scope Fase 3:
1. **Lini 3: Petani & Meja Jemur Kebun Pelosok:**
   - Dashboard Meja Jemur Petani (`#P1`).
   - **Mode Offline Draft Lokal (Drift SQLite):** Pencatatan suhu kebun (24°C/16°C), kelembaban (RH 65%), dan durasi fermentasi tanpa sinyal 4G (`#P4`).
   - Auto-Sync otomatis saat HP mendeteksi koneksi internet.
   - Form Registrasi Lot Panen Meja Jemur (`#P2`).
   - Cetak Lot Harvest Card 9:16 (`#P3` / `#T5`).
2. **Cross-Lini Traceability Handshake (`#R2B`):**
   - Roastery cukup mengetik/scan Kode Lot Petani (`#AGP-26-W1`) ➔ data kebun otomatis tertarik ke kemasan roaster.
3. **Monetisasi Roastery Tahap Lanjut (Performance & Analytics):**
   - **Promoted / Featured Bean Slot:** Rekomendasi biji otomatis saat stok brewer di `#B1` menipis (`≤ 25g`).
   - **Affiliate / Komisi Penjualan:** Komisi dari klik `Re-Order` yang berujung pembelian.
   - **Roaster Analytics Pro (Rp 79.000/bln):** Data kota penyeduh & rasio kalibrasi rasa komunitas.
4. **Catatan Out-of-Scope:** Fitur Marketplace B2B Green Bean (`#P5` in-app checkout & komisi) ditunda hingga ekosistem user & roastery stabil.

---

## 9. KEBUTUHAN NON-FUNGSIONAL (NFR) & STANDAR RILIS

1. **Performa Render 60 FPS:** Rendering peta SVG dan animasi timer harus mulus di perangkat Android RAM 3GB/4GB (minimalkan *rebuild widget* di Flutter).
2. **Kecepatan Generator Story 9:16:** Konversi widget kartu ke file PNG/JPG via `RepaintBoundary` wajib selesai dalam waktu **< 800 ms**.
3. **Keamanan Kunci API:** API Key Google Gemini 1.5 Flash wajib disimpan di *Environment Variables* Supabase Edge Function, tidak boleh ada di source code Flutter.
4. **Resiliensi Timer Seduh:** Animasi dan hitung mundur timer seduh harus tetap berjalan tepat waktu meskipun layar mati atau pengguna membuka aplikasi lain (*Foreground Service / Notification Timer*).
5. **Kepatuhan Privasi Apple & Google:**
   - Menyediakan fitur *Hapus Akun & Data Pengguna* langsung dari menu profil (syarat mutlak Apple App Store).
   - Halaman *Privacy Policy* aktif yang menjelaskan penggunaan kamera murni untuk pemindaian label kopi dan pembuatan story.

---

## 10. LAMPIRAN SPESIFIKASI TEKNIS TERKUNCI & KESIAPAN PASAR GLOBAL

### 10.1 Billing Resmi: Apple IAP & Google Play Billing (via RevenueCat)
- **SDK:** `purchases_flutter` (RevenueCat), gratis hingga pendapatan bulanan \$2.500/bln.
- **Small Business Fee Program (15%):** Wajib mendaftar *Apple App Store Small Business Program* dan *Google Play 15% Service Fee* sebelum peluncuran publik.
- **Pemetaan Produk Store:**
  - `bw_token_15x` (*Consumable*): Rp 9.900 – Rp 12.000 (atau \$1.99 Global).
  - `bw_7day_pass` (*Consumable / Non-Renewing*): Rp 9.900 – Rp 12.000 (atau \$1.99 Global).
  - `bw_monthly_pro` (*Auto-Renewing*): Rp 24.900 – Rp 29.000/bln (atau \$3.99/bln Global).
  - `bw_annual_pro` (*Auto-Renewing*): Rp 149.000/thn (atau \$29.99/thn Global).
  - `bw_lifetime_founder` (*Non-Consumable*): Rp 249.000 (atau \$29.99 Global) + dukungan tombol **Restore Purchases**.

### 10.2 Aturan Pemotongan & Reset Kuota AI
1. **Titik Pemotongan:** Kuota terpotong saat Edge Function AI berhasil mengembalikan rekomendasi resep ke `#B3` (bukan saat timer selesai). Jika AI gagal/foto buram, kuota **tidak dipotong**.
2. **Urutan Prioritas:** Gunakan **Kuota Gratis Bulanan (5x)** terlebih dahulu, baru memotong **Token 15x** (`token_quota_remaining`).
3. **Jadwal Reset:** Kuota gratis 5x direset otomatis setiap tanggal 1 pukul 00:00 WIB (atau via cron database).
4. **Pengecualian Roastery Partner:** Biji dari Roastery Partner terverifikasi gratis AI Dial-in selamanya tanpa memotong kuota.

### 10.3 Kontrak Data AI Vision (`scan-bean`), Fallback & Daftar Grinder V1
- **Fallback Foto Gagal (`#B2`):** Jika `confidence_score < 0.5` atau objek bukan kemasan kopi, UI menampilkan pesan: **"Label kurang jelas, silakan lengkapi manual"** lalu mengarahkan ke `#B2B` **tanpa memotong kuota AI**.
- **Kontrak JSON Response Baku (Supabase Edge Function ➔ Flutter):**
```json
{
  "is_valid_coffee_label": true,
  "confidence_score": 0.94,
  "bean_name": "Argopuro Walida Anaerobic",
  "roaster_name": "Space Roastery",
  "origin_type": "nusantara",
  "origin_id": 15,
  "origin_name": "Argopuro",
  "country_name": "Indonesia",
  "elevation_masl": 1400,
  "process_type": "Anaerobic Natural",
  "roast_level": "Light-Medium",
  "tasting_notes": ["Peach", "Jasmine", "Wild Honey"],
  "dial_in_recommendation": {
    "grinder_model": "Timemore C2",
    "grind_clicks": 14,
    "ratio": "1:15",
    "water_temp_c": 90,
    "dose_g": 15,
    "water_ml": 225,
    "pour_stages": [
      { "stage": "Bloom", "start_sec": 0, "end_sec": 45, "target_ml": 45 },
      { "stage": "Main Pour", "start_sec": 45, "end_sec": 95, "target_ml": 150 },
      { "stage": "Drawdown", "start_sec": 95, "end_sec": 138, "target_ml": 225 }
    ]
  }
}
```
- **Daftar Grinder Resmi V1 (Lokal & Global):**
  1. *Timemore C2 / C3* (Rentang V60: `12–18 klik`, Default: `14 klik`)
  2. *Comandante C40 MK4* (Rentang V60: `20–28 klik`, Default: `24 klik`)
  3. *Kingrinder K6* (Rentang V60: `85–110 klik`, Default: `95 klik`)
  4. *1Zpresso JX-Pro / Q2* (Rentang V60: `2.4.0–3.2.0` / `18–24 klik`)
  5. *Fellow Ode Gen 2* (Rentang V60: `4.0–6.0`, Default: `5.0`) — *pasar global*
  6. *Baratza Encore* (Rentang V60: `14–20`, Default: `16`) — *pasar global*

### 10.4 Onboarding & Empty State User Baru (0 Data)
- Setelah login/daftar pertama kali, tampilkan 1 langkah cepat *Setup Meja Seduh* (pilih 1 Grinder & 1 Dripper utama).
- Jika rak biji di `#B1` masih kosong (0 biji), tampilkan kartu ajakan bersih bertuliskan **"Tambah Biji Pertamamu"** (*"Belum ada stok biji di rakmu. Scan bungkus kopi atau catat seduhan pertamamu sekarang!"*) dengan tombol CTA ke `#B2` (Kamera/Scan) dan `#B2B` (Input Manual).

### 10.5 Kesiapan Pasar Global (*Internationalization & Positioning*)
- **Bilingual Sejak Hari ke-1 (`id` & `en`):** Seluruh teks UI Flutter wajib menggunakan `flutter_localizations` (`.arb`), dilarang *hardcode* string bahasa Indonesia di widget.
- **Smart Default Tab Paspor:**
  - User wilayah Indonesia (`id`): Tab default Paspor adalah **Paspor Nusantara** (Tab 2: World Origin).
  - User global (`en` / non-ID): Tab default Paspor otomatis membuka **World Bean Belt Passport** (Tab 2: Indonesian Origins sebagai koleksi eksotis).
- **Multi-Currency Otomatis:** Apple IAP dan Google Play Billing otomatis mengonversi harga berdasarkan negara akun user (USD, EUR, JPY, AUD, SGD).

---

## 11. MASTER DATA REFERENSI V1 (PETA PASPOR & GRINDER)

### 11.1 Daftar Pasti 34 Origin Kopi Nusantara (Peta SVG `#PETA_01`)
*Koordinat `(X%, Y%)` dipetakan relatif terhadap kanvas peta kepulauan Indonesia `100 × 100` agar seluruh pin akurat tanpa tumpang tindih.*

| ID | Nama Origin / Gunung | Provinsi / Wilayah | Pulau | Kisaran Elevasi | Koordinat Peta `(X%, Y%)` |
| :---: | :--- | :--- | :--- | :--- | :---: |
| **1** | **Gayo** | Aceh Tengah & Bener Meriah | Sumatra | 1.300–1.700 mdpl | `(9%, 16%)` |
| **2** | **Mandheling** | Mandailing Natal, Sumut | Sumatra | 1.100–1.500 mdpl | `(13%, 26%)` |
| **3** | **Lintong** | Humbang Hasundutan, Sumut | Sumatra | 1.300–1.550 mdpl | `(12%, 23%)` |
| **4** | **Sidikalang** | Dairi, Sumatra Utara | Sumatra | 1.200–1.500 mdpl | `(11%, 21%)` |
| **5** | **Simalungun** | Simalungun, Sumatra Utara | Sumatra | 1.200–1.450 mdpl | `(14%, 22%)` |
| **6** | **Karo / Sinabung** | Tanah Karo, Sumatra Utara | Sumatra | 1.300–1.600 mdpl | `(12%, 19%)` |
| **7** | **Solok Radjo** | Solok Selatan, Sumbar | Sumatra | 1.350–1.650 mdpl | `(17%, 38%)` |
| **8** | **Kerinci** | Kayu Aro, Jambi | Sumatra | 1.400–1.750 mdpl | `(18%, 42%)` |
| **9** | **Jangkat** | Merangin, Jambi | Sumatra | 1.200–1.500 mdpl | `(20%, 44%)` |
| **10** | **Pasemah / Pagaralam** | Gunung Dempo, Sumsel | Sumatra | 1.200–1.600 mdpl | `(22%, 49%)` |
| **11** | **Kepahiang** | Bengkulu | Sumatra | 1.000–1.400 mdpl | `(20%, 48%)` |
| **12** | **Liwa / Lampung Barat** | Bukit Barisan Selatan, Lampung | Sumatra | 1.000–1.350 mdpl | `(25%, 56%)` |
| **13** | **Halimun** | Sukabumi–Bogor, Jawa Barat | Jawa | 1.100–1.450 mdpl | `(30%, 66%)` |
| **14** | **Puntang** | Banjaran, Bandung Selatan | Jawa | 1.300–1.650 mdpl | `(33%, 68%)` |
| **15** | **Manglayang** | Bandung Timur, Jawa Barat | Jawa | 1.250–1.550 mdpl | `(34%, 66%)` |
| **16** | **Pangalengan** | Bandung Selatan, Jawa Barat | Jawa | 1.400–1.700 mdpl | `(32%, 69%)` |
| **17** | **Garut / Papandayan** | Garut, Jawa Barat | Jawa | 1.300–1.600 mdpl | `(35%, 69%)` |
| **18** | **Ciwidey** | Rancabali, Jawa Barat | Jawa | 1.400–1.650 mdpl | `(31%, 68%)` |
| **19** | **Temanggung** | Sindoro–Sumbing, Jateng | Jawa | 1.200–1.600 mdpl | `(39%, 67%)` |
| **20** | **Dieng / Wonosobo** | Dataran Tinggi Dieng, Jateng | Jawa | 1.500–2.000 mdpl | `(38%, 66%)` |
| **21** | **Muria** | Kudus–Jepara, Jawa Tengah | Jawa | 900–1.300 mdpl | `(41%, 64%)` |
| **22** | **Merapi / Merbabu** | Boyolali–Sleman, Jateng/DIY | Jawa | 1.200–1.600 mdpl | `(41%, 69%)` |
| **23** | **Arjuno** | Pasuruan–Malang, Jawa Timur | Jawa | 1.300–1.650 mdpl | `(46%, 69%)` |
| **24** | **Argopuro** | Situbondo–Probolinggo, Jatim | Jawa | 1.350–1.650 mdpl | `(49%, 70%)` |
| **25** | **Ijen Raung** | Bondowoso–Banyuwangi, Jatim | Jawa | 1.250–1.600 mdpl | `(51%, 71%)` |
| **26** | **Kintamani** | Bangli, Bali | Bali & NTT | 1.200–1.500 mdpl | `(54%, 72%)` |
| **27** | **Sembalun / Rinjani** | Lombok Timur, NTB | Bali & NTT | 1.100–1.500 mdpl | `(57%, 73%)` |
| **28** | **Tambora** | Dompu–Bima, NTB | Bali & NTT | 900–1.300 mdpl | `(61%, 73%)` |
| **29** | **Manggarai / Ruteng** | Flores Barat, NTT | Bali & NTT | 1.200–1.600 mdpl | `(65%, 74%)` |
| **30** | **Bajawa** | Ngada, Flores, NTT | Bali & NTT | 1.300–1.650 mdpl | `(67%, 75%)` |
| **31** | **Toraja** | Tana Toraja & Toraja Utara | Sulawesi | 1.400–1.850 mdpl | `(61%, 48%)` |
| **32** | **Enrekang / Kalosi** | Enrekang, Sulawesi Selatan | Sulawesi | 1.200–1.600 mdpl | `(60%, 51%)` |
| **33** | **Wamena** | Lembah Baliem, Papua Pegunungan | Papua | 1.500–2.000 mdpl | `(90%, 54%)` |
| **34** | **Moanemani / Dogiyai** | Papua Tengah | Papua | 1.400–1.800 mdpl | `(85%, 52%)` |

---

### 11.2 Daftar 15 Origin Utama World Bean Belt (Paspor Dunia)
*Ditambah mekanisme **Dynamic Country Stamp Fallback** jika AI mendeteksi negara di luar tabel ini.*

| ID | Negara | Region Ikonik | Bendera | Kisaran Elevasi | Koordinat Peta Dunia `(X%, Y%)` |
| :---: | :--- | :--- | :---: | :--- | :---: |
| **W1** | **Ethiopia** | Yirgacheffe, Guji, Sidama | 🇪🇹 | 1.750–2.200 mdpl | `(58%, 48%)` |
| **W2** | **Kenya** | Nyeri, Kirinyaga, Murang'a | 🇰🇪 | 1.500–2.100 mdpl | `(58%, 54%)` |
| **W3** | **Rwanda** | Nyamasheke, Gakenke | 🇷🇼 | 1.700–2.000 mdpl | `(55%, 55%)` |
| **W4** | **Burundi** | Kayanza, Ngozi | 🇧🇮 | 1.700–2.050 mdpl | `(55%, 57%)` |
| **W5** | **Yemen** | Haraz, Bani Matar | 🇾🇪 | 1.800–2.400 mdpl | `(61%, 44%)` |
| **W6** | **Colombia** | Huila, Cauca, Tolima, Quindío | 🇨🇴 | 1.500–2.100 mdpl | `(27%, 50%)` |
| **W7** | **Panama** | Boquete, Volcán Barú | 🇵🇦 | 1.500–1.950 mdpl | `(24%, 48%)` |
| **W8** | **Costa Rica** | Tarrazú, Central Valley | 🇨🇷 | 1.400–1.850 mdpl | `(22%, 47%)` |
| **W9** | **Guatemala** | Antigua, Huehuetenango | 🇬🇹 | 1.400–1.900 mdpl | `(19%, 43%)` |
| **W10** | **El Salvador** | Santa Ana, Apaneca-Ilamatepec | 🇸🇻 | 1.300–1.800 mdpl | `(20%, 45%)` |
| **W11** | **Honduras** | Copán, Marcala | 🇭🇳 | 1.300–1.700 mdpl | `(21%, 44%)` |
| **W12** | **Brazil** | Cerrado Mineiro, Sul de Minas | 🇧🇷 | 900–1.300 mdpl | `(34%, 63%)` |
| **W13** | **Peru** | Cajamarca, Cusco | 🇵🇪 | 1.500–2.000 mdpl | `(26%, 60%)` |
| **W14** | **Mexico** | Chiapas, Oaxaca | 🇲🇽 | 1.200–1.700 mdpl | `(17%, 40%)` |
| **W15** | **Vietnam / Thailand** | Đà Lạt (VN) / Chiang Rai (TH) | 🇻🇳 | 1.200–1.600 mdpl | `(77%, 45%)` |

---

## 12. DESIGN SYSTEM TOKENS, ARSITEKTUR FLUTTER & PANDUAN HANDOFF

### 12.1 Design System Tokens Resmi (Obsidian Slate)
| Token | Nilai | Penggunaan |
| :--- | :--- | :--- |
| **Primary Accent** | `#FF9500` (`0xFFFF9500`) | Tombol CTA utama, badge aktif, pin radar peta, ring timer. |
| **Primary Hover / Pressed** | `#E08400` (`0xFFE08400`) | State ditekan pada tombol utama. |
| **Canvas Background** | `#0B0D13` / `#0F1117` | Background utama setiap layar. |
| **Card Surface** | `#171A24` / `#12141C` | Kartu konten dengan gaya *squircle* (`BorderRadius.circular(24)`). |
| **Subtle Border** | `rgba(255,255,255,0.08)` | Garis tepi halus kartu. |
| **Text Primary / Muted** | `#FFFFFF` / `#94A3B8` | Teks utama putih bersih, sublabel slate abu-abu. |
| **Font UI & Display** | `Plus Jakarta Sans` | Seluruh judul, tombol, dan teks antarmuka. |
| **Font Data & Telemetry** | `Space Mono` | Angka timer, elevasi mdpl, klik grinder, rasio, dan kode lot. |
| **Aturan Ikonografi** | **Lucide Icons / Custom SVG** | Dilarang menggunakan emoji kartun di komponen UI inti (kecuali bendera negara pada Paspor Dunia). |

### 12.2 Arsitektur Proyek Flutter (`brewwhile_mobile`)
- **State Management:** **Riverpod (`flutter_riverpod`)** — ringan, aman compile-time, dan mudah diuji.
- **Navigasi:** **`go_router`** (deklaratif + mendukung deep link dari QR kemasan).
- **Struktur Folder (`feature-first`):**
```text
lib/
├── core/
│   ├── theme/          # AppColors, AppTypography, AppTheme (Obsidian Slate)
│   ├── l10n/           # app_id.arb & app_en.arb (Bilingual sejak hari ke-1)
│   ├── router/         # app_router.dart (go_router routes)
│   ├── constants/      # master_origins.dart, grinders_data.dart
│   └── services/       # supabase_service.dart, revenuecat_service.dart
├── features/
│   ├── auth/           # #01 Login, #02 Register, Onboarding Setup Meja Seduh
│   ├── home/           # #B1 Home Feed, Empty State ("Tambah Biji Pertamamu")
│   ├── scanner/        # #B2 Kamera 2-Mode, #B2B Input Manual & Kafe
│   ├── dialin/         # #B3 AI Dial-in, #B3B Community Leaderboard
│   ├── timer/          # #B4 Interactive Timer HUD, #B4B Taste Compass
│   ├── story_studio/   # #B5 Generator 9:16 (RepaintBoundary: Cinematic, Dashboard, Editorial)
│   ├── passport/       # #PETA_01-04 (Nusantara 34 & World Bean Belt) + #T6 Cert
│   ├── profile/        # #03 Profil, Switch 3-Lini, Hapus Akun
│   └── paywall/        # Paywall Sheet (RevenueCat: 7-Day Pass, Token 15x, Pro, Lifetime)
└── main.dart
```

### 12.3 Daftar Route Fase 1 (`go_router`)
- `/login` (`#01`), `/register` (`#02`), `/onboarding-gear`
- `/home` (`#B1`)
- `/scan` (`#B2`), `/manual-cafe` (`#B2B`)
- `/dialin` (`#B3`), `/dialin-community` (`#B3B`)
- `/timer` (`#B4`), `/taste` (`#B4B`)
- `/story` (`#B5`)
- `/passport` (`#PETA_01`), `/passport-tiers` (`#PETA_04`), `/passport-cert` (`#T6`)
- `/profile` (`#03`), `/paywall`

### 12.4 Checklist Environment Keys (`.env` & Supabase Secrets)
- **Di sisi Flutter (`.env` via `--dart-define`):**
  - `SUPABASE_URL`
  - `SUPABASE_ANON_KEY`
  - `REVENUECAT_IOS_KEY`
  - `REVENUECAT_ANDROID_KEY`
- **Di sisi Supabase Edge Functions (Secrets — JANGAN taruh di Flutter):**
  - `GEMINI_API_KEY`
  - `REVENUECAT_WEBHOOK_AUTH`

---
*Dokumen ini mengunci seluruh alur bisnis, monetisasi, spesifikasi teknis V1, master data 34 origin nusantara & dunia, design tokens, serta roadmap rilis aplikasi Brewwhile.*
