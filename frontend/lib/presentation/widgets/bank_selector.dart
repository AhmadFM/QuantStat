import 'package:material_ui/material_ui.dart';
import '../../data/models/bank_model.dart';

/// Pemilih saham bank BEI & indeks pembanding dengan pencarian cepat.
/// Menampilkan Nama Bank Populer sebagai judul utama, serta Nama PT & Ticker sebagai sub-judul.
class BankSelector extends StatelessWidget {
  final List<BankInfo> assets;
  final String selectedTicker;
  final ValueChanged<BankInfo> onSelected;
  final String label;

  const BankSelector({
    super.key,
    required this.assets,
    required this.selectedTicker,
    required this.onSelected,
    this.label = 'Pilih Bank / Pembanding',
  });

  BankInfo get _currentAsset {
    return assets.firstWhere(
      (a) => a.ticker == selectedTicker,
      orElse: () => assets.first,
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    final chosen = await showModalBottomSheet<BankInfo>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _BankPickerSheet(
        assets: assets,
        selectedTicker: selectedTicker,
      ),
    );
    if (chosen != null) {
      onSelected(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _currentAsset;
    return InkWell(
      onTap: () => _openPicker(context),
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              current.shortName,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
            ),
            Text(
              '${current.ticker} • ${current.category}',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }
}

class _BankPickerSheet extends StatefulWidget {
  final List<BankInfo> assets;
  final String selectedTicker;

  const _BankPickerSheet({
    required this.assets,
    required this.selectedTicker,
  });

  @override
  State<_BankPickerSheet> createState() => _BankPickerSheetState();
}

class _BankPickerSheetState extends State<_BankPickerSheet> {
  final _searchCtrl = TextEditingController();
  String _selectedCategory = 'Semua';

  List<String> get _categories {
    final cats = <String>{'Semua'};
    for (final a in widget.assets) {
      cats.add(a.category);
    }
    return cats.toList();
  }

  List<BankInfo> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return widget.assets.where((a) {
      final catOk = _selectedCategory == 'Semua' || a.category == _selectedCategory;
      if (!catOk) return false;
      if (q.isEmpty) return true;
      return a.shortName.toLowerCase().contains(q) ||
          a.companyName.toLowerCase().contains(q) ||
          a.ticker.toLowerCase().contains(q);
    }).toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.78,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih Saham Bank BEI / Indeks Pembanding',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Cari nama bank, PT, atau ticker (mis. BCA, Mandiri, BBCA)...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((cat) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(cat, style: const TextStyle(fontSize: 12)),
                          selected: _selectedCategory == cat,
                          onSelected: (_) => setState(() => _selectedCategory = cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('Tidak ada bank yang cocok dengan pencarian.'))
                : ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (ctx, i) {
                      final a = items[i];
                      final isSelected = a.ticker == widget.selectedTicker;
                      return ListTile(
                        dense: true,
                        selected: isSelected,
                        leading: Icon(
                          a.isBenchmark ? Icons.show_chart : Icons.account_balance,
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey.shade600,
                        ),
                        title: Text(
                          a.shortName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text('${a.companyName} • ${a.ticker}'),
                        trailing: Chip(
                          label: Text(a.category, style: const TextStyle(fontSize: 10.5)),
                          visualDensity: VisualDensity.compact,
                        ),
                        onTap: () => Navigator.of(context).pop(a),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
