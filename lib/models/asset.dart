class Asset {
  String id;
  String name;
  String symbol;
  double quantity;
  double currentPrice;
  double totalValue;

  Asset({
    required this.id,
    required this.name,
    required this.symbol,
    required this.quantity,
    this.currentPrice = 0.0,
    this.totalValue = 0.0,
  });

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "symbol": symbol,
        "quantity": quantity,
        "currentPrice": currentPrice,
        "totalValue": totalValue,
      };

  factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json["id"],
        name: json["name"],
        symbol: json["symbol"],
        quantity: (json["quantity"] as num).toDouble(),
        currentPrice: (json["currentPrice"] ?? 0).toDouble(),
        totalValue: (json["totalValue"] ?? 0).toDouble(),
      );
}
