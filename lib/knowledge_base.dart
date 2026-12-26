<<<<<<< HEAD
import 'models.dart';

/// Basis pengetahuan sistem pakar.
///
/// Nilai CF pakar diambil dari jurnal (bukan ditentukan sendiri):
///
/// [A] Aji, A. H., Furqon, M. T., & Widodo, A. W. (2018). Sistem Pakar Diagnosa
///     Penyakit Ibu Hamil Menggunakan Metode Certainty Factor (CF). Jurnal
///     Pengembangan Teknologi Informasi dan Ilmu Komputer, 2(5), 2127-2134.
///     Preeklamsia: Tabel 3 (hlm. 2132). Makna nilai CF: Tabel 1 (hlm. 2129).
///
/// [B] Nurhayati, Farida, S., & Palupi, D. L. M. (2022). Sistem Cerdas Kesehatan Ibu
///     Hamil Menggunakan Metode Certainty Factor. Prosiding Seminar Nasional
///     Teknologi Informasi dan Bisnis (SENATIB) 2022, hlm. 228-235.
///     Anemia ibu hamil (P05): Tabel 4 (hlm. 232). CF = MB - MD.
///
/// [C] Insani, M. I., Alamsyah, & Putra, A. T. (2018). Implementation of Expert
///     System for Diabetes Diseases using Naive Bayes and Certainty Factor
///     Methods. Scientific Journal of Informatics, 5(2), 185-193.
///     Diabetes gestasional: Tabel 1 (hlm. 188-189), kolom Gestasional.
class KnowledgeBase {
  KnowledgeBase._();

  /// Pilihan keyakinan pengguna (CF pengguna). Skala mengikuti Tabel 1 [A]:
  /// mungkin 0,4; kemungkinan besar 0,6; hampir pasti 0,8; pasti 1,0.
  static const List<AnswerChoice> choices = [
    AnswerChoice('Tidak', 0.0),
    AnswerChoice('Tidak tahu', 0.2),
    AnswerChoice('Sedikit yakin', 0.4),
    AnswerChoice('Cukup yakin', 0.6),
    AnswerChoice('Yakin', 0.8),
    AnswerChoice('Sangat yakin', 1.0),
  ];

  /// Daftar rujukan yang ditampilkan di layar "Cara Kerja Metode CF".
  static const List<String> references = [
    'Aji, A. H., Furqon, M. T., & Widodo, A. W. (2018). Sistem Pakar Diagnosa Penyakit Ibu Hamil Menggunakan Metode Certainty Factor (CF). Jurnal Pengembangan Teknologi Informasi dan Ilmu Komputer, 2(5), 2127-2134. Dipakai untuk preeklamsia (Tabel 3, hlm. 2132).',
    'Nurhayati, Farida, S., & Palupi, D. L. M. (2022). Sistem Cerdas Kesehatan Ibu Hamil Menggunakan Metode Certainty Factor. Prosiding Seminar Nasional Teknologi Informasi dan Bisnis (SENATIB) 2022, 228-235. Dipakai untuk anemia ibu hamil (Tabel 4, hlm. 232), CF = MB - MD.',
    'Insani, M. I., Alamsyah, & Putra, A. T. (2018). Implementation of Expert System for Diabetes Diseases using Naive Bayes and Certainty Factor Methods. Scientific Journal of Informatics, 5(2), 185-193. Dipakai untuk diabetes gestasional (Tabel 1, hlm. 188-189).',
  ];

  static const List<Symptom> symptoms = [
    // ---- Keluhan umum (dipakai bersama oleh beberapa kondisi) ----
    Symptom(
      id: 'G01',
      category: 'Keluhan umum',
      shortName: 'Pusing',
      question: 'Apakah Bunda mengalami pusing?',
      help:
          'Kepala terasa berputar, ringan, atau berat, terutama saat berdiri atau berpindah posisi.',
    ),
    Symptom(
      id: 'G02',
      category: 'Keluhan umum',
      shortName: 'Mual/muntah',
      question: 'Apakah Bunda mengalami mual atau muntah?',
      help: 'Mual atau muntah yang terjadi berulang, bukan hanya sesekali.',
    ),
    Symptom(
      id: 'G03',
      category: 'Keluhan umum',
      shortName: 'Mudah lelah',
      question: 'Apakah Bunda mudah merasa lelah?',
      help: 'Badan cepat capek walaupun tidak banyak beraktivitas.',
    ),
    Symptom(
      id: 'G04',
      category: 'Keluhan umum',
      shortName: 'Lemas',
      question: 'Apakah badan Bunda terasa lemas?',
      help: 'Badan terasa tidak bertenaga atau lunglai.',
    ),
    // ---- Tekanan darah (preeklamsia) ----
    Symptom(
      id: 'G05',
      category: 'Tekanan darah',
      shortName: 'Kejang',
      question: 'Apakah Bunda mengalami kejang?',
      help:
          'Tubuh tiba-tiba kaku atau bergerak di luar kendali, biasanya disertai hilang kesadaran.',
      isDanger: true,
    ),
    Symptom(
      id: 'G06',
      category: 'Tekanan darah',
      shortName: 'Nyeri ulu hati',
      question: 'Apakah Bunda mengalami nyeri ulu hati?',
      help: 'Nyeri di bagian tengah atas perut, tepat di bawah tulang dada.',
    ),
    Symptom(
      id: 'G07',
      category: 'Tekanan darah',
      shortName: 'Tekanan darah >160/110',
      question:
          'Apakah tekanan darah Bunda tinggi menurut pemeriksaan tenaga kesehatan?',
      help:
          'Acuan jurnal: tekanan darah lebih dari 160/110 mmHg. Lihat hasil pengukuran terakhir dari bidan, puskesmas, atau tensimeter. Jawab "Tidak tahu" jika belum pernah diukur.',
    ),
    // ---- Anemia ----
    Symptom(
      id: 'G08',
      category: 'Anemia',
      shortName: 'Kulit/bibir/kuku pucat',
      question: 'Apakah kulit, bibir, atau kuku Bunda pucat?',
      help:
          'Tampak lebih pucat dari biasanya, terutama dibandingkan sebelum hamil.',
    ),
    Symptom(
      id: 'G09',
      category: 'Anemia',
      shortName: 'Konjungtiva (kelopak mata bawah) pucat',
      question: 'Apakah bagian dalam kelopak mata bawah Bunda pucat?',
      help:
          'Tarik pelan kelopak mata bawah. Bagian dalam yang normal berwarna merah muda, bukan putih pucat.',
    ),
    Symptom(
      id: 'G10',
      category: 'Anemia',
      shortName: 'Sesak napas',
      question: 'Apakah Bunda mengalami sesak napas?',
      help:
          'Napas terasa berat atau pendek, misalnya saat berjalan atau naik tangga.',
    ),
    Symptom(
      id: 'G11',
      category: 'Anemia',
      shortName: 'Sering mengantuk',
      question: 'Apakah Bunda sering mengantuk?',
      help: 'Rasa kantuk yang kuat dan sering muncul sepanjang hari.',
    ),
    Symptom(
      id: 'G12',
      category: 'Anemia',
      shortName: 'Susah konsentrasi',
      question: 'Apakah Bunda susah berkonsentrasi?',
      help: 'Sulit memusatkan pikiran pada hal yang sedang dikerjakan.',
    ),
    Symptom(
      id: 'G13',
      category: 'Anemia',
      shortName: 'Nyeri dada',
      question: 'Apakah Bunda mengalami nyeri dada?',
      help:
          'Rasa nyeri atau tertekan di dada. Jika nyeri hebat atau muncul tiba-tiba, segera ke fasilitas kesehatan.',
    ),
    // ---- Gula darah (diabetes gestasional) ----
    Symptom(
      id: 'G14',
      category: 'Gula darah',
      shortName: 'Sering haus',
      question: 'Apakah Bunda sering merasa haus?',
      help:
          'Rasa haus yang kuat dan terus-menerus walaupun sudah banyak minum.',
    ),
    Symptom(
      id: 'G15',
      category: 'Gula darah',
      shortName: 'Sering buang air kecil',
      question: 'Apakah Bunda sering buang air kecil?',
      help:
          'Lebih sering dari biasanya, termasuk sering terbangun malam hari untuk buang air kecil.',
    ),
    Symptom(
      id: 'G16',
      category: 'Gula darah',
      shortName: 'Rasa lapar berlebihan',
      question: 'Apakah Bunda sering merasa lapar berlebihan?',
      help: 'Mudah lapar kembali meskipun baru saja makan.',
    ),
    Symptom(
      id: 'G17',
      category: 'Gula darah',
      shortName: 'Kesemutan/mati rasa',
      question: 'Apakah tangan atau kaki Bunda terasa kesemutan atau nyeri?',
      help: 'Rasa tertusuk-tusuk, kebas, atau nyeri pada tangan dan kaki.',
    ),
    Symptom(
      id: 'G18',
      category: 'Gula darah',
      shortName: 'Luka sulit sembuh',
      question: 'Apakah ada luka di kaki Bunda yang tidak kunjung sembuh?',
      help: 'Luka atau borok pada kaki yang tidak membaik dalam waktu lama.',
    ),
    Symptom(
      id: 'G19',
      category: 'Gula darah',
      shortName: 'Mulut kering',
      question: 'Apakah mulut Bunda sering terasa kering?',
      help: 'Mulut dan tenggorokan terasa kering walaupun sudah minum.',
    ),
    Symptom(
      id: 'G20',
      category: 'Gula darah',
      shortName: 'Gatal-gatal',
      question: 'Apakah Bunda sering merasa gatal-gatal?',
      help: 'Rasa gatal di kulit yang sering muncul tanpa sebab yang jelas.',
    ),
    Symptom(
      id: 'G21',
      category: 'Gula darah',
      shortName: 'Obesitas',
      question: 'Apakah berat badan Bunda jauh di atas normal (obesitas)?',
      help:
          'Acuan jurnal: berat badan lebih dari 20% di atas berat badan normal menurut tinggi badan. Tanyakan ke bidan jika tidak yakin.',
    ),
    Symptom(
      id: 'G22',
      category: 'Gula darah',
      shortName: 'Gula darah >140 mg/dl',
      question:
          'Apakah gula darah Bunda tinggi menurut pemeriksaan tenaga kesehatan?',
      help:
          'Acuan jurnal: kadar gula darah lebih dari 140 mg/dl. Lihat hasil pemeriksaan terakhir. Jawab "Tidak tahu" jika belum pernah diperiksa.',
    ),
    // ---- Tanda bahaya (tidak masuk perhitungan CF, hanya memicu peringatan) ----
    Symptom(
      id: 'G23',
      category: 'Tanda bahaya',
      shortName: 'Darah dari jalan lahir',
      question: 'Apakah keluar darah dari jalan lahir?',
      help:
          'Keluar darah dari kemaluan, baik berupa bercak maupun banyak, selama kehamilan.',
      isDanger: true,
    ),
    Symptom(
      id: 'G24',
      category: 'Tanda bahaya',
      shortName: 'Gerakan janin berkurang',
      question: 'Apakah gerakan janin berkurang atau berhenti?',
      help:
          'Bayi terasa jauh lebih jarang bergerak dibandingkan biasanya, atau tidak bergerak sama sekali.',
      isDanger: true,
    ),
  ];

  static const List<Condition> conditions = [
    Condition(
      id: 'P01',
      name: 'Preeklamsia',
      description:
          'Gangguan tekanan darah tinggi pada kehamilan yang perlu pemantauan tenaga kesehatan.',
    ),
    Condition(
      id: 'P02',
      name: 'Anemia kehamilan',
      description:
          'Kadar sel darah merah atau hemoglobin yang rendah pada ibu hamil.',
    ),
    Condition(
      id: 'P03',
      name: 'Diabetes gestasional',
      description:
          'Kadar gula darah tinggi yang pertama kali muncul selama kehamilan.',
    ),
  ];

  /// Aturan: id kondisi -> (id gejala -> CF pakar).
  static const Map<String, Map<String, double>> rules = {
    // P01 Preeklamsia: [A] Tabel 3 (hlm. 2132).
    'P01': {
      'G01': 0.6, // Pusing
      'G02': 0.58, // Muntah
      'G05': 0.6, // Kejang
      'G06': 0.5, // Nyeri ulu hati
      'G07': 0.6, // Tekanan darah > 160/110 mmHg
    },
    // P02 Anemia ibu hamil (P05 di jurnal): [B] Tabel 4 (hlm. 232), CF = MB - MD.
    'P02': {
      'G03': 0.55, // Mudah lelah: 0,75 - 0,2
      'G04': 0.55, // Lemas: 0,65 - 0,1
      'G01': 0.55, // Pusing: 0,7 - 0,15
      'G08': 0.75, // Kulit/bibir/kuku pucat: 0,8 - 0,05
      'G09': 0.65, // Konjungtiva pucat: 0,75 - 0,1
      'G10': 0.10, // Sesak napas: 0,6 - 0,5
      'G11': 0.20, // Sering mengantuk: 0,7 - 0,5
      'G12': 0.30, // Susah konsentrasi: 0,6 - 0,3
      'G13': 0.20, // Nyeri dada: 0,5 - 0,3
    },
    // P03 Diabetes gestasional: [C] Tabel 1 (hlm. 188-189), kolom Gestasional.
    // Pemetaan: baris 24 (lemas/sering mengantuk) -> G04 Lemas;
    // baris 20 (mual/muntah/nyeri perut) -> G02 Mual/muntah.
    'P03': {
      'G14': 0.7, // Baris 10: sering haus
      'G15': 0.7, // Baris 11: sering kencing
      'G16': 0.7, // Baris 12: rasa lapar berlebihan
      'G17': 0.4, // Baris 9: kesemutan/mati rasa/nyeri tangan dan kaki
      'G03': 0.4, // Baris 16: mudah lelah
      'G18': 0.7, // Baris 19: luka kaki tak kunjung sembuh
      'G02': 0.3, // Baris 20: mual/muntah/nyeri perut
      'G19': 0.2, // Baris 21: mulut kering
      'G20': 0.1, // Baris 22: gatal-gatal
      'G04': 0.1, // Baris 24: badan lemas/sering mengantuk
      'G01': 0.1, // Baris 25: kepala pusing
      'G21': 0.6, // Baris 5: obesitas > 20% berat normal
      'G22': 0.9, // Baris 15: gula darah > 140 mg/dl
    },
  };

  static Symptom symptomById(String id) =>
      symptoms.firstWhere((s) => s.id == id);

  static Condition conditionById(String id) =>
      conditions.firstWhere((c) => c.id == id);

  static String headline(RiskLevel level) {
    switch (level) {
      case RiskLevel.high:
        return 'Segera konsultasikan ke bidan atau dokter untuk pemeriksaan lanjutan.';
      case RiskLevel.medium:
        return 'Sebaiknya periksakan diri ke bidan atau puskesmas dalam waktu dekat.';
      case RiskLevel.low:
        return 'Risiko tergolong rendah. Tetap jaga pola hidup sehat dan rutin periksa kehamilan.';
    }
  }

  static List<String> recommendations(RiskLevel level) {
    switch (level) {
      case RiskLevel.high:
        return const [
          'Hubungi bidan atau dokter hari ini.',
          'Catat gejala yang Bunda rasakan dan kapan mulai muncul.',
          'Segera ke fasilitas kesehatan jika gejala bertambah berat.',
        ];
      case RiskLevel.medium:
        return const [
          'Jadwalkan pemeriksaan ke bidan atau puskesmas dalam beberapa hari ini.',
          'Catat gejala yang Bunda rasakan dan pantau perkembangannya.',
          'Segera ke fasilitas kesehatan jika gejala bertambah berat.',
        ];
      case RiskLevel.low:
        return const [
          'Lanjutkan pemeriksaan kehamilan secara rutin.',
          'Konsumsi makanan bergizi dan suplemen sesuai anjuran bidan.',
          'Ulangi skrining jika muncul gejala baru.',
        ];
    }
  }

  static const String dangerWarning =
      'Ada tanda bahaya. Segera ke fasilitas kesehatan terdekat, apa pun hasil skrining.';
}
=======
import 'models.dart';

/// Basis pengetahuan sistem pakar.
///
/// Nilai CF pakar diambil dari jurnal (bukan ditentukan sendiri):
///
/// [A] Aji, A. H., Furqon, M. T., & Widodo, A. W. (2018). Sistem Pakar Diagnosa
///     Penyakit Ibu Hamil Menggunakan Metode Certainty Factor (CF). Jurnal
///     Pengembangan Teknologi Informasi dan Ilmu Komputer, 2(5), 2127-2134.
///     Preeklamsia: Tabel 3 (hlm. 2132). Makna nilai CF: Tabel 1 (hlm. 2129).
///
/// [B] Nurhayati, Farida, S., & Palupi, D. L. M. (2022). Sistem Cerdas Kesehatan Ibu
///     Hamil Menggunakan Metode Certainty Factor. Prosiding Seminar Nasional
///     Teknologi Informasi dan Bisnis (SENATIB) 2022, hlm. 228-235.
///     Anemia ibu hamil (P05): Tabel 4 (hlm. 232). CF = MB - MD.
///
/// [C] Insani, M. I., Alamsyah, & Putra, A. T. (2018). Implementation of Expert
///     System for Diabetes Diseases using Naive Bayes and Certainty Factor
///     Methods. Scientific Journal of Informatics, 5(2), 185-193.
///     Diabetes gestasional: Tabel 1 (hlm. 188-189), kolom Gestasional.
class KnowledgeBase {
  KnowledgeBase._();

  /// Pilihan keyakinan pengguna (CF pengguna). Skala mengikuti Tabel 1 [A]:
  /// mungkin 0,4; kemungkinan besar 0,6; hampir pasti 0,8; pasti 1,0.
  static const List<AnswerChoice> choices = [
    AnswerChoice('Tidak', 0.0),
    AnswerChoice('Tidak tahu', 0.2),
    AnswerChoice('Sedikit yakin', 0.4),
    AnswerChoice('Cukup yakin', 0.6),
    AnswerChoice('Yakin', 0.8),
    AnswerChoice('Sangat yakin', 1.0),
  ];

  /// Daftar rujukan yang ditampilkan di layar "Cara Kerja Metode CF".
  static const List<String> references = [
    'Aji, A. H., Furqon, M. T., & Widodo, A. W. (2018). Sistem Pakar Diagnosa Penyakit Ibu Hamil Menggunakan Metode Certainty Factor (CF). Jurnal Pengembangan Teknologi Informasi dan Ilmu Komputer, 2(5), 2127-2134. Dipakai untuk preeklamsia (Tabel 3, hlm. 2132).',
    'Nurhayati, Farida, S., & Palupi, D. L. M. (2022). Sistem Cerdas Kesehatan Ibu Hamil Menggunakan Metode Certainty Factor. Prosiding Seminar Nasional Teknologi Informasi dan Bisnis (SENATIB) 2022, 228-235. Dipakai untuk anemia ibu hamil (Tabel 4, hlm. 232), CF = MB - MD.',
    'Insani, M. I., Alamsyah, & Putra, A. T. (2018). Implementation of Expert System for Diabetes Diseases using Naive Bayes and Certainty Factor Methods. Scientific Journal of Informatics, 5(2), 185-193. Dipakai untuk diabetes gestasional (Tabel 1, hlm. 188-189).',
  ];

  static const List<Symptom> symptoms = [
    // ---- Keluhan umum (dipakai bersama oleh beberapa kondisi) ----
    Symptom(
      id: 'G01',
      category: 'Keluhan umum',
      shortName: 'Pusing',
      question: 'Apakah Bunda mengalami pusing?',
      help:
          'Kepala terasa berputar, ringan, atau berat, terutama saat berdiri atau berpindah posisi.',
    ),
    Symptom(
      id: 'G02',
      category: 'Keluhan umum',
      shortName: 'Mual/muntah',
      question: 'Apakah Bunda mengalami mual atau muntah?',
      help: 'Mual atau muntah yang terjadi berulang, bukan hanya sesekali.',
    ),
    Symptom(
      id: 'G03',
      category: 'Keluhan umum',
      shortName: 'Mudah lelah',
      question: 'Apakah Bunda mudah merasa lelah?',
      help: 'Badan cepat capek walaupun tidak banyak beraktivitas.',
    ),
    Symptom(
      id: 'G04',
      category: 'Keluhan umum',
      shortName: 'Lemas',
      question: 'Apakah badan Bunda terasa lemas?',
      help: 'Badan terasa tidak bertenaga atau lunglai.',
    ),
    // ---- Tekanan darah (preeklamsia) ----
    Symptom(
      id: 'G05',
      category: 'Tekanan darah',
      shortName: 'Kejang',
      question: 'Apakah Bunda mengalami kejang?',
      help:
          'Tubuh tiba-tiba kaku atau bergerak di luar kendali, biasanya disertai hilang kesadaran.',
      isDanger: true,
    ),
    Symptom(
      id: 'G06',
      category: 'Tekanan darah',
      shortName: 'Nyeri ulu hati',
      question: 'Apakah Bunda mengalami nyeri ulu hati?',
      help: 'Nyeri di bagian tengah atas perut, tepat di bawah tulang dada.',
    ),
    Symptom(
      id: 'G07',
      category: 'Tekanan darah',
      shortName: 'Tekanan darah >160/110',
      question:
          'Apakah tekanan darah Bunda tinggi menurut pemeriksaan tenaga kesehatan?',
      help:
          'Acuan jurnal: tekanan darah lebih dari 160/110 mmHg. Lihat hasil pengukuran terakhir dari bidan, puskesmas, atau tensimeter. Jawab "Tidak tahu" jika belum pernah diukur.',
    ),
    // ---- Anemia ----
    Symptom(
      id: 'G08',
      category: 'Anemia',
      shortName: 'Kulit/bibir/kuku pucat',
      question: 'Apakah kulit, bibir, atau kuku Bunda pucat?',
      help:
          'Tampak lebih pucat dari biasanya, terutama dibandingkan sebelum hamil.',
    ),
    Symptom(
      id: 'G09',
      category: 'Anemia',
      shortName: 'Konjungtiva (kelopak mata bawah) pucat',
      question: 'Apakah bagian dalam kelopak mata bawah Bunda pucat?',
      help:
          'Tarik pelan kelopak mata bawah. Bagian dalam yang normal berwarna merah muda, bukan putih pucat.',
    ),
    Symptom(
      id: 'G10',
      category: 'Anemia',
      shortName: 'Sesak napas',
      question: 'Apakah Bunda mengalami sesak napas?',
      help:
          'Napas terasa berat atau pendek, misalnya saat berjalan atau naik tangga.',
    ),
    Symptom(
      id: 'G11',
      category: 'Anemia',
      shortName: 'Sering mengantuk',
      question: 'Apakah Bunda sering mengantuk?',
      help: 'Rasa kantuk yang kuat dan sering muncul sepanjang hari.',
    ),
    Symptom(
      id: 'G12',
      category: 'Anemia',
      shortName: 'Susah konsentrasi',
      question: 'Apakah Bunda susah berkonsentrasi?',
      help: 'Sulit memusatkan pikiran pada hal yang sedang dikerjakan.',
    ),
    Symptom(
      id: 'G13',
      category: 'Anemia',
      shortName: 'Nyeri dada',
      question: 'Apakah Bunda mengalami nyeri dada?',
      help:
          'Rasa nyeri atau tertekan di dada. Jika nyeri hebat atau muncul tiba-tiba, segera ke fasilitas kesehatan.',
    ),
    // ---- Gula darah (diabetes gestasional) ----
    Symptom(
      id: 'G14',
      category: 'Gula darah',
      shortName: 'Sering haus',
      question: 'Apakah Bunda sering merasa haus?',
      help:
          'Rasa haus yang kuat dan terus-menerus walaupun sudah banyak minum.',
    ),
    Symptom(
      id: 'G15',
      category: 'Gula darah',
      shortName: 'Sering buang air kecil',
      question: 'Apakah Bunda sering buang air kecil?',
      help:
          'Lebih sering dari biasanya, termasuk sering terbangun malam hari untuk buang air kecil.',
    ),
    Symptom(
      id: 'G16',
      category: 'Gula darah',
      shortName: 'Rasa lapar berlebihan',
      question: 'Apakah Bunda sering merasa lapar berlebihan?',
      help: 'Mudah lapar kembali meskipun baru saja makan.',
    ),
    Symptom(
      id: 'G17',
      category: 'Gula darah',
      shortName: 'Kesemutan/mati rasa',
      question: 'Apakah tangan atau kaki Bunda terasa kesemutan atau nyeri?',
      help: 'Rasa tertusuk-tusuk, kebas, atau nyeri pada tangan dan kaki.',
    ),
    Symptom(
      id: 'G18',
      category: 'Gula darah',
      shortName: 'Luka sulit sembuh',
      question: 'Apakah ada luka di kaki Bunda yang tidak kunjung sembuh?',
      help: 'Luka atau borok pada kaki yang tidak membaik dalam waktu lama.',
    ),
    Symptom(
      id: 'G19',
      category: 'Gula darah',
      shortName: 'Mulut kering',
      question: 'Apakah mulut Bunda sering terasa kering?',
      help: 'Mulut dan tenggorokan terasa kering walaupun sudah minum.',
    ),
    Symptom(
      id: 'G20',
      category: 'Gula darah',
      shortName: 'Gatal-gatal',
      question: 'Apakah Bunda sering merasa gatal-gatal?',
      help: 'Rasa gatal di kulit yang sering muncul tanpa sebab yang jelas.',
    ),
    Symptom(
      id: 'G21',
      category: 'Gula darah',
      shortName: 'Obesitas',
      question: 'Apakah berat badan Bunda jauh di atas normal (obesitas)?',
      help:
          'Acuan jurnal: berat badan lebih dari 20% di atas berat badan normal menurut tinggi badan. Tanyakan ke bidan jika tidak yakin.',
    ),
    Symptom(
      id: 'G22',
      category: 'Gula darah',
      shortName: 'Gula darah >140 mg/dl',
      question:
          'Apakah gula darah Bunda tinggi menurut pemeriksaan tenaga kesehatan?',
      help:
          'Acuan jurnal: kadar gula darah lebih dari 140 mg/dl. Lihat hasil pemeriksaan terakhir. Jawab "Tidak tahu" jika belum pernah diperiksa.',
    ),
    // ---- Tanda bahaya (tidak masuk perhitungan CF, hanya memicu peringatan) ----
    Symptom(
      id: 'G23',
      category: 'Tanda bahaya',
      shortName: 'Darah dari jalan lahir',
      question: 'Apakah keluar darah dari jalan lahir?',
      help:
          'Keluar darah dari kemaluan, baik berupa bercak maupun banyak, selama kehamilan.',
      isDanger: true,
    ),
    Symptom(
      id: 'G24',
      category: 'Tanda bahaya',
      shortName: 'Gerakan janin berkurang',
      question: 'Apakah gerakan janin berkurang atau berhenti?',
      help:
          'Bayi terasa jauh lebih jarang bergerak dibandingkan biasanya, atau tidak bergerak sama sekali.',
      isDanger: true,
    ),
  ];

  static const List<Condition> conditions = [
    Condition(
      id: 'P01',
      name: 'Preeklamsia',
      description:
          'Gangguan tekanan darah tinggi pada kehamilan yang perlu pemantauan tenaga kesehatan.',
    ),
    Condition(
      id: 'P02',
      name: 'Anemia kehamilan',
      description:
          'Kadar sel darah merah atau hemoglobin yang rendah pada ibu hamil.',
    ),
    Condition(
      id: 'P03',
      name: 'Diabetes gestasional',
      description:
          'Kadar gula darah tinggi yang pertama kali muncul selama kehamilan.',
    ),
  ];

  /// Aturan: id kondisi -> (id gejala -> CF pakar).
  static const Map<String, Map<String, double>> rules = {
    // P01 Preeklamsia: [A] Tabel 3 (hlm. 2132).
    'P01': {
      'G01': 0.6, // Pusing
      'G02': 0.58, // Muntah
      'G05': 0.6, // Kejang
      'G06': 0.5, // Nyeri ulu hati
      'G07': 0.6, // Tekanan darah > 160/110 mmHg
    },
    // P02 Anemia ibu hamil (P05 di jurnal): [B] Tabel 4 (hlm. 232), CF = MB - MD.
    'P02': {
      'G03': 0.55, // Mudah lelah: 0,75 - 0,2
      'G04': 0.55, // Lemas: 0,65 - 0,1
      'G01': 0.55, // Pusing: 0,7 - 0,15
      'G08': 0.75, // Kulit/bibir/kuku pucat: 0,8 - 0,05
      'G09': 0.65, // Konjungtiva pucat: 0,75 - 0,1
      'G10': 0.10, // Sesak napas: 0,6 - 0,5
      'G11': 0.20, // Sering mengantuk: 0,7 - 0,5
      'G12': 0.30, // Susah konsentrasi: 0,6 - 0,3
      'G13': 0.20, // Nyeri dada: 0,5 - 0,3
    },
    // P03 Diabetes gestasional: [C] Tabel 1 (hlm. 188-189), kolom Gestasional.
    // Pemetaan: baris 24 (lemas/sering mengantuk) -> G04 Lemas;
    // baris 20 (mual/muntah/nyeri perut) -> G02 Mual/muntah.
    'P03': {
      'G14': 0.7, // Baris 10: sering haus
      'G15': 0.7, // Baris 11: sering kencing
      'G16': 0.7, // Baris 12: rasa lapar berlebihan
      'G17': 0.4, // Baris 9: kesemutan/mati rasa/nyeri tangan dan kaki
      'G03': 0.4, // Baris 16: mudah lelah
      'G18': 0.7, // Baris 19: luka kaki tak kunjung sembuh
      'G02': 0.3, // Baris 20: mual/muntah/nyeri perut
      'G19': 0.2, // Baris 21: mulut kering
      'G20': 0.1, // Baris 22: gatal-gatal
      'G04': 0.1, // Baris 24: badan lemas/sering mengantuk
      'G01': 0.1, // Baris 25: kepala pusing
      'G21': 0.6, // Baris 5: obesitas > 20% berat normal
      'G22': 0.9, // Baris 15: gula darah > 140 mg/dl
    },
  };

  static Symptom symptomById(String id) =>
      symptoms.firstWhere((s) => s.id == id);

  static Condition conditionById(String id) =>
      conditions.firstWhere((c) => c.id == id);

  static String headline(RiskLevel level) {
    switch (level) {
      case RiskLevel.high:
        return 'Segera konsultasikan ke bidan atau dokter untuk pemeriksaan lanjutan.';
      case RiskLevel.medium:
        return 'Sebaiknya periksakan diri ke bidan atau puskesmas dalam waktu dekat.';
      case RiskLevel.low:
        return 'Risiko tergolong rendah. Tetap jaga pola hidup sehat dan rutin periksa kehamilan.';
    }
  }

  static List<String> recommendations(RiskLevel level) {
    switch (level) {
      case RiskLevel.high:
        return const [
          'Hubungi bidan atau dokter hari ini.',
          'Catat gejala yang Bunda rasakan dan kapan mulai muncul.',
          'Segera ke fasilitas kesehatan jika gejala bertambah berat.',
        ];
      case RiskLevel.medium:
        return const [
          'Jadwalkan pemeriksaan ke bidan atau puskesmas dalam beberapa hari ini.',
          'Catat gejala yang Bunda rasakan dan pantau perkembangannya.',
          'Segera ke fasilitas kesehatan jika gejala bertambah berat.',
        ];
      case RiskLevel.low:
        return const [
          'Lanjutkan pemeriksaan kehamilan secara rutin.',
          'Konsumsi makanan bergizi dan suplemen sesuai anjuran bidan.',
          'Ulangi skrining jika muncul gejala baru.',
        ];
    }
  }

  static const String dangerWarning =
      'Ada tanda bahaya. Segera ke fasilitas kesehatan terdekat, apa pun hasil skrining.';
}
>>>>>>> 4700eb57301b64c09ade0d180cee905834cd562e
