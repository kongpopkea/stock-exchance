// lib/screens/add_edit_stock_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ใช้ relative import ให้ตรงโปรเจกต์จริง (และไม่มีขีดล่างซ้อน)
import '../providers/stock__provider.dart';
import '../models/stock_item.dart';

class AddEditStockScreen extends StatefulWidget {
  static const String routeName = '/add-edit-stock';

  const AddEditStockScreen({super.key});
  

  @override
  State<AddEditStockScreen> createState() => _AddEditStockScreenState();
}

class _AddEditStockScreenState extends State<AddEditStockScreen> {
  final _formKey = GlobalKey<FormState>();

  // map ช่องเดิม: Title -> symbol, Content -> lastPrice
  final TextEditingController _symbolCtrl = TextEditingController();
  final TextEditingController _priceCtrl = TextEditingController();

  // ค่า default ที่เหลือของหุ้น
  String _companyName = 'Unknown Company';
  String _market = 'SET';
  String _sector = 'General';
  String? _note;
  double _changePercent = 0.0;
  int _volume = 0;

  StockItem? _editing;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is StockItem && _editing == null) {
      _editing = arg;
      _symbolCtrl.text = arg.symbol;
      _priceCtrl.text = arg.lastPrice.toString();
      _companyName = arg.companyName;
      _market = arg.market;
      _sector = arg.sector;
      _note = arg.note;
      _changePercent = arg.changePercent;
      _volume = arg.volume;
    }
  }

  @override
  void dispose() {
    _symbolCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final symbol = _symbolCtrl.text.trim().toUpperCase();
    final price = double.parse(_priceCtrl.text.trim());

    final item = StockItem(
      id: _editing?.id,
      symbol: symbol,
      companyName: _companyName,
      market: _market,
      sector: _sector,
      lastPrice: price,
      changePercent: _changePercent,
      volume: _volume,
      updatedAt: DateTime.now(),
      note: _note,
    );

    final prov = context.read<StockProvider>();
    if (_editing == null) {
      await prov.insert(item);
    } else {
      await prov.update(item);
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing == null ? 'เพิ่มหุ้น' : 'แก้ไขหุ้น'),
        actions: [
          if (_editing != null)
            IconButton(
              tooltip: 'ลบรายการนี้',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                await context.read<StockProvider>().delete(_editing!.id!);
                if (mounted) Navigator.of(context).pop();
              },
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Title -> symbol
              TextFormField(
                controller: _symbolCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'สัญลักษณ์หุ้น (เช่น PTT)',
                  prefixIcon: Icon(Icons.tag),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'กรอกสัญลักษณ์หุ้น' : null,
              ),
              const SizedBox(height: 12),
              // Content -> lastPrice
              TextFormField(
                controller: _priceCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'ราคา (lastPrice)',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: (v) {
                  final x = double.tryParse(v ?? '');
                  return (x == null || x < 0) ? 'กรอกราคาให้ถูกต้อง' : null;
                },
              ),
              const SizedBox(height: 16),

              // ปุ่มลัดปรับ %
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.exposure_plus_1),
                    label: const Text('+1%'),
                    onPressed: () => setState(() => _changePercent += 1),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.exposure_minus_1),
                    label: const Text('-1%'),
                    onPressed: () => setState(() => _changePercent -= 1),
                  ),
                  OutlinedButton(
                    child: const Text('Reset %'),
                    onPressed: () => setState(() => _changePercent = 0.0),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text('Change: ${_changePercent.toStringAsFixed(2)}%'),

              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: const Text('บันทึก'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StockSectorChartScreen {
  const StockSectorChartScreen();
}
