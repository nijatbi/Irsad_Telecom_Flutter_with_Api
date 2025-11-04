
class Brand{
    final int id;
    final String name;
    final int? count;
    Brand({
        required this.id,
        required  this.name,
        this.count
    });
    factory Brand.fromJson(Map<String, dynamic> json) {
        return Brand(
            id: json["id"] ?? 0,
            name: json["name"] ?? "",
            count: json["productCount"] ?? 0

        );
    }

    @override
  String toString() {
    // TODO: implement toString
    return "${name}";
  }
}