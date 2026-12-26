<<<<<<< HEAD
# SiBunda

**SiBunda** adalah aplikasi mobile Flutter berbasis Android yang berfungsi sebagai **Sistem Pakar Identifikasi Dini Risiko Kehamilan (Gangguan Kehamilan Berisiko)** menggunakan metode **Certainty Factor (CF)**. Aplikasi ini membantu ibu hamil melakukan skrining awal secara mandiri untuk mengenali tingkat risiko **Preeklamsia**, **Anemia Kehamilan**, dan **Diabetes Gestasional**, sekaligus mewaspadai **tanda bahaya kehamilan** yang memerlukan penanganan segera.

> **Catatan Medis:** Hasil skrining dari SiBunda bersifat **identifikasi/skrining dini**, bukan diagnosis medis. Selalu konsultasikan keluhan dan hasil pemeriksaan dengan bidan, dokter, atau fasilitas kesehatan terdekat.

---

## Fitur Utama

- **Onboarding & Autentikasi Lokal:**
  - Halaman *splash* dan *onboarding* 3 slide (disimpan agar hanya muncul sekali).
  - Registrasi dan *login* multi-akun secara lokal di perangkat (kata sandi di-*hash* dengan SHA-256 melalui package `crypto`), serta opsi **Lanjut sebagai Tamu**.
  - **Isolasi data per akun (`scopeId`):** profil kehamilan, riwayat skrining, dan nomor bidan/faskes dipisahkan antara tiap akun terdaftar dan mode tamu.
- **Beranda & Pemantauan Usia Kehamilan:**
  - Kartu usia kehamilan (*minggu ke-X* dan *trimester*) dengan bilah progres 40 minggu. Usia kehamilan bertambah otomatis mengikuti jumlah minggu yang berlalu sejak data disimpan (dibatasi maksimal 42 minggu).
  - Ringkasan hasil skrining terakhir, daftar 3 kondisi yang dipantau (*bottom sheet* detail gejala), serta pintasan informasi **Tanda Bahaya Kehamilan**.
- **Skrining Risiko Bertahap (24 Pertanyaan Gejala):**
  - Formulir data ibu hamil (nama lengkap, usia 10–60 tahun, usia kehamilan 1–42 minggu, kehamilan ke-1 s.d. 15).
  - Pertanyaan 24 gejala (`G01`–`G24`) yang dikelompokkan dalam kategori: *Keluhan umum*, *Tekanan darah*, *Anemia*, *Gula darah*, dan *Tanda bahaya*.
  - Bantuan penjelasan setiap gejala dan panduan skala keyakinan pengguna (`0,0` sampai `1,0`).
- **Perhitungan & Transparansi Metode Certainty Factor:**
  - Evaluasi otomatis terhadap 3 kondisi gangguan kehamilan dan pengurutan dari nilai CF tertinggi.
  - Halaman **Hasil Skrining** dengan *gauge* persentase CF, lencana kategori risiko, daftar kondisi terdeteksi, dan langkah tindak lanjut.
  - Halaman **Detail Perhitungan** yang menampilkan tabel `CF pakar`, `CF pengguna`, `CF(H,E)`, dan setiap langkah kombinasi CF hingga nilai akhir.
  - Halaman **Cara Kerja Metode CF** pada menu Profil beserta daftar rujukan jurnal.
- **Deteksi Tanda Bahaya & Hubungi Bidan:**
  - Peringatan darurat otomatis apabila pengguna menjawab tingkat keyakinan ≥ `0,6` (*Cukup yakin* ke atas) pada gejala tanda bahaya (**Kejang / `G05`**, **Darah dari jalan lahir / `G23`**, atau **Gerakan janin berkurang / `G24`**).
  - Penyimpanan nomor telepon bidan/faskes dan pintasan membuka aplikasi telepon (*dialer*) via `url_launcher`.
- **Riwayat Skrining:**
  - Statistik ringkas (*Total skrining*, *Risiko tinggi*, *Terakhir*), filter berdasarkan tingkat risiko (*Semua*, *Tinggi*, *Sedang*, *Rendah*), lihat ulang detail hasil, hapus satuan (*swipe*), dan hapus semua riwayat.
- **Edukasi Kehamilan:**
  - Artikel edukasi dalam kategori *Tanda Bahaya*, *Nutrisi*, dan *Pemeriksaan* dengan filter kategori. *(Catatan: konten artikel di kode saat ini merupakan contoh edukasi umum.)*
- **Privasi Lokal (Offline-First):**
  - Seluruh data disimpan di perangkat menggunakan `SharedPreferences` tanpa dikirim ke server eksternal.

---

## Metode Certainty Factor (CF)

Certainty Factor adalah metode pada sistem pakar untuk merepresentasikan tingkat keyakinan seorang pakar dan pengguna terhadap suatu hipotesis (kondisi) ketika bukti (gejala) mengandung ketidakpastian.

### 1. Skala Nilai Keyakinan Pengguna (`CF pengguna`)

Mengikuti skala pada `KnowledgeBase.choices` (berdasarkan rujukan Aji dkk., 2018, Tabel 1):

| Pilihan Jawaban | Nilai `CF pengguna` |
| --- | :---: |
| Tidak | `0,0` |
| Tidak tahu | `0,2` |
| Sedikit yakin | `0,4` |
| Cukup yakin | `0,6` |
| Yakin | `0,8` |
| Sangat yakin | `1,0` |

### 2. Rumus Perhitungan

1. **CF Tunggal per Gejala** — mengalikan bobot pakar dengan tingkat keyakinan pengguna:

   $$CF(H,E) = CF_{\text{pakar}} \times CF_{\text{pengguna}}$$

   *(Hanya gejala dengan $CF_{\text{pengguna}} > 0$ yang dimasukkan ke perhitungan.)*

2. **CF Kombinasi (Berurutan)** — menggabungkan nilai CF sebelumnya ($CF_1$) dengan nilai CF gejala berikutnya ($CF_2$):

   $$CF_{\text{gabungan}} = CF_1 + CF_2 \times (1 - CF_1)$$

   Rumus kombinasi versi positif ini digunakan karena seluruh nilai $CF_{\text{pakar}}$ dan $CF_{\text{pengguna}}$ berada pada rentang $[0, 1]$.

3. **Contoh Singkat (Preeklamsia, `P01`)**

   Misalkan pengguna memilih **Pusing (`G01`)** = *Yakin* (`0,8`) dengan $CF_{\text{pakar}} = 0,60$, dan **Tekanan darah >160/110 (`G07`)** = *Cukup yakin* (`0,6`) dengan $CF_{\text{pakar}} = 0,60$:
   - $CF(H,E)_{G01} = 0,60 \times 0,80 = 0,4800$
   - $CF(H,E)_{G07} = 0,60 \times 0,60 = 0,3600$
   - $CF_{\text{gabungan}} = 0,4800 + 0,3600 \times (1 - 0,4800) = 0,6672 \rightarrow \mathbf{66,7\%}$ (*Risiko Tinggi*)

### 3. Ambang Kategori Risiko

Ditetapkan pada fungsi `riskLevelFromCf(double cf)` di `lib/models.dart`:

| Nilai CF Akhir | Kategori | Keterangan |
| :---: | :---: | --- |
| `< 0,40` (`< 40%`) | **Risiko Rendah** | Tetap jaga pola hidup sehat dan periksa rutin |
| `0,40` s.d. `< 0,60` (`40% – 59,9%`) | **Risiko Sedang** | Sebaiknya periksakan diri dalam waktu dekat |
| `>= 0,60` (`>= 60%`) | **Risiko Tinggi** | Segera konsultasikan ke bidan atau dokter |

### 4. Sumber Nilai CF Pakar

Nilai `CF pakar` pada `lib/knowledge_base.dart` mengacu pada tiga jurnal berikut:

1. **Preeklamsia (`P01`):** Aji, A. H., Furqon, M. T., & Widodo, A. W. (2018). *Sistem Pakar Diagnosa Penyakit Ibu Hamil Menggunakan Metode Certainty Factor (CF)*. Jurnal Pengembangan Teknologi Informasi dan Ilmu Komputer, 2(5), 2127–2134. (Tabel 3, hlm. 2132; skala CF pada Tabel 1, hlm. 2129).
2. **Anemia Kehamilan (`P02`):** Nurhayati, Farida, S., & Palupi, D. L. M. (2022). *Sistem Cerdas Kesehatan Ibu Hamil Menggunakan Metode Certainty Factor*. Prosiding Seminar Nasional Teknologi Informasi dan Bisnis (SENATIB) 2022, hlm. 228–235. (Tabel 4, hlm. 232, dihitung dari $CF = MB - MD$).
3. **Diabetes Gestasional (`P03`):** Insani, M. I., Alamsyah, & Putra, A. T. (2018). *Implementation of Expert System for Diabetes Diseases using Naive Bayes and Certainty Factor Methods*. Scientific Journal of Informatics, 5(2), 185–193. (Tabel 1, hlm. 188–189, kolom Gestasional).

---

## Teknologi & Dependensi

Berdasarkan `pubspec.yaml` (versi aplikasi `1.0.0+1`):

- **Dart SDK:** `>=3.4.0 <4.0.0`
- **Flutter:** `>=3.22.0` (Material 3)
- **Dependencies:**
  - `provider: ^6.1.2` — *state management* (`AuthProvider`, `PatientProvider`, `HistoryProvider`, `ScreeningProvider`)
  - `shared_preferences: ^2.2.3` — penyimpanan lokal untuk akun, sesi, profil kehamilan, riwayat, dan nomor bidan
  - `google_fonts: ^6.2.1` — tipografi *Plus Jakarta Sans*
  - `url_launcher: ^6.3.0` — membuka dialer telepon (`tel:`) untuk menghubungi bidan/faskes
  - `crypto: ^3.0.3` — hashing SHA-256 untuk kata sandi lokal dan `scopeId` pengguna
- **Dev Dependencies:**
  - `flutter_test` — pengujian unit & logika
  - `flutter_lints: ^4.0.0` — aturan analisis kode statis
  - `flutter_launcher_icons: ^0.14.1` — generator ikon aplikasi Android (adaptive icon)

---

## Struktur Folder

```text
SiBunda/
├── assets/
│   └── icon/
│       ├── app_icon.png
│       ├── app_icon_background.png
│       ├── app_icon_foreground.png
│       └── app_icon_monochrome.png
├── lib/
│   ├── main.dart                      # Entry point, orientasi portrait, setup MultiProvider & MaterialApp
│   ├── theme.dart                     # Palet warna (AppColors), tipografi (AppText), ThemeData (AppTheme)
│   ├── models.dart                    # Model data (RiskLevel, Symptom, AnswerChoice, Condition, PatientData, CfStep, ConditionResult, ScreeningResult)
│   ├── knowledge_base.dart            # Basis pengetahuan: 24 gejala, 3 kondisi, aturan CF pakar, teks rekomendasi, & rujukan jurnal
│   ├── services.dart                  # Formatter (Fmt), mesin CertaintyFactorService, HistoryRepository, ContactService
│   ├── providers.dart                 # State management: AuthProvider, PatientProvider, HistoryProvider, ScreeningProvider
│   ├── widgets.dart                   # Komponen UI reusable (AppButton, AppTextField, AppCard, OptionTile, RiskBadge, RiskGauge, dll.)
│   └── screens/
│       ├── splash_screen.dart         # Layar pembuka & routing awal berdasarkan status onboarding/sesi
│       ├── onboarding_screen.dart     # Pengenalan aplikasi 3 slide
│       ├── login_screen.dart          # Masuk, daftar akun lokal, dan mode tamu
│       ├── main_shell.dart            # Shell 4 tab bottom navigation & ScreeningIntroScreen
│       ├── home_screen.dart           # Beranda, kartu usia kehamilan, kondisi dipantau, & tanda bahaya
│       ├── patient_form_screen.dart   # Form data ibu hamil (mode skrining baru & mode editOnly)
│       ├── symptom_screen.dart        # Kuesioner bertahap 24 gejala beserta pilihan nilai CF pengguna
│       ├── result_screen.dart         # Ringkasan hasil skrining, gauge CF, peringatan bahaya, & simpan riwayat
│       ├── cf_detail_screen.dart      # Tabel & langkah kombinasi perhitungan CF per kondisi
│       ├── history_screen.dart        # Daftar riwayat skrining, statistik, filter risiko, & hapus
│       ├── education_screen.dart      # Daftar & detail artikel edukasi kehamilan
│       └── profile_screen.dart        # Profil akun, atur nomor bidan, kebijakan privasi, & AboutMethodScreen
├── test/
│   ├── cf_test.dart                   # Unit test perhitungan Certainty Factor, ambang risiko, & tanda bahaya
│   └── account_scope_test.dart        # Pengujian isolasi data antar akun
├── pubspec.yaml                       # Konfigurasi proyek, dependensi, & ikon aplikasi
├── README.md                          # Dokumentasi utama proyek
└── PENJELASAN_KODE.md                 # Panduan presentasi: alur layar, basis pengetahuan, & bedah kode CF
```

---

## Cara Menjalankan Proyek

### 1. Prasyarat

- Flutter SDK versi `>=3.22.0` (Dart `>=3.4.0 <4.0.0`).
- Perangkat Android fisik (dengan *USB Debugging* aktif) atau Android Emulator.
- Koneksi internet saat pertama kali mengunduh paket dan memuat font `google_fonts`.

### 2. Langkah Instalasi & Menjalankan

```bash
# 1. Masuk ke direktori proyek
cd SiBunda

# 2. Unduh seluruh dependensi
flutter pub get

# 3. Jalankan aplikasi pada emulator atau perangkat Android yang terhubung
flutter run
```

### 3. Pengujian & Analisis Kode

```bash
# Menjalankan unit test (termasuk verifikasi perhitungan CF dan isolasi akun)
flutter test

# Memeriksa peringatan lint / kualitas kode
flutter analyze
```

### 4. Membangun APK Android

```bash
flutter build apk --release
```

*(Opsional) Jika ikon di `assets/icon/` diubah, jalankan `dart run flutter_launcher_icons` untuk memperbarui ikon launcher Android.*

---

## Dokumentasi Presentasi

Untuk penjelasan teknis yang lebih mendalam—meliputi **diagram alur navigasi layar**, **daftar lengkap 24 gejala dan 3 gangguan kehamilan beserta bobot CF pakar**, serta **bedah kode baris demi baris rumus Certainty Factor** untuk kebutuhan presentasi mata kuliah Sistem Pakar—silakan baca [PENJELASAN_KODE.md](PENJELASAN_KODE.md).
=======
# sibunda

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
>>>>>>> 4700eb57301b64c09ade0d180cee905834cd562e
