class Answer {
  final int id;
  final String title;
  final String description;
  final String headerName;
  final bool isDeleted;

  Answer({
    required this.id,
    required this.title,
    required this.description,
    required this.headerName,
    required this.isDeleted,
  });

  factory Answer.fromJson(Map<String, dynamic> json) {
    return Answer(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      headerName: json['headerName'],
      isDeleted: json['isDeleted'],
    );
  }
}
