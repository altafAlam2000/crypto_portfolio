import 'package:crypto_portfolio/controllers/listing_controller.dart';
import 'package:crypto_portfolio/screens/portfolio_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ListingsScreen extends StatefulWidget {
  const ListingsScreen({super.key});

  @override
  _ListingsScreenState createState() => _ListingsScreenState();
}

class _ListingsScreenState extends State<ListingsScreen> {
  final ListingsController controller = Get.put(ListingsController());
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !controller.isMoreLoading.value &&
        controller.hasMore.value) {
      controller.fetchListings(loadMore: true);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          "All Coins",
          style: TextStyle(
            color: Colors.deepPurpleAccent,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.refresh,
              color: Colors.deepPurpleAccent,
            ),
            onPressed: () => controller.fetchListings(),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.listings.isEmpty) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.deepPurple));
        }

        if (controller.errorMessage.isNotEmpty) {
          return Center(
            child: Text(
              controller.errorMessage.value,
              style: const TextStyle(color: Colors.redAccent, fontSize: 16),
            ),
          );
        }

        return RefreshIndicator(
          color: Colors.deepPurple,
          onRefresh: () => controller.fetchListings(),
          child: ListView.separated(
            controller: _scrollController,
            itemCount: controller.listings.length + 1,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, color: Colors.grey),
            itemBuilder: (context, index) {
              if (index < controller.listings.length) {
                final item = controller.listings[index];
                final price = item['price'] ?? 0;
                final change24h = item['change24h'] ?? 0;

                return Card(
                  color: const Color(0xFF1E1E1E),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    leading: CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.deepPurple.shade100,
                      child: Text(
                        item['symbol'] != null
                            ? item['symbol'][0].toUpperCase()
                            : "?",
                        style: const TextStyle(
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(
                      item['name'] ?? "No name",
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      item['symbol'] ?? "",
                      style: const TextStyle(color: Colors.white70),
                    ),
                    trailing: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "\$${price.toStringAsFixed(2)}",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurpleAccent,
                              fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${change24h.toStringAsFixed(2)}%",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: change24h >= 0
                                  ? Colors.greenAccent
                                  : Colors.redAccent),
                        ),
                      ],
                    ),
                  ),
                );
              } else {
                // Bottom loading indicator
                return Obx(() => controller.isMoreLoading.value
                    ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                            child: CircularProgressIndicator(
                                color: Colors.deepPurple)),
                      )
                    : controller.hasMore.value
                        ? const SizedBox.shrink()
                        : const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: Text(
                                "No more listings",
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 16),
                              ),
                            ),
                          ));
              }
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.white,
        icon: const Icon(
          Icons.account_balance_wallet,
          color: Colors.deepPurpleAccent,
        ),
        label: Text(
          "Portfolio",
          style: TextStyle(
              color: Colors.deepPurpleAccent, fontWeight: FontWeight.bold),
        ),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => PortfolioScreen()),
          );
        },
      ),
    );
  }
}
