import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/portfolio_controller.dart';
import '../models/asset.dart';

class AddAssetScreen extends StatefulWidget {
  final PortfolioController controller;

  const AddAssetScreen({Key? key, required this.controller}) : super(key: key);

  @override
  _AddAssetScreenState createState() => _AddAssetScreenState();
}

class _AddAssetScreenState extends State<AddAssetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();
  final _quantityController = TextEditingController();

  String? _selectedCoinId;
  String? _selectedCoinName;
  String? _selectedCoinSymbol;

  @override
  void dispose() {
    _searchController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _filterCoins(String query) {
    if (query.isEmpty) {
      widget.controller.filteredCoins.clear();
      return;
    }

    final q = query.toLowerCase();
    widget.controller.filteredCoins.value = widget.controller.allCoins
        .where((coin) =>
            coin["name"].toLowerCase().contains(q) ||
            coin["symbol"].toLowerCase().contains(q))
        .take(20)
        .toList();
  }

  void _selectCoin(Map<String, dynamic> coin) {
    setState(() {
      _selectedCoinId = coin['id'];
      _selectedCoinName = coin['name'];
      _selectedCoinSymbol = coin['symbol'];
      _searchController.text = "${coin['name']} (${coin['symbol']})";
      widget.controller.filteredCoins.clear();
    });
  }

  Future<void> _saveAsset() async {
    if (!_formKey.currentState!.validate()) return;

    final quantity = double.tryParse(_quantityController.text) ?? 0;

    // Prevent duplicate coin
    final exists =
        widget.controller.portfolio.any((a) => a.id == _selectedCoinId);

    if (exists) {
      Get.snackbar(
        "Error",
        "Coin already exists in portfolio",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
      );
      return;
    }

    widget.controller.isLoading.value = true;

    final asset = Asset(
      id: _selectedCoinId!,
      name: _selectedCoinName!,
      symbol: _selectedCoinSymbol!,
      quantity: quantity,
    );

    await widget.controller.addAsset(asset);
    widget.controller.isLoading.value = false;

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          "Add Asset",
          style: TextStyle(
            color: Colors.deepPurpleAccent,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Colors.deepPurpleAccent, // <-- Back button color
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Loading indicator
                Obx(() => widget.controller.isLoading.value
                    ? const LinearProgressIndicator(
                        color: Colors.deepPurple,
                        backgroundColor: Colors.deepPurpleAccent,
                      )
                    : const SizedBox(height: 4)),
                const SizedBox(height: 16),

                // Search field
                TextFormField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: "Search Coin (name or symbol)",
                    labelStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: const Color(0xFF1E1E1E),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                  ),
                  style: const TextStyle(color: Colors.white),
                  onChanged: _filterCoins,
                  validator: (_) =>
                      _selectedCoinId == null ? "Please select a coin" : null,
                ),
                const SizedBox(height: 10),

                // Suggestions list
                Obx(() {
                  final suggestions = widget.controller.filteredCoins.value;
                  if (_searchController.text.isEmpty || suggestions.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 5,
                            offset: const Offset(0, 2)),
                      ],
                    ),
                    child: ListView.separated(
                      itemCount: suggestions.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: Colors.grey.shade800),
                      itemBuilder: (context, index) {
                        final coin = suggestions[index];
                        return ListTile(
                          title: Text("${coin['name']} (${coin['symbol']})",
                              style: const TextStyle(color: Colors.white)),
                          onTap: () => _selectCoin(coin),
                        );
                      },
                    ),
                  );
                }),
                const SizedBox(height: 16),

                // Quantity field
                TextFormField(
                  controller: _quantityController,
                  decoration: InputDecoration(
                    labelText: "Quantity",
                    labelStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: const Color(0xFF1E1E1E),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.confirmation_num,
                        color: Colors.white70),
                  ),
                  style: const TextStyle(color: Colors.white),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (val) {
                    if (val == null || val.isEmpty) return "Enter quantity";
                    final q = double.tryParse(val);
                    if (q == null || q <= 0) return "Enter valid quantity";
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Save button
                ElevatedButton(
                  onPressed: _saveAsset,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    textStyle: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  child: const Text(
                    "Save Asset",
                    style: TextStyle(color: Colors.deepPurple),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
