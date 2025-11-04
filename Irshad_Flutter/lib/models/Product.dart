import 'package:hive/hive.dart';
import 'package:my_irsad_template_last/models/ProductFeatures.dart';

part 'Product.g.dart';

@HiveType(typeId: 3)
class Product extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String? desc;

  @HiveField(3)
  final double price;

  @HiveField(4)
  final double? pricePercent;

  @HiveField(5)
  final bool isDeleted;

  @HiveField(6)
  final String categoryName;

  @HiveField(7)
  final int count;

  @HiveField(8)
  final int commentCount;

  @HiveField(9)
  final double productCode;

  @HiveField(10)
  final List<Productfeatures>? features;
  @HiveField(11)
  final List<String>? images;
  @HiveField(12)
  bool isFAvourite;

  @HiveField(13)
  final String? brandName;

  Product({
    required this.id,
    required this.name,
    this.desc,
    this.images,
    required this.price,
    this.pricePercent,
    required this.isDeleted,
    required this.categoryName,
    required this.count,
    required this.commentCount,
    required this.productCode,
    this.features,
    required this.isFAvourite,
     this.brandName,

  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['name'] ?? "",
      brandName: json['brandName'] ?? "",
      desc: json['description'] ?? "",
      price: (json['price'] ?? 0).toDouble(),
      pricePercent: (json['pricePercent'] ?? 0).toDouble(),
      isDeleted: json['isDeleted'] ?? false,
      categoryName: json['categoryName'] ?? '',
      count: json['count'] ?? 0,
      commentCount: json['commentCount'] ?? 0,
      productCode: (json['productCode'] ?? 0).toDouble(),
      isFAvourite: json['isFavorite'] ?? false,
      images: json['imageUrl'] != null
          ? List<String>.from(json['imageUrl'].map((x) => x['imageUrl']))
          : json['İmage'] != null
          ? [json['İmage']]
          : [],

      features: json['features'] != null
          ? List<Productfeatures>.from(
              json['features'].map((x) => Productfeatures.fromJson(x)),
            )
          : [],
    );
  }
  @override
  String toString() {
    return 'Productin adi ${name}';
  }
}
