// lib/screens/add_edit_stock_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/stock_item.dart';

class AddEditStockScreen extends StatefulWidget {
  static const String routeName = '/add-edit-stock'; // << แก้ชื่อ route

  const AddEditStockScreen({super.key});

  @override
  State<AddEditStockScreen> createState() => _AddEditStockScreenState();
}

class _AddEditStockScreenState extends State<AddEditStockScreen> {
  final _formKey = GlobalKey<FormState>();

  // เปลี่ยนจาก title/content เป็นฟิลด์ของหุ้นจริง ๆ
  final _symbolCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _pctCtrl = TextEditingController(text: '0');
  final _volCtrl = TextEditingController(text: '0');
  final _noteCtrl = TextEditingController();

  String _market = 'SET';
  String _sector = 'Energy';

  StockItem? _editing; // ถ้าไม่ null = โหมดแก้ไข

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is StockItem && _editing == null) {
      _editing = arg;
      _symbolCtrl.text = arg.symbol;
      _companyCtrl.text = arg.companyName;
      _market = arg.market;
      _sector = arg.sector;
      _priceCtrl.text = arg.lastPrice.toString();
      _pctCtrl.text = arg.changePercent.toString();
      _volCtrl.text = arg.volume.toString();
      _noteCtrl.text = arg.note ?? '';
    }
  }

  @override
  void dispose() {
    _symbolCtrl.dispose();
    _companyCtrl.dispose();
    _priceCtrl.dispose();
    _pctCtrl.dispose();
    _volCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final item = StockItem(
      id: _editing?.id,
      symbol: _symbolCtrl.text.trim().toUpperCase(),
      companyName: _companyCtrl.text.trim(),
      market: _market,
      sector: _sector,
      lastPrice: double.parse(_priceCtrl.text),
      changePercent: double.parse(_pctCtrl.text),
      volume: int.parse(_volCtrl.text),
      updatedAt: DateTime.now(),
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
    );

    final prov = context.read();
    if (_editing == null) {
      await prov.insert(item); // << ใช้ insert ของ StockProvider
    } else {
      await prov.update(item);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final markets = const ['SET', 'mai'];
    final sectors = const [
      'Energy',
      'Tourism',
      'Finance',
      'ICT',
      'Property',
      'Commerce',
      'Healthcare',
      'Industrial',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing == null ? 'เพิ่มหุ้น' : 'แก้ไขหุ้น'),
        actions: [
          if (_editing != null)
            if (_editing != null)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'ลบรายการนี้',
                onPressed: () async {
                  await context.read().delete(_editing!.id!);
                  if (mounted) Navigator.pop(context);
                },
              ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _symbolCtrl,
                decoration: const InputDecoration(
                  labelText: 'สัญลักษณ์ (เช่น PTT)',
                ),
                textCapitalization: TextCapitalization.characters,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'กรอกสัญลักษณ์' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _companyCtrl,
                decoration: const InputDecoration(labelText: 'ชื่อบริษัท'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'กรอกชื่อบริษัท' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _market,
                      items: markets
                          .map(
                            (m) => DropdownMenuItem(value: m, child: Text(m)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _market = v ?? 'SET'),
                      decoration: const InputDecoration(labelText: 'ตลาด'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _sector,
                      items: sectors
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _sector = v ?? 'Energy'),
                      decoration: const InputDecoration(labelText: 'Sector'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'ราคา'),
                validator: (v) {
                  final x = double.tryParse(v ?? '');
                  return (x == null || x < 0) ? 'กรอกราคาให้ถูกต้อง' : null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pctCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: '% เปลี่ยนแปลง'),
                validator: (v) => double.tryParse(v ?? '') == null
                    ? 'กรอก % ให้ถูกต้อง'
                    : null,
              ),
              // หลัง TextFormField ของ _pctCtrl
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.exposure_plus_1),
                    label: const Text('+1%'),
                    onPressed: () {
                      final v = double.tryParse(_pctCtrl.text) ?? 0;
                      _pctCtrl.text = (v + 1).toStringAsFixed(2);
                    },
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.exposure_minus_1),
                    label: const Text('-1%'),
                    onPressed: () {
                      final v = double.tryParse(_pctCtrl.text) ?? 0;
                      _pctCtrl.text = (v - 1).toStringAsFixed(2);
                    },
                  ),
                  OutlinedButton(
                    child: const Text('Reset %'),
                    onPressed: () => _pctCtrl.text = '0.00',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _volCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Volume'),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  return (n == null || n < 0) ? 'กรอกจำนวนให้ถูกต้อง' : null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'หมายเหตุ (ถ้ามี)',
                ),
                maxLines: 2,
              ),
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
