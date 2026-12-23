import 'package:flutter/foundation.dart';

enum TickDirection { up, down, flat }


@immutable
class StockInfo {
  const StockInfo({
    required this.symbol,
    required this.companyName,
    required this.sector,
    required this.exchange,
    required this.basePricePaise,
    required this.badgeColorHex,
  });

  final String symbol;
  final String companyName;
  final String sector;
  final String exchange;
  final int basePricePaise;
  final int badgeColorHex;

  String get initials => symbol.length >= 2 ? symbol.substring(0, 2) : symbol;
}


@immutable
class StockQuote {
  const StockQuote({
    required this.info,
    required this.ltpPaise,
    required this.previousClosePaise,
    required this.dayHighPaise,
    required this.dayLowPaise,
    required this.lastDirection,
    required this.tickSequence,
    required this.updatedAt,
  });

  final StockInfo info;
  final int ltpPaise;
  final int previousClosePaise;
  final int dayHighPaise;
  final int dayLowPaise;
  final TickDirection lastDirection;
  final int tickSequence;
  final DateTime updatedAt;

  String get symbol => info.symbol;


  int get changePaise => ltpPaise - previousClosePaise;

  bool get isPositive => changePaise >= 0;

  StockQuote copyWith({
    int? ltpPaise,
    int? dayHighPaise,
    int? dayLowPaise,
    TickDirection? lastDirection,
    int? tickSequence,
    DateTime? updatedAt,
  }) {
    return StockQuote(
      info: info,
      ltpPaise: ltpPaise ?? this.ltpPaise,
      previousClosePaise: previousClosePaise,
      dayHighPaise: dayHighPaise ?? this.dayHighPaise,
      dayLowPaise: dayLowPaise ?? this.dayLowPaise,
      lastDirection: lastDirection ?? this.lastDirection,
      tickSequence: tickSequence ?? this.tickSequence,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}


class StockCatalog {
  StockCatalog._();

  static const List<StockInfo> all = [
    StockInfo(
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries Ltd.',
      sector: 'Energy',
      exchange: 'NSE',
      basePricePaise: 128450, // ₹1,284.50
      badgeColorHex: 0xFF047857,
    ),
    StockInfo(
      symbol: 'TCS',
      companyName: 'Tata Consultancy Services',
      sector: 'IT Services',
      exchange: 'NSE',
      basePricePaise: 412680, // ₹4,126.80
      badgeColorHex: 0xFF0F766E,
    ),
    StockInfo(
      symbol: 'INFY',
      companyName: 'Infosys Limited',
      sector: 'IT Services',
      exchange: 'NSE',
      basePricePaise: 189235, // ₹1,892.35
      badgeColorHex: 0xFF0369A1,
    ),
    StockInfo(
      symbol: 'HDFCBANK',
      companyName: 'HDFC Bank Limited',
      sector: 'Banking',
      exchange: 'NSE',
      basePricePaise: 174520, // ₹1,745.20
      badgeColorHex: 0xFF1D4ED8,
    ),
    StockInfo(
      symbol: 'ICICIBANK',
      companyName: 'ICICI Bank Limited',
      sector: 'Banking',
      exchange: 'NSE',
      basePricePaise: 129860, // ₹1,298.60
      badgeColorHex: 0xFFB45309,
    ),
    StockInfo(
      symbol: 'SBIN',
      companyName: 'State Bank of India',
      sector: 'PSU Bank',
      exchange: 'NSE',
      basePricePaise: 83490, // ₹834.90
      badgeColorHex: 0xFF1E40AF,
    ),
    StockInfo(
      symbol: 'ITC',
      companyName: 'ITC Limited',
      sector: 'FMCG',
      exchange: 'NSE',
      basePricePaise: 47245, // ₹472.45
      badgeColorHex: 0xFF15803D,
    ),
    StockInfo(
      symbol: 'LT',
      companyName: 'Larsen & Toubro Ltd.',
      sector: 'Infra',
      exchange: 'NSE',
      basePricePaise: 364810, // ₹3,648.10
      badgeColorHex: 0xFF4338CA,
    ),
    StockInfo(
      symbol: 'BHARTIARTL',
      companyName: 'Bharti Airtel Limited',
      sector: 'Telecom',
      exchange: 'NSE',
      basePricePaise: 162475, // ₹1,624.75
      badgeColorHex: 0xFFBE123C,
    ),
    StockInfo(
      symbol: 'AXISBANK',
      companyName: 'Axis Bank Limited',
      sector: 'Banking',
      exchange: 'NSE',
      basePricePaise: 118630, // ₹1,186.30
      badgeColorHex: 0xFF9D174D,
    ),
  ];

  static final Map<String, StockInfo> bySymbol = {
    for (final stock in all) stock.symbol: stock,
  };

  static List<String> get symbols => all.map((s) => s.symbol).toList();

  static StockInfo? find(String symbol) => bySymbol[symbol];
}
