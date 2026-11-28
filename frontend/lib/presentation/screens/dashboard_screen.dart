import 'package:material_ui/material_ui.dart';
import '../../core/network/dio_client.dart';
import '../../data/models/profiler_model.dart';
import '../../data/models/risk_model.dart';
import '../../data/repositories/quant_repository.dart';
import '../widgets/profiler_view.dart';
import '../widgets/risk_view.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static final RegExp _tickerRegex = RegExp(r'^[A-Za-z0-9.\-^]{1,12}$');

  final _repository = QuantRepository(DioClient());
  final List<String> _periods = ['1mo', '3mo', '6mo', '1y', '2y', '3y', '5y', 'max'];

  // --- State Modul 1: Statistical Profiler ---
  final _profTickerCtrl = TextEditingController(text: 'BBCA.JK');
  String _profPeriod = '1y';
  bool _profLoading = false;
  String? _profError;
  ProfilerResponse? _profilerData;

  // --- State Modul 2: Risk & Monte Carlo ---
  final _riskTickerCtrl = TextEditingController(text: 'BBCA.JK');
  final _amountCtrl = TextEditingController(text: '10000000');
  final _daysCtrl = TextEditingController(text: '30');
  final _iterCtrl = TextEditingController(text: '1000');
  String _riskPeriod = '1y';
  double _confidenceLevel = 0.95;
  bool _riskLoading = false;
  String? _riskError;
  RiskSimulationResponse? _riskData;

  String? _validateTicker(String rawTicker) {
    final ticker = rawTicker.trim();
    if (ticker.isEmpty) {
      return 'Ticker tidak boleh kosong.';
    }
    if (!_tickerRegex.hasMatch(ticker)) {
      return 'Format ticker tidak valid (maks 12 karakter: huruf, angka, ., -, ^).';
    }
    return null;
  }

  Future<void> _runProfiler() async {
    final ticker = _profTickerCtrl.text.trim().toUpperCase();
    final tickerErr = _validateTicker(ticker);
    if (tickerErr != null) {
      setState(() => _profError = tickerErr);
      return;
    }

    setState(() {
      _profLoading = true;
      _profError = null;
    });

    try {
      final res = await _repository.fetchProfiler(
        ticker: ticker,
        period: _profPeriod,
      );
      if (!mounted) return;
      setState(() => _profilerData = res);
    } catch (e) {
      if (!mounted) return;
      setState(() => _profError = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _profLoading = false);
      }
    }
  }

  Future<void> _runRiskSimulation() async {
    final ticker = _riskTickerCtrl.text.trim().toUpperCase();
    final tickerErr = _validateTicker(ticker);
    if (tickerErr != null) {
      setState(() => _riskError = tickerErr);
      return;
    }

    final amount = double.tryParse(_amountCtrl.text.trim());
    if (amount == null || amount <= 0 || amount > 1000000000000) {
      setState(() => _riskError = 'Modal investasi harus berupa angka > 0 dan maksimal 1 triliun.');
      return;
    }

    final days = int.tryParse(_daysCtrl.text.trim());
    if (days == null || days < 5 || days > 252) {
      setState(() => _riskError = 'Hari proyeksi harus antara 5 sampai 252 hari.');
      return;
    }

    final iterations = int.tryParse(_iterCtrl.text.trim());
    if (iterations == null || iterations < 100 || iterations > 2000) {
      setState(() => _riskError = 'Jumlah iterasi Monte Carlo harus antara 100 sampai 2000.');
      return;
    }

    setState(() {
      _riskLoading = true;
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

  @override
  void dispose() {
    _profTickerCtrl.dispose();
    _riskTickerCtrl.dispose();
    _amountCtrl.dispose();
    _daysCtrl.dispose();
    _iterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('QuantStat — Statistical & Risk Engine'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.bar_chart), text: 'Modul 1: Statistical Profiler'),
              Tab(icon: Icon(Icons.show_chart), text: 'Modul 2: Risk & Monte Carlo'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: STATISTICAL PROFILER
            Column(
              children: [
                _buildInputPanel(
                  context,
                  children: [
                    SizedBox(
                      width: 180,
                      child: TextField(
                        controller: _profTickerCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          labelText: 'Ticker Aset',
                          hintText: 'BBCA.JK / BTC-USD',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 120,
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
                      label: Text(_profLoading ? 'Memuat...' : 'Hitung Profil'),
                    ),
                  ],
                ),
                if (_profLoading) const LinearProgressIndicator(),
                if (_profError != null) _buildErrorBanner(_profError!),
                Expanded(
                  child: _profilerData == null
                      ? const Center(child: Text('Isi Ticker & Periode, lalu klik Hitung Profil.'))
                      : ProfilerView(data: _profilerData!),
                ),
              ],
            ),

            // TAB 2: RISK & MONTE CARLO
            Column(
              children: [
                _buildInputPanel(
                  context,
                  children: [
                    SizedBox(
                      width: 150,
                      child: TextField(
                        controller: _riskTickerCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          labelText: 'Ticker Aset',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 110,
                      child: DropdownButtonFormField<String>(
                        initialValue: _riskPeriod,
                        decoration: const InputDecoration(
                          labelText: 'Data Historis',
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
                      width: 160,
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
                      width: 130,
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
                      width: 120,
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
                      width: 140,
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
                if (_riskLoading) const LinearProgressIndicator(),
                if (_riskError != null) _buildErrorBanner(_riskError!),
                Expanded(
                  child: _riskData == null
                      ? const Center(child: Text('Atur parameter risiko, lalu klik Jalankan Simulasi.'))
                      : RiskView(data: _riskData!),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputPanel(BuildContext context, {required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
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
