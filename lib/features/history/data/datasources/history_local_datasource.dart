import '../models/history_era_model.dart';

abstract class HistoryLocalDataSource {
  List<HistoryEraModel> getHistoryTimeline();
}

class HistoryLocalDataSourceImpl implements HistoryLocalDataSource {
  static const List<HistoryEraModel> _timelineData = [
    HistoryEraModel(
      id: 'era_kanjuruhan',
      chip: 'Abad ke-8 M',
      period: 'Zaman Kuno (760 M)',
      title: 'Jejak Peradaban Kerajaan Kanjuruhan',
      description:
          'Kawasan Dinoyo memiliki akar sejarah tua sejak era Kerajaan Kanjuruhan (abad ke-8 Masehi) yang berpusat di sekitar lembah Sungai Metro dan Brantas, Malang. Keberadaan peradaban ini tercatat dalam Prasasti Dinoyo (682 Saka / 760 M) pada masa Raja Gajayana serta peninggalan Candi Badut, sebelum tradisi pengolahan tanah liat berkembang di wilayah Dinoyo.',
      culturalSignificance:
          'Tanah liat aluvial di sekitar lembah Sungai Brantas sejak lama dimanfaatkan masyarakat lokal dan menjadi fondasi kuat bagi lahirnya sentra kerajinan gerabah di kemudian hari.',
      imageAsset: 'assets/images/history_1930.jpg',
      keyMilestones: [
        'Prasasti Dinoyo bertarikh 682 Saka (760 M) peninggalan Kerajaan Kanjuruhan',
        'Situs sejarah Candi Badut pada masa pemerintahan Raja Gajayana',
        'Pemanfaatan lempung aluvial di kawasan lembah Sungai Brantas'
      ],
    ),
    HistoryEraModel(
      id: 'era_1930',
      chip: '1930-an',
      period: 'Era Kolonial 1930-an',
      title: 'Rintisan Industri Gerabah Rakyat',
      description:
          'Sekitar tahun 1930, masyarakat dan para petani di Dinoyo mulai merintis pembuatan gerabah tanah liat sawah secara swadaya sebagai mata pencaharian tambahan hingga utama. Produk awalnya berupa peralatan rumah tangga seperti gentong air, kreweng, kendi, dan cobek dengan teknik meja putar tradisional dan pembakaran terbuka.',
      culturalSignificance:
          'Awal mula terbentuknya komunitas perajin yang saling bertetangga dan mewariskan keterampilan mengolah tanah liat secara turun-temurun di Dinoyo.',
      imageAsset: 'assets/images/history_1930.jpg',
      keyMilestones: [
        'Rintisan swadaya produksi kendi, gentong, dan peralatan rumah tangga',
        'Penerapan teknik meja putar manual tradisional',
        'Transformasi warga setempat menjadi sentra perajin gerabah'
      ],
    ),
    HistoryEraModel(
      id: 'era_1957',
      chip: '1957',
      period: 'Tahun 1953 - 1957',
      title: 'Inovasi Porselen & Pabrik Keramik Dinoyo',
      description:
          'Setelah pembentukan LEPPIN Departemen Perindustrian (1953) dan inovasi bahan tanah liat putih pada 1955, pemerintah mendirikan Pabrik Keramik Dinoyo (KY 5 / Keramika Yasa) pada tahun 1957 atas usulan Balai Peneliti Keramik Bandung yang diresmikan oleh Wakil Presiden Moh. Hatta. Pabrik percontohan ini memperkenalkan material kaolin, kuarsa, feldspar, teknik cetak tuang (slip casting), jiggering, serta tungku suhu tinggi sekitar 1.200?C.',
      culturalSignificance:
          'Momen lompatan teknologi terpenting: transisi dari gerabah tanah liat merah biasa menjadi keramik semi-porselen dan porselen putih yang lebih halus dan kuat.',
      imageAsset: 'assets/images/history_1957.jpg',
      keyMilestones: [
        'Inovasi tanah liat putih (1955) dan berdirinya Pabrik Keramik Dinoyo (1957)',
        'Pengenalan sistem produksi slip casting, jiggering, dan bahan kaolin',
        'Pembakaran keramik suhu tinggi sekitar 1.200?C'
      ],
    ),
    HistoryEraModel(
      id: 'era_keemasan',
      chip: '1980-1990an',
      period: 'Era Keemasan',
      title: 'Masa Kejayaan, Koperasi KOPINKRA & Ekspor',
      description:
          'Keterampilan dari pabrik induk menyebar ke masyarakat sekitar hingga berkembang puluhan unit usaha keluarga di Dinoyo (bahkan mencapai ratusan pengrajin di Malang Raya pada puncaknya tahun 1998). Melalui wadah koperasi seperti KOPINKRA dan pemasaran kolektif, keramik Dinoyo menembus pasar kota-kota besar Indonesia serta ekspor ke luar negeri seperti Italia, Jepang, dan Australia.',
      culturalSignificance:
          'Mengukuhkan Dinoyo sebagai salah satu sentra keramik terkemuka di Jawa Timur dan Indonesia bersama sentra kerajinan tanah liat lainnya.',
      imageAsset: 'assets/images/history_golden.jpg',
      keyMilestones: [
        'Penguatan jaringan perajin lewat koperasi dan usaha keluarga',
        'Pemasaran ke kota besar Indonesia serta ekspor ke Italia, Jepang, dan Australia',
        'Puluhan sanggar produksi aktif berkembang di kawasan Jl. MT Haryono IX'
      ],
    ),
    HistoryEraModel(
      id: 'era_warisan_desain',
      chip: 'Warisan Seni',
      period: 'Ciri Visual',
      title: 'Motif Miring & Ragam Glasir Khas Dinoyo',
      description:
          'Salah satu corak yang populer pada keramik Dinoyo adalah "Motif Miring", yakni pola lukis garis simetris dan diagonal sederhana yang memberi kesan rapi sekaligus elegan. Selain motif garis, para pengrajin juga mengembangkan beragam glasir klasik seperti biru-putih yang terinspirasi porselen Tiongkok, hijau seladon, hingga efek retak seribu (crackle).',
      culturalSignificance:
          'Perpaduan teknik glasir porselen suhu tinggi dengan corak sederhana khas perajin lokal menjadikan keramik Dinoyo mudah dikenali dan diminati sebagai suvenir maupun dekorasi.',
      imageAsset: 'assets/images/history_motif.jpg',
      keyMilestones: [
        'Pengembangan "Motif Miring" bergaris simetris khas Dinoyo',
        'Eksplorasi glasir biru-putih, hijau seladon, dan retak seribu (crackle)',
        'Diversifikasi produk menjadi guci, vas, poci, hingga suvenir acara'
      ],
    ),
    HistoryEraModel(
      id: 'era_krisis_2003',
      chip: '1998-2003',
      period: 'Era Transformasi',
      title: 'Penutupan Pabrik Induk, Gasifikasi & UMKM Mandiri',
      description:
          'Pasca krisis ekonomi 1998 dan kenaikan biaya produksi, pabrik induk keramik milik pemerintah resmi berhenti beroperasi pada tahun 2003. Para pengrajin lokal mengambil alih estafet industri dengan membuka usaha rumahan (home industry) dan galeri mandiri di sepanjang Jl. MT Haryono IX, serta beralih dari tungku minyak tanah ke bahan bakar gas LPG yang lebih bersih dan efisien.',
      culturalSignificance:
          'Kemandirian dan daya tahan pengrajin rumahan berhasil menjaga keberlangsungan tradisi keramik Dinoyo hingga saat ini.',
      imageAsset: 'assets/images/history_krisis.jpg',
      keyMilestones: [
        'Penutupan pabrik induk tahun 2003 dan peralihan penuh ke UMKM rumahan',
        'Konversi bahan bakar tungku pembakaran ke gas LPG',
        'Pertumbuhan puluhan toko dan galeri keluarga di Jl. MT Haryono IX'
      ],
    ),
    HistoryEraModel(
      id: 'era_kini',
      chip: 'Kini',
      period: '2010 - Sekarang',
      title: 'Kampung Wisata Tematik & Sentra Edu-Tour',
      description:
          'Pemerintah Kota Malang meresmikan kawasan ini sebagai "Kampung Wisata Keramik Dinoyo" pada tahun 2010. Koridor kampung dihias dengan mozaik pecahan keramik dan monumen tematik, sementara sekitar dua puluh lebih toko serta sanggar aktif membuka paket wisata edukasi pembuatan keramik bagi pelajar dan wisatawan.',
      culturalSignificance:
          'Keramik Dinoyo berkembang tidak hanya sebagai sentra penjualan kerajinan dan suvenir, tetapi juga destinasi wisata budaya dan edukasi kebanggaan Kota Malang.',
      imageAsset: 'assets/images/history_kini.jpg',
      keyMilestones: [
        'Peresmian Kampung Wisata Keramik Dinoyo pada tahun 2010',
        'Paket wisata edukasi (Edu-Tour) membentuk dan melukis keramik',
        'Integrasi portofolio digital & direktori online untuk pengunjung'
      ],
    ),
  ];

  @override
  List<HistoryEraModel> getHistoryTimeline() => List.unmodifiable(_timelineData);
}
