import 'package:hive/hive.dart';
import 'package:my_irsad_template_last/models/Product.dart';
part 'Kampaniya.g.dart';

@HiveType(typeId: 1)
class Kampaniya extends HiveObject {
  @HiveField(0)
  final String imageUrl;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String desc;

  @HiveField(3)
  final String dateTime;

  @HiveField(4)
  final int id;

  @HiveField(5)
  final String? startTime;
  @HiveField(6)
  final List<Product>? products;

  Kampaniya({
    required this.imageUrl,
    required this.title,
    required this.id,
    required this.dateTime,
    required this.desc,
    this.startTime,
    this.products,
  });
  factory Kampaniya.fromJson(Map<String, dynamic> json) {
    return Kampaniya(
      title: json['title'] ?? "",
      desc: json['description'] ?? "",
      imageUrl: json['imageUrl'] ?? "",
      dateTime: json['endTime'] ?? "",
      startTime: json['startTime'] ?? "",
      id: json['id'] ?? 0,
      products: json['products'] != null
          ? List<Product>.from(json['products'].map((x) => Product.fromJson(x)))
          : [],
    );
  }
  @override
  String toString() => 'Kampaniyanin adi   ${title}';
}
