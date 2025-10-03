import 'dart:convert';
import 'package:http/http.dart' as http;

class CoinGeckoService {
  static const _baseUrl = "https://api.coingecko.com/api/v3";

  Future<List<Map<String, dynamic>>> getCoinsList() async {
    final url = Uri.parse("$_baseUrl/coins/list");
    final res = await http.get(url);

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => {
        "id": e["id"],
        "symbol": e["symbol"],
        "name": e["name"],
      }).toList();
    } else {
      throw Exception("Failed to fetch coins list");
    }
  }

  Future<Map<String, double>> getPrices(List<String> coinIds) async {
  if (coinIds.isEmpty) return {};

  final ids = coinIds.join(",");
  final url = Uri.parse("https://api.coingecko.com/api/v3/simple/price?ids=$ids&vs_currencies=usd");

  final res = await http.get(url);

  if (res.statusCode == 200) {
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    // Safely convert price, default to 0 if null
    return data.map((key, value) {
      final usdPrice = (value?["usd"] ?? 0);
      return MapEntry(key, usdPrice is num ? usdPrice.toDouble() : 0.0);
    });
  } else {
    print("Failed to fetch prices: ${res.statusCode}");
    return {}; // return empty map instead of throwing
  }
}


}
