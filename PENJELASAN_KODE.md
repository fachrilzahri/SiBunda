# Penjelasan Kode SiBunda (Panduan Presentasi Sistem Pakar)

Dokumen ini merangkum arsitektur teknis aplikasi **SiBunda**, alur navigasi layar, isi basis pengetahuan (gangguan kehamilan & gejala), serta **penjelasan baris demi baris implementasi rumus Certainty Factor (CF)** berdasarkan kode sumber aktual di folder `lib/`.

---

## 1. Gambaran Arsitektur & State Management

Di [main.dart](file:///d:/SiBunda/lib/main.dart#L19-L33), `SiBundaApp` membungkus `MaterialApp` dengan `MultiProvider` yang menyediakan empat `ChangeNotifierProvider`:

| Provider | Lokasi | Tanggung Jawab Utama |
| --- | --- | --- |
| `AuthProvider` | [providers.dart](file:///d:/SiBunda/lib/providers.dart#L13-L182) | Mengelola status *onboarding*, registrasi/login multi-akun lokal (SHA-256), mode tamu, dan `scopeId` untuk memisahkan data tiap akun. |
| `PatientProvider` | [providers.dart](file:///d:/SiBunda/lib/providers.dart#L184-L246) | Menyimpan & memuat `PatientData` per akun, serta menghitung `currentWeeks` dan `trimester` otomatis dari selisih minggu sejak data disimpan. |
| `HistoryProvider` | [providers.dart](file:///d:/SiBunda/lib/providers.dart#L248-L295) | Mengelola daftar riwayat `ScreeningResult` melalui `HistoryRepository` (`SharedPreferences` dengan key `history_v2_<scope>`). |
| `ScreeningProvider` | [providers.dart](file:///d:/SiBunda/lib/providers.dart#L297-L358) | Mengelola sesi skrining aktif (pasien, indeks pertanyaan 0–23, peta jawaban `idGejala -> cfUser`), lalu memanggil `CertaintyFactorService.run()`. |

> **Catatan kecil untuk presentasi:** Komentar di baris 12 `providers.dart` masih bertuliskan *"satu akun per perangkat"*, tetapi implementasi aktual sudah menggunakan `Map<String, Map<String, dynamic>> _accounts` (`auth_accounts`) yang mendukung **banyak akun lokal** di satu perangkat sekaligus migrasi dari kunci lama `auth_account`.

---

## 2. Alur Navigasi Layar

Aplikasi dimulai dari `SplashScreen`, lalu mengarahkan pengguna secara otomatis sesuai status *onboarding* dan sesi. Navigasi utama menggunakan `IndexedStack` + `NavigationBar` di `MainShell` dengan 4 tab.

```mermaid
flowchart TD
    A["SplashScreen<br/>(load auth, history, patient)"] -->|onboardingDone == false| B["OnboardingScreen<br/>(3 slide pengenalan)"]
    B -->|Selesai / Lewati| C["LoginScreen<br/>(Masuk / Daftar / Mode Tamu)"]
    A -->|onboardingDone == true & !hasSession| C
    A -->|onboardingDone == true & hasSession| D["MainShell<br/>(Bottom Navigation 4 Tab)"]
    C -->|Berhasil Login/Daftar/Tamu| D

    D -->|Tab 0| E["HomeScreen<br/>(Beranda)"]
    D -->|Tab 1| F["ScreeningIntroScreen<br/>(Pengantar Skrining)"]
    D -->|Tab 2| G["HistoryScreen<br/>(Riwayat Skrining)"]
    D -->|Tab 3| H["EducationScreen<br/>(Edukasi Kehamilan)"]

    E -->|Tap Avatar| I["ProfileScreen<br/>(Profil & Pengaturan)"]
    I -->|Menu Cara Kerja CF| J["AboutMethodScreen"]
    I -->|Menu Data Kehamilan| K2["PatientFormScreen<br/>(editOnly: true)"]
    I -->|Keluar| C

    E -->|Tap Kartu Usia Kehamilan| K2
    E -->|Mulai Sekarang| K1["PatientFormScreen<br/>(editOnly: false)"]
    F -->|Mulai Skrining| K1
    G -->|Empty State: Mulai Skrining| K1

    K1 -->|Lanjut ke Gejala| L["SymptomScreen<br/>(24 Gejala G01-G24)"]
    L -->|Lihat Hasil<br/>pushAndRemoveUntil ke route.isFirst| M["ResultScreen<br/>(fromHistory: false)"]
    E -->|Tap Hasil Terakhir| M2["ResultScreen<br/>(fromHistory: true)"]
    G -->|Tap Kartu Riwayat| M2

    M -->|Lihat detail perhitungan CF| N["CfDetailScreen<br/>(Tabel & Langkah Kombinasi)"]
    M2 -->|Lihat detail perhitungan CF| N
    H -->|Tap Artikel| O["ArticleScreen"]
```

### Tabel Rincian Layar & Logika Navigasi

| Layar / Class | File | Peran & Perilaku Navigasi Penting |
| --- | --- | --- |
| `SplashScreen` | [splash_screen.dart](file:///d:/SiBunda/lib/screens/splash_screen.dart) | Memuat `AuthProvider.load()` paralel dengan *delay* 1,8 detik, memuat `HistoryProvider` & `PatientProvider` sesuai `scopeId`, lalu `pushReplacement` ke `OnboardingScreen`, `MainShell`, atau `LoginScreen`. |
| `OnboardingScreen` | [onboarding_screen.dart](file:///d:/SiBunda/lib/screens/onboarding_screen.dart) | 3 slide `PageView`. Tombol *Mulai* atau *Lewati* menandai `completeOnboarding()` lalu `pushReplacement` ke `LoginScreen`. |
| `LoginScreen` | [login_screen.dart](file:///d:/SiBunda/lib/screens/login_screen.dart) | Mode Masuk / Daftar / Tamu. Setelah berhasil, memanggil `ScreeningProvider.reset()`, memuat ulang data akun sesuai `scopeId`, lalu `pushAndRemoveUntil` ke `MainShell`. |
| `MainShell` | [main_shell.dart](file:///d:/SiBunda/lib/screens/main_shell.dart) | Menjaga state 4 tab dengan `IndexedStack`. `PopScope` memastikan tombol *back* Android dari tab 1–3 kembali ke tab *Beranda* (index 0) terlebih dahulu. |
| `HomeScreen` | [home_screen.dart](file:///d:/SiBunda/lib/screens/home_screen.dart) | Menampilkan sapaan, kartu usia kehamilan, tombol CTA skrining, ringkasan hasil terakhir, 3 kartu kondisi (*bottom sheet* gejala), dan banner tanda bahaya (*bottom sheet* daftar 5 tanda bahaya + tombol hubungi bidan). |
| `ScreeningIntroScreen` | [main_shell.dart](file:///d:/SiBunda/lib/screens/main_shell.dart#L72-L150) | Ringkasan 3 langkah skrining (Isi Data → Jawab 24 Gejala → Lihat Hasil) sebelum membuka `PatientFormScreen`. |
| `PatientFormScreen` | [patient_form_screen.dart](file:///d:/SiBunda/lib/screens/patient_form_screen.dart) | Memiliki flag `editOnly`: jika `true`, hanya memperbarui data kehamilan dan kembali (`pop`); jika `false`, memanggil `ScreeningProvider.start(data)` dan lanjut ke `SymptomScreen`. |
| `SymptomScreen` | [symptom_screen.dart](file:///d:/SiBunda/lib/screens/symptom_screen.dart) | Menampilkan 24 pertanyaan gejala satu per satu. `PopScope` mencegat tombol *back* agar mundur ke gejala sebelumnya (atau menampilkan dialog konfirmasi keluar di gejala pertama). Pada gejala terakhir, tombol *Lihat Hasil* memanggil `provider.finish()` dan membuka `ResultScreen` dengan `pushAndRemoveUntil(..., (route) => route.isFirst)` sehingga kembali dari hasil langsung ke `MainShell`. |
| `ResultScreen` | [result_screen.dart](file:///d:/SiBunda/lib/screens/result_screen.dart) | Menampilkan banner bahaya (bila `hasDanger`), `RiskGauge`, `RiskBadge`, daftar kondisi terurut CF tertinggi, langkah saran, tombol *Hubungi Bidan*, tombol *Simpan ke Riwayat* (tidak otomatis tersimpan — pengguna menekan tombol), dan tautan ke `CfDetailScreen`. |
| `CfDetailScreen` | [cf_detail_screen.dart](file:///d:/SiBunda/lib/screens/cf_detail_screen.dart) | Menampilkan `FilterChips` jika ada >1 kondisi terdeteksi, tabel `Gejala | Pakar | User | CF`, serta penjabaran langkah kombinasi hingga `CF akhir`. |
| `HistoryScreen` | [history_screen.dart](file:///d:/SiBunda/lib/screens/history_screen.dart) | Menampilkan statistik, filter risiko, *swipe to delete* (`Dismissible`), hapus semua, dan buka ulang `ResultScreen(fromHistory: true)`. |
| `EducationScreen` & `ArticleScreen` | [education_screen.dart](file:///d:/SiBunda/lib/screens/education_screen.dart) | 4 artikel edukasi statis dalam 3 kategori (*Tanda Bahaya*, *Nutrisi*, *Pemeriksaan*) dengan filter chip *Semua*. |
| `ProfileScreen` & `AboutMethodScreen` | [profile_screen.dart](file:///d:/SiBunda/lib/screens/profile_screen.dart) | Menampilkan info akun/kehamilan, menu edit data kehamilan, penjelasan metode CF & rujukan jurnal, kebijakan privasi, atur nomor bidan, dan *logout* (yang mengosongkan state provider agar tidak bocor ke akun lain). |

---

## 3. Daftar Gangguan Kehamilan (Kondisi) & Ambang Risiko

Didefinisikan di [knowledge_base.dart](file:///d:/SiBunda/lib/knowledge_base.dart#L236-L255):

| Kode | Nama Kondisi | Deskripsi Singkat | Jumlah Aturan | Sumber Jurnal Nilai CF Pakar |
| :---: | --- | --- | :---: | --- |
| `P01` | **Preeklamsia** | Gangguan tekanan darah tinggi pada kehamilan yang perlu pemantauan tenaga kesehatan. | 5 gejala | Aji, Furqon, & Widodo (2018), Tabel 3 (hlm. 2132) |
| `P02` | **Anemia kehamilan** | Kadar sel darah merah atau hemoglobin yang rendah pada ibu hamil. | 9 gejala | Nurhayati, Farida, & Palupi (2022), Tabel 4 (hlm. 232), dihitung dari `CF = MB - MD` |
| `P03` | **Diabetes gestasional** | Kadar gula darah tinggi yang pertama kali muncul selama kehamilan. | 13 gejala | Insani, Alamsyah, & Putra (2018), Tabel 1 (hlm. 188–189), kolom Gestasional |

### Ambang Kategori Risiko (`riskLevelFromCf` di [models.dart](file:///d:/SiBunda/lib/models.dart#L10-L14))

- `cf < 0,40` → **`RiskLevel.low`** (*Risiko Rendah*)
- `0,40 <= cf < 0,60` → **`RiskLevel.medium`** (*Risiko Sedang*)
- `cf >= 0,60` → **`RiskLevel.high`** (*Risiko Tinggi*)

---

## 4. Daftar Lengkap 24 Gejala & Pemetaan CF Pakar

Total terdapat **24 gejala** (`G01`–`G24`) di [knowledge_base.dart](file:///d:/SiBunda/lib/knowledge_base.dart#L42-L234), dengan **27 aturan** di [knowledge_base.dart](file:///d:/SiBunda/lib/knowledge_base.dart#L258-L296) (karena 4 gejala dipakai bersama oleh lebih dari satu kondisi) dan **2 gejala tanda bahaya murni** yang tidak masuk rumus CF.

| Kode | Kategori | Nama Gejala (`shortName`) | Tanda Bahaya? | `P01` Preeklamsia | `P02` Anemia (`MB − MD`) | `P03` Diabetes Gestasional |
| :---: | --- | --- | :---: | :---: | :---: | :---: |
| `G01` | Keluhan umum | Pusing | - | **0,60** | **0,55** *(0,70 − 0,15)* | **0,10** |
| `G02` | Keluhan umum | Mual/muntah | - | **0,58** | - | **0,30** |
| `G03` | Keluhan umum | Mudah lelah | - | - | **0,55** *(0,75 − 0,20)* | **0,40** |
| `G04` | Keluhan umum | Lemas | - | - | **0,55** *(0,65 − 0,10)* | **0,10** |
| `G05` | Tekanan darah | Kejang | **Ya** | **0,60** | - | - |
| `G06` | Tekanan darah | Nyeri ulu hati | - | **0,50** | - | - |
| `G07` | Tekanan darah | Tekanan darah >160/110 | - | **0,60** | - | - |
| `G08` | Anemia | Kulit/bibir/kuku pucat | - | - | **0,75** *(0,80 − 0,05)* | - |
| `G09` | Anemia | Konjungtiva (kelopak mata bawah) pucat | - | - | **0,65** *(0,75 − 0,10)* | - |
| `G10` | Anemia | Sesak napas | - | - | **0,10** *(0,60 − 0,50)* | - |
| `G11` | Anemia | Sering mengantuk | - | - | **0,20** *(0,70 − 0,50)* | - |
| `G12` | Anemia | Susah konsentrasi | - | - | **0,30** *(0,60 − 0,30)* | - |
| `G13` | Anemia | Nyeri dada | - | - | **0,20** *(0,50 − 0,30)* | - |
| `G14` | Gula darah | Sering haus | - | - | - | **0,70** |
| `G15` | Gula darah | Sering buang air kecil | - | - | - | **0,70** |
| `G16` | Gula darah | Rasa lapar berlebihan | - | - | - | **0,70** |
| `G17` | Gula darah | Kesemutan/mati rasa | - | - | - | **0,40** |
| `G18` | Gula darah | Luka sulit sembuh | - | - | - | **0,70** |
| `G19` | Gula darah | Mulut kering | - | - | - | **0,20** |
| `G20` | Gula darah | Gatal-gatal | - | - | - | **0,10** |
| `G21` | Gula darah | Obesitas | - | - | - | **0,60** |
| `G22` | Gula darah | Gula darah >140 mg/dl | - | - | - | **0,90** |
| `G23` | Tanda bahaya | Darah dari jalan lahir | **Ya** | - *(non-CF)* | - *(non-CF)* | - *(non-CF)* |
| `G24` | Tanda bahaya | Gerakan janin berkurang | **Ya** | - *(non-CF)* | - *(non-CF)* | - *(non-CF)* |

### Poin Penting dari Basis Pengetahuan

1. **Gejala bersama (irisan antar kondisi):**
   - `G01` (Pusing) memengaruhi **ketiga kondisi** (`P01`, `P02`, `P03`).
   - `G02` (Mual/muntah) memengaruhi `P01` dan `P03`.
   - `G03` (Mudah lelah) dan `G04` (Lemas) memengaruhi `P02` dan `P03`.
   *(Inilah alasan satu kali input pengguna bisa memunculkan lebih dari satu kondisi pada hasil skrining.)*
2. **Perbedaan `G05` vs `G23`–`G24`:**
   - `G05` (Kejang) memiliki `isDanger: true` **sekaligus** menjadi bagian dari aturan `P01` (`0,60`). Jadi jika dijawab ≥ `0,6`, `G05` memicu peringatan bahaya **dan** dihitung dalam CF Preeklamsia.
   - `G23` dan `G24` memiliki `isDanger: true` namun **tidak masuk** `KnowledgeBase.rules`, sehingga hanya memicu peringatan bahaya tanpa menghasilkan nilai diagnosis CF.
3. **Pemetaan gejala pada Diabetes Gestasional (`P03`):**
   - Sesuai komentar kode di `knowledge_base.dart`: baris 24 jurnal (*lemas/sering mengantuk*) dipetakan ke `G04` (Lemas), dan baris 20 jurnal (*mual/muntah/nyeri perut*) dipetakan ke `G02` (Mual/muntah).

---

## 5. Skala Pilihan Keyakinan Pengguna (`CF pengguna`)

Didefinisikan di `KnowledgeBase.choices` ([knowledge_base.dart](file:///d:/SiBunda/lib/knowledge_base.dart#L26-L33)):

| Label Pilihan | Nilai | Dampak pada Perhitungan CF |
| --- | :---: | --- |
| Tidak | `0,0` | Dilewati (`if (cfUser <= 0) return;`) |
| Tidak tahu | `0,2` | Tetap masuk perhitungan dengan bobot kecil `0,2` |
| Sedikit yakin | `0,4` | Masuk perhitungan dengan bobot `0,4` |
| Cukup yakin | `0,6` | Masuk perhitungan; memicu banner bahaya jika gejala `isDanger == true` |
| Yakin | `0,8` | Masuk perhitungan; memicu banner bahaya jika gejala `isDanger == true` |
| Sangat yakin | `1,0` | Masuk perhitungan penuh; memicu banner bahaya jika gejala `isDanger == true` |

---

## 6. Bedah Kode Baris demi Baris Rumus Certainty Factor

Alur pemanggilan mesin inferensi di dalam aplikasi:

```text
SymptomScreen._finish()
   └─> ScreeningProvider.finish()                (lib/providers.dart)
          └─> CertaintyFactorService.run()       (lib/services.dart:102-115)
                 ├─> evaluate(answers)           (lib/services.dart:54-94)
                 └─> hasDanger(answers)          (lib/services.dart:96-100)
```

Berikut kode asli `CertaintyFactorService.evaluate` di [services.dart](file:///d:/SiBunda/lib/services.dart#L54-L94):

```dart
54: List<ConditionResult> evaluate(Map<String, double> answers) {
55:   final results = <ConditionResult>[];
56:
57:   for (final condition in KnowledgeBase.conditions) {
58:     final rules =
59:         KnowledgeBase.rules[condition.id] ?? const <String, double>{};
60:     final steps = <CfStep>[];
61:     double combined = 0;
62:
63:     rules.forEach((symptomId, cfExpert) {
64:       final cfUser = answers[symptomId] ?? 0;
65:       if (cfUser <= 0) return;
66:
67:       final cfHe = cfExpert * cfUser;
68:       final previous = steps.isEmpty ? null : combined;
69:       combined = previous == null ? cfHe : previous + cfHe * (1 - previous);
70:
71:       steps.add(CfStep(
72:         symptomId: symptomId,
73:         symptomName: KnowledgeBase.symptomById(symptomId).shortName,
74:         cfExpert: cfExpert,
75:         cfUser: cfUser,
76:         cfHe: cfHe,
77:         previous: previous,
78:         cfCombined: combined,
79:       ));
80:     });
81:
82:     if (steps.isNotEmpty) {
83:       results.add(ConditionResult(
84:         conditionId: condition.id,
85:         conditionName: condition.name,
86:         cf: combined,
87:         steps: steps,
88:       ));
89:     }
90:   }
91:
92:   results.sort((a, b) => b.cf.compareTo(a.cf));
93:   return results;
94: }
```

### Penjelasan Baris demi Baris

- **Baris 54:** Fungsi `evaluate` menerima `answers`, yaitu `Map` pasangan *kode gejala* → *nilai keyakinan pengguna* (contoh: `{'G01': 0.8, 'G07': 0.6}`). Outputnya adalah daftar `ConditionResult`.
- **Baris 55:** Menyiapkan list kosong `results` untuk menampung hasil perhitungan tiap kondisi yang memenuhi syarat.
- **Baris 57:** Melakukan perulangan untuk setiap kondisi di basis pengetahuan (`P01`, `P02`, `P03`).
- **Baris 58–59:** Mengambil daftar aturan (`symptomId -> cfExpert`) milik kondisi tersebut. Jika tidak ada aturan, dipakai map kosong sebagai pengaman agar tidak *null error*.
- **Baris 60–61:** Menginisialisasi `steps` (untuk mencatat riwayat perhitungan agar bisa ditampilkan di `CfDetailScreen`) dan akumulator `combined = 0`.
- **Baris 63:** Memproses setiap aturan gejala (`symptomId` dan bobot pakar `cfExpert`) milik kondisi yang sedang dievaluasi.
- **Baris 64:** Mengambil nilai `cfUser` dari jawaban pengguna untuk `symptomId` tersebut; jika gejala belum/tidak dijawab, dianggap `0`.
- **Baris 65:** *Guard clause*: jika `cfUser <= 0` (pengguna menjawab **"Tidak"**), gejala ini dilewati dan tidak memengaruhi kombinasi CF.
- **Baris 67 — Rumus CF Tunggal:**
  ```dart
  final cfHe = cfExpert * cfUser;
  ```
  Menerapkan rumus $CF(H,E) = CF_{\text{pakar}} \times CF_{\text{pengguna}}$.
- **Baris 68 — Menyimpan CF Sebelumnya:**
  ```dart
  final previous = steps.isEmpty ? null : combined;
  ```
  Pada gejala pertama yang cocok (`steps.isEmpty`), `previous` bernilai `null`. Pada gejala kedua dan seterusnya, `previous` menyimpan nilai `combined` dari iterasi sebelumnya (`CF1`).
- **Baris 69 — Rumus CF Kombinasi:**
  ```dart
  combined = previous == null ? cfHe : previous + cfHe * (1 - previous);
  ```
  - Jika ini **gejala pertama**, maka `combined` langsung sama dengan `cfHe` (belum ada yang dikombinasikan).
  - Jika **sudah ada gejala sebelumnya**, diterapkan rumus:
    $$CF_{\text{gabungan}} = CF_1 + CF_2 \times (1 - CF_1)$$
    dengan `previous` sebagai $CF_1$ dan `cfHe` sebagai $CF_2$.
  - *Intuisi matematis untuk presentasi:* `(1 - previous)` adalah sisa ketidakpastian saat ini. Gejala baru menambahkan keyakinan sebesar porsi `cfHe` dari sisa ketidakpastian tersebut, sehingga nilainya **selalu bertambah** namun **tidak pernah melebihi `1,0` (100%)**.
- **Baris 71–79:** Mencatat objek `CfStep` (kode, nama gejala, `cfExpert`, `cfUser`, `cfHe`, `previous`, `cfCombined`) agar seluruh proses perhitungan transparan dan bisa diaudit oleh pengguna/dosen pada `CfDetailScreen`.
- **Baris 82–89:** Hanya memasukkan kondisi ke `results` jika minimal ada satu gejala terjawab `> 0` (`steps.isNotEmpty`). Jika semua gejala kondisi tersebut dijawab `"Tidak"`, kondisi tidak ditampilkan.
- **Baris 92:** Mengurutkan `results` secara **menurun** (`b.cf.compareTo(a.cf)`) sehingga kondisi dengan CF tertinggi selalu berada di indeks pertama (`result.top`).
- **Baris 93:** Mengembalikan daftar hasil ke pemanggil (`run()`).

### Deteksi Tanda Bahaya & Eskalasi Saran

Di [services.dart](file:///d:/SiBunda/lib/services.dart#L96-L100):

```dart
96:  bool hasDanger(Map<String, double> answers) {
97:    return KnowledgeBase.symptoms
98:        .where((s) => s.isDanger)
99:        .any((s) => (answers[s.id] ?? 0) >= 0.6);
100: }
```

- Memfilter hanya gejala dengan `isDanger == true` (`G05`, `G23`, `G24`).
- Mengembalikan `true` jika **minimal satu** gejala bahaya dijawab dengan keyakinan `>= 0.6` (*Cukup yakin*, *Yakin*, atau *Sangat yakin*).
- Di `ResultScreen` ([result_screen.dart](file:///d:/SiBunda/lib/screens/result_screen.dart#L39)), nilai `hasDanger` menentukan tingkat anjuran:
  ```dart
  final adviceLevel = result.hasDanger ? RiskLevel.high : level;
  ```
  Artinya, **meskipun persentase CF rendah atau tidak ada kondisi terdeteksi**, jika ada tanda bahaya maka *headline*, saran tindak lanjut, dan banner peringatan darurat tetap dinaikkan ke level **Risiko Tinggi**.

### Konversi Format Tampilan Angka

Di [services.dart](file:///d:/SiBunda/lib/services.dart#L30-L37), nilai CF diformat menggunakan koma desimal sesuai standar Bahasa Indonesia:
- `Fmt.pct(double cf)` → mengalikan 100 dengan 1 angka desimal, misal `0.6672` → `"66,7%"`.
- `Fmt.cf2(double v)` → 2 angka desimal (tabel `Pakar`, `User`, `CF`), misal `0.6` → `"0,60"`.
- `Fmt.cf4(double v)` → 4 angka desimal (langkah kombinasi & `CF akhir`), misal `0.6672` → `"0,6672"`.

---

## 7. Contoh Simulasi Perhitungan (Siap Dipakai Saat Presentasi)

### Contoh A — Simulasi Parsial `P01` Preeklamsia (Menunjukkan Efek `CF pengguna`)

Misalkan pengguna hanya menjawab 2 gejala terkait Preeklamsia:
- `G01` (Pusing, `cfExpert = 0,60`) → **Yakin** (`cfUser = 0,80`)
- `G07` (Tekanan darah >160/110, `cfExpert = 0,60`) → **Cukup yakin** (`cfUser = 0,60`)

| Langkah | Gejala | `CF pakar` | `CF user` | `CF(H,E)` | `previous` | Perhitungan `combined` | Hasil |
| :---: | --- | :---: | :---: | :---: | :---: | --- | :---: |
| 1 | `G01` Pusing | `0,60` | `0,80` | `0,4800` | `null` | `0,4800` | `0,4800` |
| 2 | `G07` Tekanan darah >160/110 | `0,60` | `0,60` | `0,3600` | `0,4800` | `0,4800 + 0,3600 × (1 − 0,4800)` | **`0,6672`** (`66,7%`) |

- Kategori risiko: `0,6672 >= 0,60` → **Risiko Tinggi**.

### Contoh B — Validasi Penuh `P01` Sesuai Jurnal Aji dkk. (2018)

Sesuai unit test di [cf_test.dart](file:///d:/SiBunda/test/cf_test.dart#L19-L28), jika kelima gejala Preeklamsia dijawab **Sangat yakin (`1,00`)**:

| Langkah | Gejala | `CF pakar` | `CF user` | `CF(H,E)` | `previous` | `combined` |
| :---: | --- | :---: | :---: | :---: | :---: | :---: |
| 1 | `G01` Pusing | `0,60` | `1,00` | `0,6000` | `null` | `0,6000` |
| 2 | `G02` Mual/muntah | `0,58` | `1,00` | `0,5800` | `0,6000` | `0,8320` |
| 3 | `G05` Kejang | `0,60` | `1,00` | `0,6000` | `0,8320` | `0,9328` |
| 4 | `G06` Nyeri ulu hati | `0,50` | `1,00` | `0,5000` | `0,9328` | `0,9664` |
| 5 | `G07` Tekanan darah >160/110 | `0,60` | `1,00` | `0,6000` | `0,9664` | **`0,98656`** *(ditampilkan `0,9866` = `98,7%`)* |

Nilai `0,98656` cocok persis dengan contoh hitung pada jurnal rujukan Aji dkk. (2018) dan telah diverifikasi dengan `flutter test`.

---

## 8. Ringkasan Poin Tanya-Jawab (Antisipasi Pertanyaan Dosen)

1. **Mengapa tidak memakai rumus CF negatif atau campuran?**
   Karena seluruh bobot pakar di ketiga jurnal rujukan bernilai positif (`0,10`–`0,90`) dan pilihan keyakinan pengguna berada pada rentang `0,0`–`1,0`. Dalam kondisi kedua nilai ≥ 0, rumus standar CF kombinasi selalu masuk ke kasus $CF_1 + CF_2 \times (1 - CF_1)$.
2. **Apakah urutan gejala memengaruhi nilai CF akhir?**
   **Tidak.** Operasi kombinasi CF positif bersifat **komutatif dan asosiatif** — hasil akhirnya tetap sama berapa pun urutan gejala diproses.
3. **Kenapa pilihan `"Tidak tahu"` bernilai `0,2` (bukan `0,0`)?**
   Nilai `0,2` merepresentasikan ketidakpastian rendah (bukan penolakan pasti). Namun ini juga menjadi catatan keterbatasan desain: apabila semua gejala dijawab `"Tidak tahu"`, CF tetap akan terhitung kecil sehingga bisa memunculkan kondisi dengan risiko rendah.
4. **Mengapa data tidak menggunakan database online/backend?**
   Sesuai cakupan prototipe *offline-first*, seluruh akun, profil kehamilan, riwayat skrining, dan nomor bidan disimpan lokal menggunakan `SharedPreferences` agar aplikasi dapat langsung digunakan tanpa server dan menjaga privasi data di perangkat pengguna.
5. **Apakah sistem menggantikan peran dokter/bidan?**
   Tidak. Sistem dilengkapi *disclaimer* jelas di beberapa layar, banner tanda bahaya yang mengarahkan ke faskes, serta fitur *Hubungi Bidan* langsung.
