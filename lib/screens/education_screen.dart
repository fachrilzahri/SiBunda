<<<<<<< HEAD
import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';

class Article {
  const Article({
    required this.title,
    required this.category,
    required this.readTime,
    required this.icon,
    required this.paragraphs,
  });

  final String title;
  final String category;
  final String readTime;
  final IconData icon;
  final List<String> paragraphs;
}

/// Konten edukasi contoh. Validasi isi dengan tenaga kesehatan dan
/// cantumkan rujukan resmi sebelum dipublikasikan.
const List<Article> articles = [
  Article(
    title: 'Mengenal Tanda Bahaya Kehamilan',
    category: 'Tanda Bahaya',
    readTime: '5 menit baca',
    icon: Icons.warning_amber_rounded,
    paragraphs: [
      'Beberapa tanda selama kehamilan perlu segera diperiksakan ke bidan, dokter, atau fasilitas kesehatan terdekat.',
      'Tanda yang perlu diwaspadai antara lain: keluar darah dari jalan lahir, sakit kepala hebat yang disertai pandangan kabur, bengkak mendadak pada wajah atau tangan, demam tinggi, gerakan janin berkurang atau berhenti, keluar cairan ketuban sebelum waktunya, dan nyeri perut yang hebat.',
      'Jika salah satu tanda tersebut muncul, jangan menunggu. Segera hubungi tenaga kesehatan atau datang ke fasilitas kesehatan.',
    ],
  ),
  Article(
    title: 'Nutrisi Penting untuk Ibu Hamil',
    category: 'Nutrisi',
    readTime: '4 menit baca',
    icon: Icons.restaurant_outlined,
    paragraphs: [
      'Makanan bergizi seimbang membantu pertumbuhan janin dan menjaga kesehatan ibu selama kehamilan.',
      'Usahakan setiap hari mengonsumsi sumber karbohidrat, protein hewani dan nabati, sayur, serta buah. Zat besi, asam folat, dan kalsium penting untuk ibu hamil.',
      'Minum air putih yang cukup, hindari makanan mentah atau setengah matang, dan batasi kafein. Konsumsi suplemen sesuai anjuran bidan atau dokter.',
    ],
  ),
  Article(
    title: 'Jadwal Pemeriksaan Kehamilan (ANC)',
    category: 'Pemeriksaan',
    readTime: '3 menit baca',
    icon: Icons.medical_services_outlined,
    paragraphs: [
      'Pemeriksaan kehamilan (antenatal care/ANC) dilakukan secara berkala untuk memantau kesehatan ibu dan janin.',
      'Pedoman yang berlaku di Indonesia menganjurkan minimal enam kali kunjungan selama kehamilan, termasuk pemeriksaan USG oleh dokter. Tanyakan jadwal yang tepat kepada bidan atau dokter Bunda.',
      'Bawa buku KIA setiap kali periksa agar catatan kehamilan Bunda selalu terpantau.',
    ],
  ),
  Article(
    title: 'Mengenal Preeklamsia, Anemia, dan Diabetes Gestasional',
    category: 'Tanda Bahaya',
    readTime: '6 menit baca',
    icon: Icons.menu_book_outlined,
    paragraphs: [
      'Preeklamsia adalah gangguan tekanan darah tinggi pada kehamilan yang dapat disertai bengkak, sakit kepala, dan gangguan penglihatan. Kondisi ini perlu pemantauan tenaga kesehatan.',
      'Anemia adalah kondisi ketika kadar hemoglobin dalam darah rendah. Gejalanya antara lain mudah lelah, pucat, pusing, dan jantung berdebar.',
      'Diabetes gestasional adalah kadar gula darah tinggi yang pertama kali muncul saat hamil. Gejalanya dapat berupa sering haus, sering buang air kecil, dan mudah lapar, namun sering kali tidak terasa sehingga perlu pemeriksaan.',
      'Pemeriksaan rutin membantu mendeteksi ketiganya sejak dini. Ikuti anjuran bidan atau dokter, termasuk konsumsi tablet tambah darah dan pengaturan makan bila dianjurkan.',
    ],
  ),
];

class EducationScreen extends StatefulWidget {
  const EducationScreen({super.key});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  static const _categories = [
    'Semua',
    'Tanda Bahaya',
    'Nutrisi',
    'Pemeriksaan'
  ];
  int _selected = 0;

  static const _tints = <String, List<Color>>{
    'Tanda Bahaya': [AppColors.riskHighSoft, AppColors.riskHigh],
    'Nutrisi': [AppColors.riskLowSoft, AppColors.riskLow],
    'Pemeriksaan': [AppColors.secondarySoft, AppColors.secondary],
  };

  @override
  Widget build(BuildContext context) {
    final category = _categories[_selected];
    final list = category == 'Semua'
        ? articles
        : articles.where((a) => a.category == category).toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text('Edukasi Kehamilan', style: AppText.h1()),
          const SizedBox(height: 16),
          FilterChips(
            labels: _categories,
            selectedIndex: _selected,
            onSelected: (i) => setState(() => _selected = i),
          ),
          const SizedBox(height: 16),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'Belum ada artikel pada kategori ini.',
                  style: AppText.body(color: AppColors.textMuted),
                ),
              ),
            ),
          for (final a in list) ...[
            AppCard(
              padding: const EdgeInsets.all(14),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => ArticleScreen(article: a)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: (_tints[a.category] ??
                          const [
                            AppColors.primarySoft,
                            AppColors.primaryDark
                          ])[0],
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      a.icon,
                      size: 26,
                      color: (_tints[a.category] ??
                          const [
                            AppColors.primarySoft,
                            AppColors.primaryDark
                          ])[1],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.title, style: AppText.bodyMedium()),
                        const SizedBox(height: 4),
                        Text('${a.category} • ${a.readTime}',
                            style: AppText.caption()),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppColors.textMuted),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Edukasi'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text(article.title, style: AppText.h1()),
                  const SizedBox(height: 6),
                  Text('${article.category} • ${article.readTime}',
                      style: AppText.caption()),
                  const SizedBox(height: 20),
                  for (final p in article.paragraphs) ...[
                    Text(p, style: AppText.body().copyWith(height: 1.7)),
                    const SizedBox(height: 14),
                  ],
                  const SizedBox(height: 6),
                  const InfoBanner(
                    text:
                        'Informasi umum untuk edukasi. Bukan pengganti konsultasi dengan tenaga kesehatan.',
                    icon: Icons.info_outline,
                    foreground: AppColors.secondary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
=======
import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';

class Article {
  const Article({
    required this.title,
    required this.category,
    required this.readTime,
    required this.icon,
    required this.paragraphs,
  });

  final String title;
  final String category;
  final String readTime;
  final IconData icon;
  final List<String> paragraphs;
}

/// Konten edukasi contoh. Validasi isi dengan tenaga kesehatan dan
/// cantumkan rujukan resmi sebelum dipublikasikan.
const List<Article> articles = [
  Article(
    title: 'Mengenal Tanda Bahaya Kehamilan',
    category: 'Tanda Bahaya',
    readTime: '5 menit baca',
    icon: Icons.warning_amber_rounded,
    paragraphs: [
      'Beberapa tanda selama kehamilan perlu segera diperiksakan ke bidan, dokter, atau fasilitas kesehatan terdekat.',
      'Tanda yang perlu diwaspadai antara lain: keluar darah dari jalan lahir, sakit kepala hebat yang disertai pandangan kabur, bengkak mendadak pada wajah atau tangan, demam tinggi, gerakan janin berkurang atau berhenti, keluar cairan ketuban sebelum waktunya, dan nyeri perut yang hebat.',
      'Jika salah satu tanda tersebut muncul, jangan menunggu. Segera hubungi tenaga kesehatan atau datang ke fasilitas kesehatan.',
    ],
  ),
  Article(
    title: 'Nutrisi Penting untuk Ibu Hamil',
    category: 'Nutrisi',
    readTime: '4 menit baca',
    icon: Icons.restaurant_outlined,
    paragraphs: [
      'Makanan bergizi seimbang membantu pertumbuhan janin dan menjaga kesehatan ibu selama kehamilan.',
      'Usahakan setiap hari mengonsumsi sumber karbohidrat, protein hewani dan nabati, sayur, serta buah. Zat besi, asam folat, dan kalsium penting untuk ibu hamil.',
      'Minum air putih yang cukup, hindari makanan mentah atau setengah matang, dan batasi kafein. Konsumsi suplemen sesuai anjuran bidan atau dokter.',
    ],
  ),
  Article(
    title: 'Jadwal Pemeriksaan Kehamilan (ANC)',
    category: 'Pemeriksaan',
    readTime: '3 menit baca',
    icon: Icons.medical_services_outlined,
    paragraphs: [
      'Pemeriksaan kehamilan (antenatal care/ANC) dilakukan secara berkala untuk memantau kesehatan ibu dan janin.',
      'Pedoman yang berlaku di Indonesia menganjurkan minimal enam kali kunjungan selama kehamilan, termasuk pemeriksaan USG oleh dokter. Tanyakan jadwal yang tepat kepada bidan atau dokter Bunda.',
      'Bawa buku KIA setiap kali periksa agar catatan kehamilan Bunda selalu terpantau.',
    ],
  ),
  Article(
    title: 'Mengenal Preeklamsia, Anemia, dan Diabetes Gestasional',
    category: 'Tanda Bahaya',
    readTime: '6 menit baca',
    icon: Icons.menu_book_outlined,
    paragraphs: [
      'Preeklamsia adalah gangguan tekanan darah tinggi pada kehamilan yang dapat disertai bengkak, sakit kepala, dan gangguan penglihatan. Kondisi ini perlu pemantauan tenaga kesehatan.',
      'Anemia adalah kondisi ketika kadar hemoglobin dalam darah rendah. Gejalanya antara lain mudah lelah, pucat, pusing, dan jantung berdebar.',
      'Diabetes gestasional adalah kadar gula darah tinggi yang pertama kali muncul saat hamil. Gejalanya dapat berupa sering haus, sering buang air kecil, dan mudah lapar, namun sering kali tidak terasa sehingga perlu pemeriksaan.',
      'Pemeriksaan rutin membantu mendeteksi ketiganya sejak dini. Ikuti anjuran bidan atau dokter, termasuk konsumsi tablet tambah darah dan pengaturan makan bila dianjurkan.',
    ],
  ),
];

class EducationScreen extends StatefulWidget {
  const EducationScreen({super.key});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  static const _categories = [
    'Semua',
    'Tanda Bahaya',
    'Nutrisi',
    'Pemeriksaan'
  ];
  int _selected = 0;

  static const _tints = <String, List<Color>>{
    'Tanda Bahaya': [AppColors.riskHighSoft, AppColors.riskHigh],
    'Nutrisi': [AppColors.riskLowSoft, AppColors.riskLow],
    'Pemeriksaan': [AppColors.secondarySoft, AppColors.secondary],
  };

  @override
  Widget build(BuildContext context) {
    final category = _categories[_selected];
    final list = category == 'Semua'
        ? articles
        : articles.where((a) => a.category == category).toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text('Edukasi Kehamilan', style: AppText.h1()),
          const SizedBox(height: 16),
          FilterChips(
            labels: _categories,
            selectedIndex: _selected,
            onSelected: (i) => setState(() => _selected = i),
          ),
          const SizedBox(height: 16),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'Belum ada artikel pada kategori ini.',
                  style: AppText.body(color: AppColors.textMuted),
                ),
              ),
            ),
          for (final a in list) ...[
            AppCard(
              padding: const EdgeInsets.all(14),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => ArticleScreen(article: a)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: (_tints[a.category] ??
                          const [
                            AppColors.primarySoft,
                            AppColors.primaryDark
                          ])[0],
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      a.icon,
                      size: 26,
                      color: (_tints[a.category] ??
                          const [
                            AppColors.primarySoft,
                            AppColors.primaryDark
                          ])[1],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.title, style: AppText.bodyMedium()),
                        const SizedBox(height: 4),
                        Text('${a.category} • ${a.readTime}',
                            style: AppText.caption()),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppColors.textMuted),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Edukasi'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text(article.title, style: AppText.h1()),
                  const SizedBox(height: 6),
                  Text('${article.category} • ${article.readTime}',
                      style: AppText.caption()),
                  const SizedBox(height: 20),
                  for (final p in article.paragraphs) ...[
                    Text(p, style: AppText.body().copyWith(height: 1.7)),
                    const SizedBox(height: 14),
                  ],
                  const SizedBox(height: 6),
                  const InfoBanner(
                    text:
                        'Informasi umum untuk edukasi. Bukan pengganti konsultasi dengan tenaga kesehatan.',
                    icon: Icons.info_outline,
                    foreground: AppColors.secondary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
>>>>>>> 4700eb57301b64c09ade0d180cee905834cd562e
