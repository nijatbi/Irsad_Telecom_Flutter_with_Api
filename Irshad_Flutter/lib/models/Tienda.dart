import 'package:hive/hive.dart';
part 'Tienda.g.dart';

@HiveType(typeId: 2)
class Tienda extends HiveObject {
  @HiveField(0)
  final String Name;
  @HiveField(1)
  final String Location;
  @HiveField(2)
  final int id;
  @HiveField(3)
  final bool isDeleted;
  @HiveField(4)
  final String workTime;

  @HiveField(5)
  final String langandLong;

  @HiveField(6)
  final String cityName;

  Tienda({
    required this.Name,
    required this.id,
    required this.Location,
    required this.isDeleted,
    required this.workTime,
    required this.langandLong,
    required this.cityName,
  });

  factory Tienda.fromJson(Map<String, dynamic> json) {
    return Tienda(
      Name: json['name'] ?? "",
      Location: json['location'] ?? "",
      id: json['id'] ?? 0,
      isDeleted: json['isDeleted'] ?? false,
      workTime: json['workTime'] ?? "",
      langandLong: json['langitudeandLatitude'] ?? '',
      cityName: json['CityName'] ?? "",
    );
  }
  @override
  String toString() {
    return '${langandLong} ${Name} ';
  }
}
