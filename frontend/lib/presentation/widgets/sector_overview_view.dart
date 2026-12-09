import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/sector_model.dart';

enum _SectorSortBy { sharpeDesc, returnDesc, volAsc, varAsc, dailyDesc }

class SectorOverviewView extends StatefulWidget {
  final SectorOverviewResponse? data;
  final bool loading;
  final bool isFromLocalCache;
  final String? error;
  final String period;
  final ValueChanged<String> onPeriodChanged;
  final VoidCallback onRefresh;
  final ValueChanged<String> onSelectBank;

  const SectorOverviewView({
    super.key,
    required this.data,
    required this.loading,
    required this.isFromLocalCache,
    required this.error,
    required this.period,
    required this.onPeriodChanged,
    required this.onRefresh,
    required this.onSelectBank,
  });

  @override
  State<SectorOverviewView> createState() => _SectorOverviewViewState();
}

class _SectorOverviewViewState extends State<SectorOverviewView> {
  String _categoryFilter = 'Semua';
  _SectorSortBy _sortBy = _SectorSortBy.sharpeDesc;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<String> _extractCategories(List<SectorBankSummary> items) {
    final cats = <String>{'Semua'};
    for (final item in items) {
      cats.add(item.category);
    }
    return cats.toList();
  }

  List<SectorBankSummary> _filterAndSort(List<SectorBankSummary> items) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = items.where((item) {
      final catOk = _categoryFilter == 'Semua' || item.category == _categoryFilter;
      if (!catOk) return false;
      if (q.isEmpty) return true;
      return item.shortName.toLowerCase().contains(q) ||
          item.companyName.toLowerCase().contains(q) ||
          item.ticker.toLowerCase().contains(q);
    }).toList();

    filtered.sort((a, b) {
      switch (_sortBy) {
        case _SectorSortBy.sharpeDesc:
          return b.sharpeRatio.compareTo(a.sharpeRatio);
        case _SectorSortBy.returnDesc:
          return b.annualizedReturn.compareTo(a.annualizedReturn);
        case _SectorSortBy.volAsc:
          return a.annualizedVolatility.compareTo(b.annualizedVolatility);
        case _SectorSortBy.varAsc:
          return a.historicalVar95Pct.compareTo(b.historicalVar95Pct);
        case _SectorSortBy.dailyDesc:
          return b.dailyChangePct.compareTo(a.dailyChangePct);
      }
    });
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final priceFmt = NumberFormat('#,##0', 'id_ID');
    final data = widget.data;

    return Column(
      children: [
        // Bar kontrol periode, pencarian, urutkan, & refresh
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 210,
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Cari bank / ticker...',
                    prefixIcon: Icon(Icons.search, size: 18),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(
                width: 110,
                child: DropdownButtonFormField<String>(
                  initialValue: widget.period,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Periode',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: const ['3mo', '6mo', '1y', '2y', '3y', '5y']
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) widget.onPeriodChanged(val);
                  },
                ),
              ),
              SizedBox(
                width: 215,
                child: DropdownButtonFormField<_SectorSortBy>(
                  initialValue: _sortBy,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Urutkan',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: const [
                    DropdownMenuItem(value: _SectorSortBy.sharpeDesc, child: Text('Sharpe Tertinggi', overflow: TextOverflow.ellipsis)),
                    DropdownMenuItem(value: _SectorSortBy.returnDesc, child: Text('Return Tertinggi', overflow: TextOverflow.ellipsis)),
                    DropdownMenuItem(value: _SectorSortBy.volAsc, child: Text('Risiko Terendah', overflow: TextOverflow.ellipsis)),
                    DropdownMenuItem(value: _SectorSortBy.varAsc, child: Text('VaR 95% Terkecil', overflow: TextOverflow.ellipsis)),
                    DropdownMenuItem(value: _SectorSortBy.dailyDesc, child: Text('Perubahan Harian', overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _sortBy = val);
                  },
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: widget.loading ? null : widget.onRefresh,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(widget.loading ? 'Memperbarui...' : 'Refresh'),
              ),
            ],
          ),
        ),

        // Indikator loading HCI dengan keterangan jelas
        if (widget.loading)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.45),
            child: Row(
              children: [
                const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.data != null
                        ? 'Menampilkan data cache lokal sambil memperbarui 29 bank BEI dari server...'
                        : 'Mengunduh data batch 29 bank BEI & 3 indeks pembanding...',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

        if (widget.error != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            color: Colors.red.shade50,
            child: Text(widget.error!, style: TextStyle(color: Colors.red.shade800, fontSize: 12.5)),
          ),

        if (data == null && !widget.loading)
          Expanded(
            child: Center(
              child: FilledButton.icon(
                onPressed: widget.onRefresh,
                icon: const Icon(Icons.download),
                label: const Text('Muat Ringkasan 29 Bank BEI'),
              ),
            ),
          )
        else if (data != null) ...[
          // Status pasar & filter kategori
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${data.marketStatusLabel} • Diperbarui ${data.generatedAt}',
                      style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                    ),
                    if (widget.isFromLocalCache)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Cache Lokal',
                          style: TextStyle(fontSize: 10.5, color: Colors.amber.shade900, fontWeight: FontWeight.w600),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _extractCategories(data.items).map((cat) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(cat, style: const TextStyle(fontSize: 11.5)),
                          selected: _categoryFilter == cat,
                          onSelected: (_) => setState(() => _categoryFilter = cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Builder(
              builder: (ctx) {
                final list = _filterAndSort(data.items);
                if (list.isEmpty) {
                  return const Center(child: Text('Tidak ada emiten yang sesuai filter.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                  itemCount: list.length + 1,
                  itemBuilder: (ctx, idx) {
                    if (idx == list.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          '${data.disclaimer} (BI-Rate acuan: ${(data.riskFreeRate * 100).toStringAsFixed(2)}%)',
                          style: TextStyle(fontSize: 11.5, fontStyle: FontStyle.italic, color: Colors.grey.shade700),
                        ),
                      );
                    }
                    final item = list[idx];
                    final isUp = item.dailyChangePct >= 0;
                    final changeColor = isUp ? Colors.green.shade700 : Colors.red.shade700;
                    final prefix = item.isBenchmark ? '' : 'Rp ';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => widget.onSelectBank(item.ticker),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.shortName,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
                                        ),
                                        Text(
                                          '${item.companyName} • ${item.ticker}',
                                          style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '$prefix${priceFmt.format(item.lastClose)}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
                                      ),
                                      Text(
                                        '${isUp ? '+' : ''}${(item.dailyChangePct * 100).toStringAsFixed(2)}%',
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: changeColor),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 12,
                                runSpacing: 6,
                                children: [
                                  _MiniStat('Kategori', item.category),
                                  _MiniStat('Return/Thn', '${(item.annualizedReturn * 100).toStringAsFixed(1)}%'),
                                  _MiniStat('Volatilitas', '${(item.annualizedVolatility * 100).toStringAsFixed(1)}%'),
                                  _MiniStat('Sharpe', item.sharpeRatio.toStringAsFixed(2)),
                                  _MiniStat('VaR 95%', '${(item.historicalVar95Pct * 100).toStringAsFixed(2)}%'),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
