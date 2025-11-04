import 'package:hive/hive.dart';

part 'ProductFeatures.g.dart';

@HiveType(typeId: 4)
class Productfeatures extends HiveObject {
  @HiveField(0)
  final String key;

  @HiveField(1)
  final String value;

  Productfeatures({required this.key, required this.value});

  factory Productfeatures.fromJson(Map<String, dynamic> json) {
    return Productfeatures(key: json['key'] ?? '', value: json['value'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'key': key, 'value': value};
  }

  @override
  String toString() => "$key : $value";
}
