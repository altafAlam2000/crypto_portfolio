import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/portfolio_controller.dart';
import 'add_asset_screen.dart';

class PortfolioScreen extends StatelessWidget {
  final _fmt = NumberFormat.currency(symbol: "\$", decimalDigits: 2);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PortfolioController>();

    return Scaffold(
      backgroundColor: const Color(0xFF121212), // dark background
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          "Portfolio",
          style: TextStyle(
            color: Colors.deepPurpleAccent,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Colors.deepPurpleAccent, // <-- Back button color
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.refresh,
              color: Colors.deepPurpleAccent,
            ),
            onPressed: controller.fetchPrices,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isPriceLoading.value && controller.portfolio.isEmpty) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.deepPurple));
        }

        if (controller.portfolio.isEmpty) {
          return const Center(
              child: Text(
            "No assets yet. Add some!",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ));
        }

        return RefreshIndicator(
          color: Colors.deepPurple,
          onRefresh: controller.fetchPrices,
          child: Column(
            children: [
              // Total Portfolio Card
              Card(
                color: const Color(0xFF1E1E1E),
                margin: const EdgeInsets.all(12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Obx(() => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Total Portfolio Value",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _fmt.format(controller.totalValue),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurpleAccent,
                            ),
                          ),
                        ],
                      )),
                ),
              ),

              // Assets List
              Expanded(
                child: Obx(() {
                  final assets = controller.portfolio;
                  if (assets.isEmpty) {
                    return const Center(
                        child: Text(
                      "No assets yet. Add some!",
                      style: TextStyle(color: Colors.white70),
                    ));
                  }

                  return RefreshIndicator(
                    color: Colors.deepPurple,
                    onRefresh: controller.fetchPrices,
                    child: ListView.builder(
                      itemCount: assets.length,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemBuilder: (context, index) {
                        final asset = assets[index];
                        final price = controller.prices[asset.id] ?? 0;
                        final total = price * asset.quantity;

                        return Dismissible(
                          key: ValueKey(asset.id),
                          direction: DismissDirection.endToStart,
                          onDismissed: (_) => controller.removeAsset(asset.id),
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child:
                                const Icon(Icons.delete, color: Colors.white),
                          ),
                          child: Card(
                            color: const Color(0xFF1E1E1E),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 3,
                            margin: const EdgeInsets.symmetric(
                                vertical: 6, horizontal: 0),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              leading: CircleAvatar(
                                radius: 26,
                                backgroundColor: Colors.deepPurple.shade100,
                                child: Text(
                                  asset.symbol[0].toUpperCase(),
                                  style: const TextStyle(
                                      color: Colors.deepPurple,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              title: Text(
                                "${asset.name} (${asset.symbol})",
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                "Quantity: ${asset.quantity}\nPrice: ${price == 0 ? '0' : _fmt.format(price)}",
                                style: const TextStyle(color: Colors.white70),
                              ),
                              trailing: Text(
                                price == 0 ? '0' : _fmt.format(total),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurpleAccent,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.white,
        icon: const Icon(
          Icons.add,
          color: Colors.deepPurpleAccent,
        ),
        label: Text(
          "Add Asset",
          style: TextStyle(
              color: Colors.deepPurpleAccent, fontWeight: FontWeight.bold),
        ),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AddAssetScreen(controller: controller),
            ),
          );
        },
      ),
    );
  }
}
