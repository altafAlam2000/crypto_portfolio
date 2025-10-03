import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../models/asset.dart';

class PortfolioController extends GetxController {
  var portfolio = <Asset>[].obs;
  var allCoins = <Map<String, dynamic>>[].obs; 
  var filteredCoins = <Map<String, dynamic>>[].obs;

  var isLoading = false.obs;
  var isPriceLoading = false.obs;
  var prices = <String, double>{}.obs; // {coinId: price}
  var errorMessage = "".obs;

  @override
  void onInit() {
    super.onInit();
    loadPortfolio();
    fetchAllCoins();
  }

  /// Load all coins from CoinGecko
  Future<void> fetchAllCoins() async {
    try {
      isLoading.value = true;
      final url = Uri.parse("https://api.coingecko.com/api/v3/coins/list");
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        allCoins.value = data.map((e) => {
          "id": e["id"],
          "symbol": e["symbol"],
          "name": e["name"],
        }).toList();
      } else {
        errorMessage.value = "Failed to load coin list";
      }
    } catch (e) {
      errorMessage.value = "Error fetching coins: $e";
    } finally {
      isLoading.value = false;
    }
  }

  /// Save portfolio locally
  Future<void> savePortfolio() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = portfolio.map((a) => a.toJson()).toList();
    await prefs.setString("portfolio", jsonEncode(jsonList));
  }

  /// Load portfolio from storage
  Future<void> loadPortfolio() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString("portfolio");
    if (data != null) {
      final list = jsonDecode(data) as List;
      portfolio.value = list.map((e) => Asset.fromJson(e)).toList();
    }
    await fetchPrices();
  }

  /// Add asset (updates quantity if exists)
  Future<void> addAsset(Asset asset) async {
    final index = portfolio.indexWhere((a) => a.id == asset.id);
    if (index >= 0) {
      portfolio[index].quantity += asset.quantity;
      portfolio.refresh(); // Important to update RxList
    } else {
      portfolio.add(asset);
    }
    await savePortfolio();
    await fetchPrices();
  }

  /// Remove asset
  Future<void> removeAsset(String id) async {
    portfolio.removeWhere((a) => a.id == id);
    await savePortfolio();
    await fetchPrices();
  }

  /// Filter coin search
  void filterCoins(String query) {
    if (query.isEmpty) {
      filteredCoins.clear();
      return;
    }
    final q = query.toLowerCase();
    filteredCoins.value = allCoins
        .where((coin) =>
            coin["name"].toLowerCase().contains(q) ||
            coin["symbol"].toLowerCase().contains(q))
        .take(20)
        .toList();
  }

  /// Clear filtered coins
  void clearFilteredCoins() {
    filteredCoins.clear();
  }

  /// Fetch prices for portfolio coins
  Future<void> fetchPrices() async {
    if (portfolio.isEmpty) return;
    try {
      isPriceLoading.value = true;
      errorMessage.value = "";

      final ids = portfolio.map((a) => a.id).join(",");
      final url = Uri.parse(
          "https://api.coingecko.com/api/v3/simple/price?ids=$ids&vs_currencies=usd");

      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        prices.value = data.map(
          (key, value) => MapEntry(key, (value["usd"] as num?)?.toDouble() ?? 0),
        );
      } else {
        errorMessage.value = "Failed to fetch prices";
      }
    } catch (e) {
      errorMessage.value = "Error: $e";
    } finally {
      isPriceLoading.value = false;
    }
  }

  /// Total portfolio value
  double get totalValue {
    double total = 0;
    for (final asset in portfolio) {
      final price = prices[asset.id] ?? 0;
      total += asset.quantity * price;
    }
    return total;
  }
}
