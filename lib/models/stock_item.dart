// lib/models/transaction.dart
enum TransactionType { income, expense }


class StockItem {
  final int? id;
  final String symbol;
  final String companyName;
  final String market;       // SET, mai
  final String sector;       // Energy, Tourism, ...
  final double lastPrice;
  final double changePercent;
  final int volume;
  final DateTime updatedAt;
  final String? note;
  final bool isFavorite;     // << NEW

  StockItem({
    this.id,
    required this.symbol,
    required this.companyName,
    required this.market,
    required this.sector,
    required this.lastPrice,
    required this.changePercent,
    required this.volume,
    required this.updatedAt,
    this.note,
    this.isFavorite = false, // << NEW
  });

  StockItem copyWith({
    int? id,
    String? symbol,
    String? companyName,
    String? market,
    String? sector,
    double? lastPrice,
    double? changePercent,
    int? volume,
    DateTime? updatedAt,
    String? note,
    bool? isFavorite,
  }) {
    return StockItem(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      companyName: companyName ?? this.companyName,
      market: market ?? this.market,
      sector: sector ?? this.sector,
      lastPrice: lastPrice ?? this.lastPrice,
      changePercent: changePercent ?? this.changePercent,
      volume: volume ?? this.volume,
      updatedAt: updatedAt ?? this.updatedAt,
      note: note ?? this.note,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'symbol': symbol,
      'companyName': companyName,
      'market': market,
      'sector': sector,
      'lastPrice': lastPrice,
      'changePercent': changePercent,
      'volume': volume,
      'updatedAt': updatedAt.toIso8601String(),
      'note': note,
      'isFavorite': isFavorite ? 1 : 0, // << NEW
    };
  }

  factory StockItem.fromMap(Map<String, dynamic> map) {
    return StockItem(
      id: map['id'],
      symbol: map['symbol'],
      companyName: map['companyName'],
      market: map['market'],
      sector: map['sector'],
      lastPrice: (map['lastPrice'] as num).toDouble(),
      changePercent: (map['changePercent'] as num).toDouble(),
      volume: map['volume'] as int,
      updatedAt: DateTime.parse(map['updatedAt']),
      note: map['note'],
      isFavorite: (map['isFavorite'] ?? 0) == 1, // << NEW
    );
  }
}

