class Category {
  final String id;
  final String name;
  final String logoUrl;

  Category({required this.id, required this.name, required this.logoUrl});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'].toString(),
      name: json['category_name'],
      logoUrl: json['category_logo'],
    );
  }
}