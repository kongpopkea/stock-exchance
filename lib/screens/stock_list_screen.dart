// สร้างไฟล์ lib/screens/transaction_list_screen.dart
import 'package:expense_tracker_provider/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/stock__provider.dart';
import 'package:expense_tracker_provider/screens/add_edit_stock_screen.dart'
    as addedit;

class StockListScreen extends StatelessWidget {
  static const routeName = '/';
  const StockListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<StockProvider>();
    final items = prov.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Stock Watchlist'),
        actions: [
          IconButton(
            tooltip: 'สรุป Sector (Chart)',
            icon: const Icon(Icons.pie_chart_outline),
            onPressed: () =>
                Navigator.pushNamed(context, '/stock-sector-chart'),
          ),
          IconButton(
            tooltip: 'ส่งออกเป็น CSV',
            icon: const Icon(Icons.ios_share),
            onPressed: () => context.read<StockProvider>().exportCsvAndShare(),
          ),
          IconButton(
            tooltip: 'สลับโหมดแสง/มืด',
            icon: const Icon(Icons.brightness_6),
            onPressed: () => context.read<ThemeProvider>().toggle(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'ค้นหา: symbol / company / sector / market',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) =>
                  context.read<StockProvider>().keyword = v.trim(),
            ),
          ),
          // Filter + Sort Row
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Only favorites'),
                  selected: prov.onlyFavorites,
                  onSelected: (sel) =>
                      context.read<StockProvider>().onlyFavorites = sel,
                ),
                const Spacer(),
                DropdownButton<String>(
                  value: prov.sortKey,
                  items: const [
                    DropdownMenuItem(
                      value: 'symbol',
                      child: Text('Sort: Symbol'),
                    ),
                    DropdownMenuItem(
                      value: 'lastPrice',
                      child: Text('Sort: Price'),
                    ),
                    DropdownMenuItem(
                      value: 'changePercent',
                      child: Text('Sort: %Change'),
                    ),
                    DropdownMenuItem(
                      value: 'updatedAt',
                      child: Text('Sort: Updated'),
                    ),
                  ],
                  onChanged: (v) => context.read<StockProvider>().setSort(
                    key: v ?? 'symbol',
                    asc: prov.sortAsc,
                  ),
                ),
                IconButton(
                  tooltip: 'สลับทิศทางเรียง',
                  icon: Icon(
                    prov.sortAsc ? Icons.arrow_upward : Icons.arrow_downward,
                  ),
                  onPressed: () => context.read<StockProvider>().setSort(
                    key: prov.sortKey,
                    asc: !prov.sortAsc,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 0),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('ยังไม่มีข้อมูลหุ้น'))
                : ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 0),
                    itemBuilder: (ctx, i) {
                      final s = items[i];
                      final price = NumberFormat(
                        '#,##0.00',
                      ).format(s.lastPrice);
                      final vol = NumberFormat('#,##0').format(s.volume);
                      final pct = s.changePercent.toStringAsFixed(2);
                      final color = s.changePercent >= 0
                          ? Colors.green
                          : Colors.red;

                      return ListTile(
                        leading: IconButton(
                          tooltip: s.isFavorite ? 'Unfavorite' : 'Favorite',
                          icon: Icon(
                            s.isFavorite ? Icons.star : Icons.star_border,
                          ),
                          onPressed: () => context
                              .read<StockProvider>()
                              .toggleFavorite(s.id!, !s.isFavorite),
                        ),
                        title: Text(
                          '${s.symbol} • $price  (${pct}%)',
                          style: TextStyle(color: color),
                        ),
                        subtitle: Text(
                          '${s.companyName}  •  ${s.market} / ${s.sector}\n'
                          'Vol: $vol  •  ${DateFormat('yyyy-MM-dd HH:mm').format(s.updatedAt)}',
                        ),
                        isThreeLine: true,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            addedit.AddEditStockScreen.routeName,
                            arguments: s,
                          );
                        },
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () =>
                              context.read<StockProvider>().delete(s.id!),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.pushNamed(context, addedit.AddEditStockScreen.routeName),
        icon: const Icon(Icons.add),
        label: const Text('เพิ่มหุ้น'),
      ),
    );
  }
}
