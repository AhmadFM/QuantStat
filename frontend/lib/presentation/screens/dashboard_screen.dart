import 'package:flutter/material.dart';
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
  final _repository = QuantRepository(DioClient());
  final _tickerController = TextEditingController(text: 'BBCA.JK');
  final _amountController = TextEditingController(text: '10000000');

  String _selectedPeriod = '1y';
  bool _isLoading = false;
  String? _errorMessage;

  ProfilerResponse? _profilerData;
  RiskSimulationResponse? _riskData;

  final List<String> _periods = ['1mo', '3mo', '6mo', '1y', '2y', '5y'];

  Future<void> _runAnalysis() async {
    final ticker = _tickerController.text.trim();
    if (ticker.isEmpty) return;

    final amount = double.tryParse(_amountController.text.trim()) ?? 10000000;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _repository.fetchProfiler(ticker: ticker, period: _selectedPeriod),
        _repository.simulateRisk(
          ticker: ticker,
          period: _selectedPeriod,
          investmentAmount: amount,
        ),
      ]);

      setState(() {
        _profilerData = results[0] as ProfilerResponse;
        _riskData = results[1] as RiskSimulationResponse;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _tickerController.dispose();
    _amountController.dispose();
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
        body: Column(
          children: [
            // Panel Input Parameter
            Container(
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 180,
                    child: TextField(
                      controller: _tickerController,
                      decoration: const InputDecoration(
                        labelText: 'Ticker Saham/Kripto',
                        hintText: 'BBCA.JK / BTC-USD',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  DropdownButtonFormField<String>(
                    value: _selectedPeriod,
                    decoration: const InputDecoration(
                      labelText: 'Periode',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: _periods
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedPeriod = val);
                    },
                  ).withWidth(120),
                  SizedBox(
                    width: 200,
                    child: TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Modal Investasi (Rp)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _isLoading ? null : _runAnalysis,
                    icon: const Icon(Icons.analytics),
                    label: Text(_isLoading ? 'Menghitung...' : 'Analisis'),
                  ),
                ],
              ),
            ),

            // Status Loading / Error / Konten Tab
            if (_isLoading) const LinearProgressIndicator(),
            if (_errorMessage != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                color: Colors.red.shade50,
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Colors.red.shade800, fontWeight: FontWeight.w500),
                ),
              ),

            Expanded(
              child: TabBarView(
                children: [
                  _profilerData == null
                      ? const Center(child: Text('Masukkan ticker lalu klik Analisis untuk melihat profil statistik.'))
                      : ProfilerView(data: _profilerData!),
                  _riskData == null
                      ? const Center(child: Text('Masukkan ticker lalu klik Analisis untuk melihat simulasi VaR & Monte Carlo.'))
                      : RiskView(data: _riskData!),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension _WidgetSize on Widget {
  Widget withWidth(double width) => SizedBox(width: width, child: this);
}