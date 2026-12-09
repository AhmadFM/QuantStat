class BankInfo {
  final String ticker;
  final String shortName;
  final String companyName;
  final String category;
  final bool isBenchmark;

  const BankInfo({
    required this.ticker,
    required this.shortName,
    required this.companyName,
    required this.category,
    required this.isBenchmark,
  });

  factory BankInfo.fromJson(Map<String, dynamic> json) {
    return BankInfo(
      ticker: json['ticker'] as String,
      shortName: json['short_name'] as String,
      companyName: json['company_name'] as String,
      category: json['category'] as String,
      isBenchmark: json['is_benchmark'] as bool,
    );
  }
}

class BankListResponse {
  final int totalBanks;
  final int totalBenchmarks;
  final double riskFreeRate;
  final List<BankInfo> assets;

  const BankListResponse({
    required this.totalBanks,
    required this.totalBenchmarks,
    required this.riskFreeRate,
    required this.assets,
  });

  factory BankListResponse.fromJson(Map<String, dynamic> json) {
    return BankListResponse(
      totalBanks: (json['total_banks'] as num).toInt(),
      totalBenchmarks: (json['total_benchmarks'] as num).toInt(),
      riskFreeRate: (json['risk_free_rate'] as num).toDouble(),
      assets: (json['assets'] as List).map((e) => BankInfo.fromJson(e)).toList(),
    );
  }

  /// Fallback katalog lokal bila server sedang cold start / offline saat pertama kali dibuka.
  static const List<BankInfo> defaultAssets = [
    BankInfo(ticker: 'BBCA.JK', shortName: 'Bank BCA', companyName: 'PT Bank Central Asia Tbk', category: 'Swasta Nasional', isBenchmark: false),
    BankInfo(ticker: 'BBRI.JK', shortName: 'Bank BRI', companyName: 'PT Bank Rakyat Indonesia (Persero) Tbk', category: 'BUMN / Afiliasi', isBenchmark: false),
    BankInfo(ticker: 'BMRI.JK', shortName: 'Bank Mandiri', companyName: 'PT Bank Mandiri (Persero) Tbk', category: 'BUMN / Afiliasi', isBenchmark: false),
    BankInfo(ticker: 'BBNI.JK', shortName: 'Bank BNI', companyName: 'PT Bank Negara Indonesia (Persero) Tbk', category: 'BUMN / Afiliasi', isBenchmark: false),
    BankInfo(ticker: 'BBTN.JK', shortName: 'Bank BTN', companyName: 'PT Bank Tabungan Negara (Persero) Tbk', category: 'BUMN / Afiliasi', isBenchmark: false),
    BankInfo(ticker: 'AGRO.JK', shortName: 'Bank Raya', companyName: 'PT Bank Raya Indonesia Tbk', category: 'BUMN / Afiliasi', isBenchmark: false),
    BankInfo(ticker: 'BNGA.JK', shortName: 'CIMB Niaga', companyName: 'PT Bank CIMB Niaga Tbk', category: 'Swasta Nasional', isBenchmark: false),
    BankInfo(ticker: 'NISP.JK', shortName: 'OCBC Indonesia', companyName: 'PT Bank OCBC NISP Tbk', category: 'Swasta Nasional', isBenchmark: false),
    BankInfo(ticker: 'BDMN.JK', shortName: 'Bank Danamon', companyName: 'PT Bank Danamon Indonesia Tbk', category: 'Swasta Nasional', isBenchmark: false),
    BankInfo(ticker: 'PNBN.JK', shortName: 'Panin Bank', companyName: 'PT Bank Pan Indonesia Tbk', category: 'Swasta Nasional', isBenchmark: false),
    BankInfo(ticker: 'MEGA.JK', shortName: 'Bank Mega', companyName: 'PT Bank Mega Tbk', category: 'Swasta Nasional', isBenchmark: false),
    BankInfo(ticker: 'BNLI.JK', shortName: 'PermataBank', companyName: 'PT Bank Permata Tbk', category: 'Swasta Nasional', isBenchmark: false),
    BankInfo(ticker: 'BNII.JK', shortName: 'Maybank Indonesia', companyName: 'PT Bank Maybank Indonesia Tbk', category: 'Swasta Nasional', isBenchmark: false),
    BankInfo(ticker: 'BBKP.JK', shortName: 'KB Bank', companyName: 'PT Bank KB Indonesia Tbk', category: 'Swasta Nasional', isBenchmark: false),
    BankInfo(ticker: 'BTPN.JK', shortName: 'SMBC Indonesia (BTPN)', companyName: 'PT Bank SMBC Indonesia Tbk', category: 'Swasta Nasional', isBenchmark: false),
    BankInfo(ticker: 'BSIM.JK', shortName: 'Bank Sinarmas', companyName: 'PT Bank Sinarmas Tbk', category: 'Swasta Nasional', isBenchmark: false),
    BankInfo(ticker: 'MAYA.JK', shortName: 'Bank Mayapada', companyName: 'PT Bank Mayapada Internasional Tbk', category: 'Swasta Nasional', isBenchmark: false),
    BankInfo(ticker: 'BRIS.JK', shortName: 'BSI (Bank Syariah Indonesia)', companyName: 'PT Bank Syariah Indonesia Tbk', category: 'Syariah', isBenchmark: false),
    BankInfo(ticker: 'BTPS.JK', shortName: 'BTPN Syariah', companyName: 'PT Bank BTPN Syariah Tbk', category: 'Syariah', isBenchmark: false),
    BankInfo(ticker: 'PNBS.JK', shortName: 'Panin Dubai Syariah', companyName: 'PT Bank Panin Dubai Syariah Tbk', category: 'Syariah', isBenchmark: false),
    BankInfo(ticker: 'BANK.JK', shortName: 'Bank Aladin Syariah', companyName: 'PT Bank Aladin Syariah Tbk', category: 'Syariah', isBenchmark: false),
    BankInfo(ticker: 'BJBR.JK', shortName: 'Bank BJB', companyName: 'PT Bank Pembangunan Daerah Jawa Barat dan Banten Tbk', category: 'BPD (Daerah)', isBenchmark: false),
    BankInfo(ticker: 'BJTM.JK', shortName: 'Bank Jatim', companyName: 'PT Bank Pembangunan Daerah Jawa Timur Tbk', category: 'BPD (Daerah)', isBenchmark: false),
    BankInfo(ticker: 'BEKS.JK', shortName: 'Bank Banten', companyName: 'PT Bank Pembangunan Daerah Banten (Perseroda) Tbk', category: 'BPD (Daerah)', isBenchmark: false),
    BankInfo(ticker: 'ARTO.JK', shortName: 'Bank Jago', companyName: 'PT Bank Jago Tbk', category: 'Bank Digital', isBenchmark: false),
    BankInfo(ticker: 'BBYB.JK', shortName: 'Bank Neo Commerce (BNC)', companyName: 'PT Bank Neo Commerce Tbk', category: 'Bank Digital', isBenchmark: false),
    BankInfo(ticker: 'BBHI.JK', shortName: 'Allo Bank', companyName: 'PT Allo Bank Indonesia Tbk', category: 'Bank Digital', isBenchmark: false),
    BankInfo(ticker: 'AMAR.JK', shortName: 'Amar Bank', companyName: 'PT Bank Amar Indonesia Tbk', category: 'Bank Digital', isBenchmark: false),
    BankInfo(ticker: 'BABP.JK', shortName: 'MNC Bank', companyName: 'PT Bank MNC Internasional Tbk', category: 'Bank Digital', isBenchmark: false),
    BankInfo(ticker: '^JKSE', shortName: 'IHSG', companyName: 'Indeks Harga Saham Gabungan (BEI)', category: 'Pembanding Pasar', isBenchmark: true),
    BankInfo(ticker: '^JKLQ45', shortName: 'Indeks LQ45', companyName: 'Indeks 45 Saham Paling Likuid BEI', category: 'Pembanding Pasar', isBenchmark: true),
    BankInfo(ticker: '^JKII', shortName: 'Jakarta Islamic Index (JII)', companyName: 'Indeks Saham Syariah Utama BEI', category: 'Pembanding Pasar', isBenchmark: true),
  ];
}
