import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/coingecko_service.dart';

class ListingsController extends GetxController {
  var listings = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  var isMoreLoading = false.obs;
  var currentPage = 1;
  final int limit = 20;
  var hasMore = true.obs;
  var errorMessage = "".obs;

  var prices = <String, double>{}.obs; // coinId -> price
  final CoinGeckoService _service = CoinGeckoService();

  @override
  void onInit() {
    super.onInit();
    fetchListings();
  }

  Future<void> fetchListings({bool loadMore = false}) async {
  if (loadMore) {
    if (!hasMore.value) return;
    isMoreLoading.value = true;
    currentPage++;
  } else {
    isLoading.value = true;
    currentPage = 1;
    hasMore.value = true;
    listings.clear();
  }

  try {
    final url = Uri.parse(
        "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=$limit&page=$currentPage");
    final res = await http.get(url);

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);

      if (data.isEmpty) {
        hasMore.value = false;
      } else {
        listings.addAll(data.map((e) => {
              "id": e["id"] ?? "",
              "symbol": e["symbol"] ?? "",
              "name": e["name"] ?? "",
              "price": (e["current_price"] ?? 0).toDouble(),
            }).toList());
      }
    } else {
      errorMessage.value = "Failed to load listings. Status: ${res.statusCode}";
    }
  } catch (e) {
    errorMessage.value = "Error: $e";
  } finally {
    isLoading.value = false;
    isMoreLoading.value = false;
  }
}


  Future<void> fetchPricesForListings() async {
  try {
    final ids = listings.map((e) => e['id'] as String).toList();
    final fetchedPrices = await CoinGeckoService().getPrices(ids);
    prices.value = fetchedPrices;
  } catch (e) {
    print("Error fetching prices: $e");
    // don't throw, just log the error
  }
}

}
