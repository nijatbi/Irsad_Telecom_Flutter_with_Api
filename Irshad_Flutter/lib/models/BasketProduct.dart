class Basketproduct {
  final String name;
  final int id;
  final String? desc;
  final String imageUrl;
  final double price;
  final double? pricePersent;
  final int count;
  final String categoryName;
  Basketproduct({
    required this.name,
    required this.count,
    required this.imageUrl,
    required this.price,
    required this.id,
    this.pricePersent,
    required this.categoryName,
    this.desc,
  });
  factory Basketproduct.fromJson(Map<String, dynamic> json) {
    return Basketproduct(
      name: json['name'] ?? "",
      categoryName: json['categoryName'] ?? '',
      id: json['id'] ?? 0,
      price: (json['price'] as num).toDouble(),
      count: json['count'] ?? 0,
      imageUrl: json['imageUrl'] ?? "",
      pricePersent: json['pricePercent'] != null
          ? (json['pricePercent'] as num).toDouble()
          : null,
      desc: json['description'] ?? null,
    );
  }
  @override
  String toString() {
    // TODO: implement toString
    return '${name} ${price}';
  }
}
