/*class CategoryModel {
  final String name;
  final String iconUrl;

  CategoryModel({required this.name, required this.iconUrl});
}*/


class CategoryModel {
  final String id;
  final String name;
  final String logoUrl;

  CategoryModel({required this.id, required this.name, required this.logoUrl});

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'].toString(),
      name: json['category_name'],
      logoUrl: json['category_logo'],
    );
  }
}