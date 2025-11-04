class FavouriteProduct {
  final String name;
  final int id;
  final String imageUrl;
  final double price;
  final double? pricePersent;
  final int count;
  final String categoryName;
  FavouriteProduct({
    required this.name,
    required this.count,
    required this.imageUrl,
    required this.price,
    required this.id,
    this.pricePersent,
    required this.categoryName,
  });
  factory FavouriteProduct.fromJson(Map<String, dynamic> json) {
    return FavouriteProduct(
      name: json['name'] ?? "",
      categoryName: json['categoryName'] ?? '',
      id: json['id'] ?? 0,
      price: (json['price'] as num).toDouble(),
      count: json['count'] ?? 0,
      imageUrl: json['İmage'] ?? "",
      pricePersent: json['pricePercent'] != null
          ? (json['pricePercent'] as num).toDouble()
          : null,
    );
  }

  @override
  String toString() {
    // TODO: implement toString
    return '${name} ${count}';
  }
}
