import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/network/dio_client.dart';
import '../../data/models/bank_model.dart';
import '../../data/models/profiler_model.dart';
import '../../data/models/quote_model.dart';
import '../../data/models/risk_model.dart';
import '../../data/models/sector_model.dart';
import '../../data/repositories/quant_repository.dart';
import '../widgets/bank_selector.dart';
import '../widgets/profiler_view.dart';
import '../widgets/risk_view.dart';
import '../widgets/sector_overview_view.dart';
import 'methodology_screen.dart';

class DashboardScreen extends StatefulWidget {
  final QuantRepository? repository;
  final List<BankInfo>? initialAssets;

  const DashboardScreen({
    super.key,
    this.repository,
    this.initialAssets,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late final QuantRepository _repository;
  late final TabController _tabController;
  late List<BankInfo> _assets;

  final List<String> _periods = ['1mo', '3mo', '6mo', '1y', '2y', '3y', '5y', 'max'];

  Timer? _autoRefreshTimer;

  // --- Tab 1: Ringkasan Sektor Perbankan ---
  String _sectorPeriod = '1y';
  bool _sectorLoading = false;
  bool _sectorFromCache = false;
  String? _sectorError;
  SectorOverviewResponse? _sectorData;

  // --- Tab 2: Modul 1 (Statistical Profiler + Near-Realtime Quote) ---
  String _profTicker = 'BBCA.JK';
  String _profPeriod = '1y';
  bool _profLoading = false;
  String _profLoadingLabel = '';
  String? _profError;
  ProfilerResponse? _profilerData;
  LiveQuoteResponse? _liveQuote;
  bool _quoteLoading = false;

  // --- Tab 3: Modul 2 (Risk & Monte Carlo) ---
  String _riskTicker = 'BBCA.JK';
  final _amountCtrl = TextEditingController(text: '10000000');
  final _daysCtrl = TextEditingController(text: '30');
  final _iterCtrl = TextEditingController(text: '1000');
  String _riskPeriod = '1y';
  double _confidenceLevel = 0.95;
  bool _riskLoading = false;
  String _riskLoadingLabel = '';
  String? _riskError;
  RiskSimulationResponse? _riskData;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? QuantRepository(DioClient());
    _assets = widget.initialAssets ?? BankListResponse.defaultAssets;
    _tabController = TabController(length: 3, vsync: this);

    _loadSectorOverview();
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (!mounted) return;
      if (_tabController.index == 1 && _profilerData != null && !_quoteLoading) {
        _refreshQuoteOnly(_profTicker);
      }
    });
  }

  String _nameFor(String ticker) {
    final found = _assets.where((a) => a.ticker == ticker);
    return found.isNotEmpty ? found.first.shortName : ticker;
  }

  Future<void> _loadSectorOverview() async {
    // Lapis 1: tampilkan cache lokal lebih dulu (Stale-While-Revalidate)
    final cached = await _repository.getCachedSectorOverview(_sectorPeriod);
    if (cached != null && mounted && _sectorData == null) {
      setState(() {
        _sectorData = cached;
        _sectorFromCache = true;
      });
    }

    if (!mounted) return;
    setState(() {
      _sectorLoading = true;
      _sectorError = null;
    });

    try {
      final fresh = await _repository.fetchSectorOverview(period: _sectorPeriod);
      if (!mounted) return;
      setState(() {
        _sectorData = fresh;
        _sectorFromCache = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sectorError = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _sectorLoading = false);
      }
    }
  }

  Future<void> _refreshQuoteOnly(String ticker) async {
    setState(() => _quoteLoading = true);
    try {
      final q = await _repository.fetchQuote(ticker);
      if (!mounted) return;
      setState(() => _liveQuote = q);
    } catch (_) {
      // Biarkan quote sebelumnya tetap tampil jika refresh minor gagal
    } finally {
      if (mounted) setState(() => _quoteLoading = false);
    }
  }

  Future<void> _runProfiler() async {
    final ticker = _profTicker;
    final labelName = _nameFor(ticker);

    // Tampilkan cache lokal jika ada agar respons terasa instan
    final cached = await _repository.getCachedProfiler(ticker, _profPeriod);
    if (cached != null && mounted) {
      setState(() => _profilerData = cached);
    }

    if (!mounted) return;
    setState(() {
      _profLoading = true;
      _profLoadingLabel =
          'Mengambil data historis & menghitung uji normalitas $labelName ($ticker)...';
      _profError = null;
      _quoteLoading = true;
    });

    try {
      final profilerFuture = _repository.fetchProfiler(
        ticker: ticker,
        period: _profPeriod,
      );
      final quoteFuture = _repository.fetchQuote(ticker).then<LiveQuoteResponse?>((q) => q).catchError((_) => null);

      final res = await profilerFuture;
      final quote = await quoteFuture;

      if (!mounted) return;
      setState(() {
        _profilerData = res;
        if (quote != null) _liveQuote = quote;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _profError = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _profLoading = false;
          _quoteLoading = false;
        });
      }
    }
  }

  Future<void> _runRiskSimulation() async {
    final amount = double.tryParse(_amountCtrl.text.trim());
    if (amount == null || amount <= 0 || amount > 1000000000000) {
      setState(() => _riskError = 'Modal investasi harus berupa angka > 0 dan maksimal Rp 1 triliun.');
      return;
    }

    final days = int.tryParse(_daysCtrl.text.trim());
    if (days == null || days < 5 || days > 252) {
      setState(() => _riskError = 'Hari proyeksi harus antara 5 sampai 252 hari bursa.');
      return;
    }

    final iterations = int.tryParse(_iterCtrl.text.trim());
    if (iterations == null || iterations < 100 || iterations > 2000) {
      setState(() => _riskError = 'Jumlah iterasi Monte Carlo harus antara 100 sampai 2000.');
      return;
    }

    final ticker = _riskTicker;
    final labelName = _nameFor(ticker);

    setState(() {
      _riskLoading = true;
      _riskLoadingLabel =
          'Menjalankan $iterations simulasi Monte Carlo ($days hari) untuk $labelName ($ticker)...';
      _riskError = null;
    });

    try {
      final res = await _repository.simulateRisk(
        ticker: ticker,
        period: _riskPeriod,
        investmentAmount: amount,
        confidenceLevel: _confidenceLevel,
        daysAhead: days,
        iterations: iterations,
      );
      if (!mounted) return;
      setState(() => _riskData = res);
    } catch (e) {
      if (!mounted) return;
      setState(() => _riskError = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _riskLoading = false);
      }
    }
  }

  void _openBankFromOverview(String ticker) {
    setState(() {
      _profTicker = ticker;
      _riskTicker = ticker;
      _liveQuote = null;
    });
    _tabController.animateTo(1);
    _runProfiler();
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    _tabController.dispose();
    _amountCtrl.dispose();
    _daysCtrl.dispose();
    _iterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QuantStat Bank — Perbankan Indonesia'),
        actions: [
          IconButton(
            tooltip: 'Tentang & Metodologi Statistika',
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MethodologyScreen()),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(icon: Icon(Icons.account_balance), text: 'Ringkasan Sektor Bank'),
            Tab(icon: Icon(Icons.bar_chart), text: 'Modul 1: Profiler Bank'),
            Tab(icon: Icon(Icons.show_chart), text: 'Modul 2: VaR & Monte Carlo'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // TAB 1: RINGKASAN SEKTOR PERBANKAN
          SectorOverviewView(
            data: _sectorData,
            loading: _sectorLoading,
            isFromLocalCache: _sectorFromCache,
            error: _sectorError,
            period: _sectorPeriod,
            onPeriodChanged: (p) {
              setState(() {
                _sectorPeriod = p;
                _sectorData = null;
              });
              _loadSectorOverview();
            },
            onRefresh: _loadSectorOverview,
            onSelectBank: _openBankFromOverview,
          ),

          // TAB 2: STATISTICAL PROFILER
          Column(
            children: [
              _buildInputPanel(
                context,
                children: [
                  SizedBox(
                    width: 260,
                    child: BankSelector(
                      assets: _assets,
                      selectedTicker: _profTicker,
                      onSelected: (asset) {
                        setState(() {
                          _profTicker = asset.ticker;
                          _liveQuote = null;
                        });
                      },
                    ),
                  ),
                  SizedBox(
                    width: 115,
                    child: DropdownButtonFormField<String>(
                      initialValue: _profPeriod,
                      decoration: const InputDecoration(
                        labelText: 'Periode',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: _periods.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _profPeriod = val);
                      },
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _profLoading ? null : _runProfiler,
                    icon: const Icon(Icons.analytics),
                    label: Text(_profLoading ? 'Menghitung...' : 'Hitung Profil'),
                  ),
                ],
              ),
              if (_profLoading) _buildLoadingBanner(context, _profLoadingLabel),
              if (_profError != null) _buildErrorBanner(_profError!),
              Expanded(
                child: _profilerData == null
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Pilih saham bank BEI atau indeks pembanding, lalu klik Hitung Profil untuk melihat statistika & harga near-realtime.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ProfilerView(
                        data: _profilerData!,
                        liveQuote: _liveQuote,
                        quoteLoading: _quoteLoading,
                        onRefreshQuote: () => _refreshQuoteOnly(_profTicker),
                      ),
              ),
            ],
          ),

          // TAB 3: RISK & MONTE CARLO
          Column(
            children: [
              _buildInputPanel(
                context,
                children: [
                  SizedBox(
                    width: 240,
                    child: BankSelector(
                      assets: _assets,
                      selectedTicker: _riskTicker,
                      onSelected: (asset) => setState(() => _riskTicker = asset.ticker),
                    ),
                  ),
                  SizedBox(
                    width: 110,
                    child: DropdownButtonFormField<String>(
                      initialValue: _riskPeriod,
                      decoration: const InputDecoration(
                        labelText: 'Historis',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: _periods.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _riskPeriod = val);
                      },
                    ),
                  ),
                  SizedBox(
                    width: 155,
                    child: TextField(
                      controller: _amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Modal (Rp)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    child: DropdownButtonFormField<double>(
                      initialValue: _confidenceLevel,
                      decoration: const InputDecoration(
                        labelText: 'Confidence',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const [
                        DropdownMenuItem(value: 0.90, child: Text('90%')),
                        DropdownMenuItem(value: 0.95, child: Text('95%')),
                        DropdownMenuItem(value: 0.99, child: Text('99%')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _confidenceLevel = val);
                      },
                    ),
                  ),
                  SizedBox(
                    width: 115,
                    child: TextField(
                      controller: _daysCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Hari Proyeksi',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 135,
                    child: TextField(
                      controller: _iterCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Iterasi (100-2000)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _riskLoading ? null : _runRiskSimulation,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(_riskLoading ? 'Simulasi...' : 'Jalankan Simulasi'),
                  ),
                ],
              ),
              if (_riskLoading) _buildLoadingBanner(context, _riskLoadingLabel),
              if (_riskError != null) _buildErrorBanner(_riskError!),
              Expanded(
                child: _riskData == null
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Pilih saham bank BEI & atur parameter risiko (Rp), lalu klik Jalankan Simulasi.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : RiskView(data: _riskData!),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputPanel(BuildContext context, {required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      ),
    );
  }

  Widget _buildLoadingBanner(BuildContext context, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.45),
      child: Row(
        children: [
          const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: Colors.red.shade50,
      child: Text(
        message,
        style: TextStyle(color: Colors.red.shade800, fontWeight: FontWeight.w500),
      ),
    );
  }
}
