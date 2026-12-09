import 'package:material_ui/material_ui.dart';

class MethodologyScreen extends StatelessWidget {
  const MethodologyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentang & Metodologi Statistika'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _SectionCard(
            icon: Icons.track_changes_rounded,
            title: '1. Fokus Penelitian & Cakupan Aset',
            body:
                'QuantStat Bank berfokus khusus pada analisis risiko dan statistika 29 saham perbankan '
                'yang tercatat di Bursa Efek Indonesia (BEI) dalam 5 kategori: BUMN/Afiliasi, Swasta Nasional, '
                'Syariah, BPD (Daerah), dan Bank Digital.\n\n'
                'Tersedia 3 indeks pembanding pasar resmi BEI: IHSG (^JKSE), LQ45 (^JKLQ45), dan Jakarta Islamic Index (^JKII) '
                'untuk membandingkan performa dan risiko saham bank terhadap pasar.',
          ),
          SizedBox(height: 12),
          _SectionCard(
            icon: Icons.functions_rounded,
            title: '2. Rumus Statistika yang Digunakan',
            body:
                '• Daily Return: R_t = (P_t - P_{t-1}) / P_{t-1} menggunakan harga Adjusted Close (Rp).\n'
                '• Annualized Return: Mean(R) × 252 hari bursa.\n'
                '• Annualized Volatility: StdDev(R) × √252.\n'
                '• Sharpe Ratio: (Annualized Return - BI-Rate 6,00%) / Annualized Volatility.\n'
                '• Uji Normalitas: Shapiro-Wilk (n ≤ 5.000) atau Jarque-Bera (n > 5.000) pada α = 0,05.\n'
                '• Historical VaR (α): persentil bawah ke-(1 - confidence) dari return historis.\n'
                '• Parametric VaR: -(μ + Z_α × σ) dengan asumsi distribusi normal.\n'
                '• CVaR (Expected Shortfall): rata-rata kerugian pada skenario yang lebih buruk dari VaR.\n'
                '• Monte Carlo (GBM): S_{t+1} = S_t × exp((μ_log - ½σ_log²) + σ_log × Z), hingga 2.000 jalur.',
          ),
          SizedBox(height: 12),
          _SectionCard(
            icon: Icons.insights_rounded,
            title: '3. Panduan Membaca Grafik',
            body:
                '• Histogram + Kurva Normal: Jika puncak batang lebih runcing atau ekor kiri/kanan lebih tebal '
                'dari garis merah, berarti return bersifat fat-tail (tidak normal).\n'
                '• QQ-Plot: Jika titik biru menyimpang jauh dari garis putus-putus merah di ujung kiri/kanan, '
                'terdapat potensi kejadian ekstrem (risiko ekor).\n'
                '• Pita Monte Carlo (P5, P50, P95): P50 adalah median proyeksi, sedangkan area antara P5 (pesimis) '
                'dan P95 (optimis) menggambarkan rentang keyakinan 90% proyeksi harga.',
          ),
          SizedBox(height: 12),
          _SectionCard(
            icon: Icons.schedule_rounded,
            title: '4. Sumber Data & Batasan Near-Realtime',
            body:
                '• Sumber data: Yahoo Finance (yfinance) dengan cache 2 lapis (cache lokal perangkat + cache server '
                '60 detik untuk harga terkini dan 5 menit untuk data historis/ringkasan sektor).\n'
                '• Batasan delay: Data BEI dari Yahoo Finance umumnya tertunda ±10–15 menit dari transaksi bursa, '
                'sehingga disebut Near-Realtime dan selalu disertai stempel waktu WIB.\n'
                '• Status jam bursa BEI dihitung berdasarkan jadwal reguler Senin–Jumat WIB dan belum memetakan hari libur nasional.\n'
                '• Seluruh hasil analisis bersifat edukatif/akademik dan bukan rekomendasi investasi.',
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(body, style: const TextStyle(height: 1.45, fontSize: 13.5)),
          ],
        ),
      ),
    );
  }
}
