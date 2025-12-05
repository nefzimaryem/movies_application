class Movie {
  final String id;
  final String title;
  final String description;
  final String imageUrl;

  Movie({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
  });

  factory Movie.fromJson(Map<String, dynamic> json) => Movie(
        id: json['id'].toString(),
        title: json['title'],
        description: json['description'],
        imageUrl: json['imageUrl'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'imageUrl': imageUrl,
      };
}
