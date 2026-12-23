import 'package:flutter/foundation.dart';


@immutable
class WatchlistModel {
  const WatchlistModel({
    required this.id,
    required this.name,
    required this.symbols,
    required this.createdAt,
  });

  final String id;
  final String name;
  final List<String> symbols;
  final DateTime createdAt;

  WatchlistModel copyWith({String? name, List<String>? symbols}) {
    return WatchlistModel(
      id: id,
      name: name ?? this.name,
      symbols: symbols ?? this.symbols,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'symbols': symbols,
    'createdAt': createdAt.toIso8601String(),
  };

  factory WatchlistModel.fromJson(Map<String, dynamic> json) {
    final rawSymbols = json['symbols'];
    return WatchlistModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Watchlist',
      symbols: rawSymbols is List
          ? rawSymbols.whereType<String>().toList()
          : const <String>[],
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
