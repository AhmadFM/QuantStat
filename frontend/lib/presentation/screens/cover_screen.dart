import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_identity.dart';
import '../../core/network/dio_client.dart';
import '../../data/models/bank_model.dart';
import '../../data/repositories/quant_repository.dart';
import 'dashboard_screen.dart';
import 'methodology_screen.dart';

enum _StartupStage {
  loadingCache,
  connectingServer,
  loadingCatalog,
  ready,
  offlineFallback,
}

class CoverScreen extends StatefulWidget {
  final QuantRepository? repository;

  const CoverScreen({super.key, this.repository});

  @override
  State<CoverScreen> createState() => _CoverScreenState();
}

class _CoverScreenState extends State<CoverScreen> {
  late final QuantRepository _repository;
  _StartupStage _stage = _StartupStage.loadingCache;
  String _statusMessage = 'Memuat cache lokal perangkat...';
  double _progress = 0.2;
  List<BankInfo> _assets = BankListResponse.defaultAssets;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? QuantRepository(DioClient());
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    if (!mounted) return;
    setState(() {
      _stage = _StartupStage.loadingCache;
      _progress = 0.25;
      _statusMessage = 'Memuat cache lokal perangkat...';
    });

    final cachedBanks = await _repository.getCachedBanks();
    if (cachedBanks != null && cachedBanks.assets.isNotEmpty && mounted) {
      setState(() => _assets = cachedBanks.assets);
    }

    if (!mounted) return;
    setState(() {
      _stage = _StartupStage.connectingServer;
      _progress = 0.55;
      _statusMessage = 'Menghubungkan ke server QuantStat (membangunkan server jika idle)...';
    });

    final healthy = await _repository.checkHealth();
    if (!mounted) return;

    if (!healthy) {
      setState(() {
        _stage = _StartupStage.offlineFallback;
        _progress = 1.0;
        _statusMessage =
            'Server sedang tidur / belum merespons. Anda tetap dapat masuk dengan katalog lokal (29 bank BEI + 3 indeks) atau coba lagi.';
      });
      return;
    }

    setState(() {
      _stage = _StartupStage.loadingCatalog;
      _progress = 0.85;
      _statusMessage = 'Menyiapkan data pasar 29 bank BEI & 3 indeks pembanding...';
    });

    try {
      final catalog = await _repository.fetchBanks();
      if (!mounted) return;
      setState(() {
        _assets = catalog.assets;
        _stage = _StartupStage.ready;
        _progress = 1.0;
        _statusMessage =
            'Server siap • ${catalog.totalBanks} bank BEI & ${catalog.totalBenchmarks} indeks pembanding tersedia.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _stage = _StartupStage.offlineFallback;
        _progress = 1.0;
        _statusMessage =
            'Server aktif, namun gagal menyinkronkan katalog. Menggunakan katalog lokal sementara.';
      });
    }
  }

  void _openDashboard() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DashboardScreen(
          repository: _repository,
          initialAssets: _assets,
        ),
      ),
    );
  }

  void _openMethodology() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const MethodologyScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isBusy = _stage == _StartupStage.loadingCache ||
        _stage == _StartupStage.connectingServer ||
        _stage == _StartupStage.loadingCatalog;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header / Sampul Utama
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [scheme.primaryContainer, scheme.secondaryContainer],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.account_balance_rounded,
                                color: scheme.onPrimary,
                                size: 32,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppIdentity.appName,
                                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: scheme.onPrimaryContainer,
                                        ),
                                  ),
                                  Text(
                                    AppIdentity.appVersion,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppIdentity.appTagline,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: scheme.onPrimaryContainer,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: const [
                            _InfoPill(icon: Icons.business, label: '29 Bank BEI'),
                            _InfoPill(icon: Icons.compare_arrows, label: '3 Indeks Pembanding'),
                            _InfoPill(icon: Icons.schedule, label: 'Near-Realtime (WIB)'),
                            _InfoPill(icon: Icons.analytics, label: 'VaR • CVaR • Monte Carlo'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Kartu Status & Loading Buffer (HCI: Visibility of System Status)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (isBusy)
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2.2),
                                )
                              else
                                Icon(
                                  _stage == _StartupStage.ready
                                      ? Icons.check_circle_rounded
                                      : Icons.cloud_off_rounded,
                                  color: _stage == _StartupStage.ready
                                      ? Colors.green.shade700
                                      : Colors.orange.shade800,
                                  size: 20,
                                ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  isBusy
                                      ? 'Menyiapkan Aplikasi...'
                                      : (_stage == _StartupStage.ready
                                          ? 'Koneksi Server Siap'
                                          : 'Mode Katalog Lokal'),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                              ),
                              if (!isBusy && _stage != _StartupStage.ready)
                                TextButton.icon(
                                  onPressed: _bootstrap,
                                  icon: const Icon(Icons.refresh, size: 16),
                                  label: const Text('Coba Lagi'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: isBusy ? null : _progress,
                              minHeight: 6,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _statusMessage,
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Kartu Identitas Proyek (Placeholder terpusat di app_identity.dart)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Identitas Proyek Akademik',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 8),
                          _IdentityRow(label: 'Mata Kuliah', value: AppIdentity.courseName),
                          _IdentityRow(label: 'Institusi', value: AppIdentity.institutionName),
                          _IdentityRow(label: 'Dosen Pengampu', value: AppIdentity.lecturerName),
                          _IdentityRow(
                            label: 'Penyusun',
                            value: AppIdentity.teamMembers.join(' • '),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Tombol Aksi Utama
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: _openDashboard,
                        icon: const Icon(Icons.rocket_launch_rounded),
                        label: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                          child: Text('Mulai Analisis', style: TextStyle(fontSize: 15)),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _openMethodology,
                        icon: const Icon(Icons.menu_book_rounded),
                        label: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                          child: Text('Tentang & Metodologi', style: TextStyle(fontSize: 15)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Text(
                    AppIdentity.disclaimerShort,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: scheme.primary),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _IdentityRow extends StatelessWidget {
  final String label;
  final String value;
  const _IdentityRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
            ),
          ),
          const Text(': ', style: TextStyle(fontSize: 12.5)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
