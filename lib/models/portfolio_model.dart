import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/coingecko_service.dart';

class Asset {
  final String id;
  final String name;
  final String symbol;
  double quantity;
  double? priceUsd;

  Asset({
    required this.id,
    required this.name,
    required this.symbol,
    required this.quantity,
    this.priceUsd,
  });

  double get totalValue => (priceUsd ?? 0) * quantity;

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "symbol": symbol,
        "quantity": quantity,
      };

  static Asset fromJson(Map<String, dynamic> json) => Asset(
        id: json["id"],
        name: json["name"],
        symbol: json["symbol"],
        quantity: (json["quantity"] as num).toDouble(),
      );
}

class PortfolioModel extends ChangeNotifier {
  final List<Asset> _assets = [];
  bool loading = false;
  final CoinGeckoService _service = CoinGeckoService();

  List<Asset> get assets => _assets;
  double get totalValue => _assets.fold(0, (sum, a) => sum + a.totalValue);

  PortfolioModel() {
    loadPortfolio();
  }

  Future<void> loadPortfolio() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString("portfolio") ?? "[]";
    final list = jsonDecode(raw) as List;
    _assets.clear();
    _assets.addAll(list.map((e) => Asset.fromJson(e)));
    await refreshPrices();
  }

  Future<void> savePortfolio() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("portfolio", jsonEncode(_assets.map((a) => a.toJson()).toList()));
  }

  Future<void> addAsset(Asset asset) async {
    final existing = _assets.indexWhere((a) => a.id == asset.id);
    if (existing != -1) {
      _assets[existing].quantity += asset.quantity;
    } else {
      _assets.add(asset);
    }
    await savePortfolio();
    await refreshPrices();
    notifyListeners();
  }

  Future<void> refreshPrices() async {
    if (_assets.isEmpty) return;
    loading = true;
    notifyListeners();
    try {
      final prices = await _service.getPrices(_assets.map((a) => a.id).toList());
      for (final asset in _assets) {
        asset.priceUsd = prices[asset.id];
      }
    } catch (e) {
      print("Error fetching prices: $e");
    }
    loading = false;
    notifyListeners();
  }
}
