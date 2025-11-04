class Videoblog {
  final int id;
  final String title;
  final String description;
  final String youtubeUrl;

  Videoblog({
    required this.id,
    required this.title,
    required this.description,
    required this.youtubeUrl,
  });
  factory Videoblog.fromJson(Map<String, dynamic> json) {
    return Videoblog(
      title: json['title'] ?? "",
      id: json['id'] ?? 0,
      description: json['description'] ?? '',
      youtubeUrl: json['yoUtubeUrl'] ?? "",
    );
  }
  @override
  String toString() => '${title} ${description}';
}
