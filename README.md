# Kampung Wisata Keramik Dinoyo — Mobile App

Aplikasi mobile resmi berbasis **Flutter** untuk pengunjung dan pengelola **Kampung Wisata Keramik Dinoyo**, Kota Malang. Aplikasi ini merupakan bagian dari ekosistem sistem terintegrasi bersama **Dashboard Web Admin (Next.js 16)**, **REST API (Express.js 5 + Prisma)**, **Database MySQL (TiDB Cloud)**, dan **AI Kurator Keramik (Google Gemini + RAG)**.

- **Web Admin Produksi:** <https://keramikdinoyoweb.my.id>
- **API Produksi:** <https://api.keramikdinoyoweb.my.id/api>
- **Repositori Terkait:**
  - Frontend Web Admin: <https://github.com/Ilfasya2008/frontend-kampung-wisata-keramik-dinoyo-web-admin>
  - Backend REST API: <https://github.com/Ilfasya2008/backend-kampung-wisata-keramik-dinoyo-web-admin>

---

## Identitas Kelompok

- **Mata Kuliah:** Pemrograman Mobile (VTS50032) — UAS Semester Gasal 2025/2026
- **Program Studi / Kelas:** Teknologi Informasi / D3 Sistem Informasi — **T3F**, Fakultas Vokasi, Universitas Brawijaya
- **Kelompok:** 6

| Nama Anggota | NIM | Peran & Kontribusi |
| --- | --- | --- |
| **Mohammed Almeerzia Ilfasya** | `253140707111076` | Pengembangan sistem full-stack (Mobile Flutter, Web Admin, REST API, Database MySQL, Integrasi AI, & Deployment) |
| **Raymond Elroy Berutu** | `253140707111086` | Anggota Kelompok |
| **Muhammad Rafie Rahadian** | `253140707111073` | Anggota Kelompok |

---

## Deskripsi & Tujuan Project

Kampung Wisata Keramik Dinoyo merupakan sentra kerajinan keramik legendaris di Kota Malang sejak era 1930-an. Proyek ini melanjutkan prototipe desain Figma (10+ layar) menjadi sistem terpadu untuk:
1. Memudahkan wisatawan menemukan lokasi pengrajin, jam buka, status workshop edukasi, serta katalog produk keramik aktual langsung dari database paguyuban.
2. Menghadirkan **Kurator AI Keramik Dinoyo** berbasis LLM dengan data faktual toko dan produk (*Retrieval-Augmented Generation*).
3. Menghubungkan interaksi pengunjung mobile (klik WhatsApp pengrajin dan konsultasi AI) ke sistem backend dan pemantauan admin.

---

## Daftar Fitur

### 1. Fitur Pengunjung (Terintegrasi Backend & Database)
- **Beranda (`HomeScreen`):** Hero identitas KWKD, ringkasan 24+ toko aktif, keunggulan kampung keramik, akses cepat ke direktori, sejarah, peta, kamera perangkat, dan notifikasi lokal.
- **Direktori Pengrajin (`DirectoryScreen`):** Mengambil daftar toko terverifikasi secara real-time dari `GET /api/public/shops`, pencarian instan, filter kategori (`Semi-Porselen`, `Gerabah`, `Galeri Suvenir`, `Workshop Edukasi`, `Keramik Hias`, `Porselen Halus`), filter favorit (`SharedPreferences`), dan pengurutan A–Z / Z–A.
- **Profil Toko & Katalog Produk (`ShopProfileScreen`):** Detail studio, galeri foto, peta lokasi interaktif (`flutter_map` + GPS `geolocator`), daftar produk aktual dari `GET /api/public/shops/:slug/products`, serta tombol WhatsApp pengrajin yang mencatat analitik klik ke `POST /api/analytics/whatsapp`.
- **Kurator AI Keramik (`AiInsightScreen`):** Konsultasi keramik Dinoyo melalui `POST /api/public/ai-curator` (Gemini LLM + data toko/produk dari MySQL), validasi output JSON terstruktur (rekomendasi, filosofi budaya, estimasi harga, tips perawatan, toko terkait), serta riwayat insight tersimpan secara lokal.
- **Sejarah & Linimasa (`HistoryScreen`):** Linimasa sejarah keramik Dinoyo (1930–sekarang) yang telah diverifikasi terhadap arsip resmi Kelurahan Dinoyo & sumber historis Malang.
- **Tentang Kami, Kontak, & User Persona (`AboutScreen`, `ContactScreen`, `PersonaScreen`):** Informasi paguyuban, tautan resmi, WhatsApp paguyuban, dan Google Maps pusat sentra Dinoyo.

### 2. Panel Autentikasi & Admin Lokal
- **Login & Registrasi (`/login`, `/register`):** Validasi input form dan manajemen sesi lokal (`SharedPreferences`).
- **Dashboard & Form Toko (`/admin`):** Manajemen daftar toko lokal dengan validasi form, jam buka, kategori, dan status workshop. *(Pengelolaan data master terpusat terhubung database dilakukan melalui Web Admin di <https://keramikdinoyoweb.my.id>.)*

---

## Arsitektur Sistem & Pemrograman Mobile

### 1. Arsitektur Sistem Terintegrasi
```text
[Flutter Mobile App] ──HTTPS/JSON──▶ [Express 5 REST API] ──Prisma──▶ [MySQL / TiDB Cloud]
       ▲                                     │                                ▲
       │                                     └──▶ [Google Gemini API + RAG] ──┘
       │                                               (simpan ke ai_insights)
[SharedPreferences Lokal]                    ▲
(favorit, riwayat AI, sesi lokal)    [Next.js Web Admin]
```

### 2. Arsitektur Pemrograman Mobile (**Clean Architecture + MVVM**)
Kode dipisahkan berdasarkan tanggung jawab (*Separation of Concerns*) dan dirangkai melalui Dependency Injection (`InjectionContainer`):

```text
lib/
├── core/
│   ├── constants/       # AppConstants (konfigurasi API_BASE_URL, koordinat, prompt schema)
│   ├── di/              # InjectionContainer (wiring datasource → repository → usecase → viewmodel)
│   └── services/        # GeminiAiService, LocationService, NotificationService
├── features/
│   ├── ai_insight/      # data/ (datasource, model, repo impl) · domain/ (entity, repo, usecases) · presentation/ (viewmodel, views)
│   ├── auth/            # data/ · domain/ · presentation/
│   ├── history/         # data/ · domain/ · presentation/
│   ├── home/            # presentation/widgets/ (peta Dinoyo, kamera sheet, notifikasi sheet)
│   └── shops/           # data/ · domain/ · presentation/ (Directory, ShopProfile, AdminDashboard, ShopForm)
├── screens/             # MainShell, HomeScreen, AboutScreen, ContactScreen, PersonaScreen
├── theme/               # Design tokens Material 3 & tipografi Google Fonts
├── utils/               # Launcher WhatsApp (+ tracking klik ke backend), Google Maps, URL eksternal
├── widgets/             # Komponen reusable (AppTopBar, BottomNav, ShopCard, FormFields)
└── main.dart            # Entry point & konfigurasi route
```

---

## Database & Teknologi AI

- **Sumber Data Tunggal:** Katalog toko (`toko`, `toko_kategori`, `gambar`) dan produk (`produk`, `kategori_produk`) pada aplikasi mobile bersumber langsung dari database MySQL yang sama dengan Web Admin melalui endpoint publik REST API.
- **Model AI:** Google Gemini (`gemini-3.5-flash-lite` sebagai model utama di backend proxy) dipadukan dengan **RAG (Retrieval-Augmented Generation)** dari tabel `toko` dan `produk` aktif di MySQL agar rekomendasi toko, produk, dan workshop akurat.
- **Penyimpanan Hasil AI:** Setiap respons AI yang lolos validasi JSON disimpan ke tabel `ai_insights` di MySQL.
- **Keamanan AI & Data:**
  - API Key Gemini disimpan aman di environment server backend (tidak ditanam di source code APK).
  - Input pengguna disaring dari pola *Prompt Injection* (`detectPromptInjection`), dibersihkan dari PII seperti email/NIK/telepon (`anonymizePromptInput`), dan dibatasi *rate limit* (`aiCuratorLimiter`).
  - Output LLM divalidasi ketat dengan skema JSON (`validateAiCuratorOutput`) sebelum dikirim ke aplikasi mobile.

---

## Panduan Menjalankan & Build Aplikasi

### Prasyarat
- Flutter SDK `>= 3.41` / Dart SDK `^3.13.1`
- Android Studio / Android SDK atau Chrome (untuk target Web)

### Langkah Menjalankan
1. **Clone repository & masuk ke direktori project:**
   ```bash
   git clone https://github.com/Ilfasya2008/Kampung-Wisata-Keramik-Dinoyo-Mobile.git
   cd Kampung-Wisata-Keramik-Dinoyo-Mobile
   ```
2. **Install dependensi:**
   ```bash
   flutter pub get
   ```
3. **Jalankan terhubung ke Backend Produksi (disarankan):**
   ```bash
   flutter run --dart-define=API_BASE_URL=https://api.keramikdinoyoweb.my.id/api
   ```
   Atau ke backend lokal (emulator Android mengarah ke `10.0.2.2:4000/api`):
   ```bash
   flutter run
   ```
4. **Build APK Release untuk distribusi:**
   ```bash
   flutter build apk --release --dart-define=API_BASE_URL=https://api.keramikdinoyoweb.my.id/api
   ```
5. **Analisis statis & pengujian:**
   ```bash
   flutter analyze --no-pub
   flutter test --no-pub
   ```

---

## Daftar Library / Package (`pubspec.yaml`)

| Package | Versi | Kegunaan |
| --- | --- | --- |
| `http` | `^1.6.0` | Komunikasi REST API ke backend (`/public/shops`, `/public/ai-curator`, `/analytics/whatsapp`) |
| `shared_preferences` | `^2.5.6` | Penyimpanan lokal persisten (toko favorit, riwayat AI insight, preferensi) |
| `google_fonts` | `^6.2.1` | Tipografi aplikasi |
| `flutter_map` & `latlong2` | `^8.2.2` / `^0.9.1` | Peta interaktif lokasi toko keramik berbasis OpenStreetMap |
| `geolocator` | `^14.1.2` | Akses koordinat GPS pengguna untuk navigasi lokasi |
| `image_picker` | `^1.2.4` | Akses kamera & galeri perangkat |
| `flutter_local_notifications` | `^23.0.2` | Notifikasi lokal agenda & pengingat workshop |
| `url_launcher` | `^6.3.0` | Membuka WhatsApp pengrajin, Google Maps, dan situs resmi |
| `flutter_lints` | `^6.0.0` | Aturan linting standar Flutter |

---

## Screenshot Aplikasi

- **Tampilan Mobile App (Flutter):** Beranda (logo KWKD & statistik Dinoyo), Linimasa Sejarah, Direktori Pengrajin, Profil Toko + Peta & Katalog, Kurator AI Keramik, serta Tentang Kami & Kontak. *(Screenshot lengkap Web Admin tersedia pada repositori Web App di folder `docs/screenshots/`, dan dokumentasi pengujian Mobile tersedia pada laporan/presentasi proyek).*
