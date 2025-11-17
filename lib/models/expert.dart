class Expert {
  final String id;
  final String name;
  final String languages;
  final String experience;
  final String specialties;
  final String availability;
  final String price;
  final String duration;
  final String imageUrl;
  final String type;

  Expert({
    required this.id,
    required this.name,
    required this.languages,
    required this.experience,
    required this.specialties,
    required this.availability,
    required this.price,
    required this.duration,
    required this.imageUrl,
    required this.type,
  });

  factory Expert.fromJson(Map<String, dynamic> json) {
    return Expert(
      id: json['id'].toString(),
      name: json['name'],
      languages: json['languages'],
      experience: json['experience'],
      specialties: json['description'],
      availability: json['slot'],
      price: json['amount'],
      duration: json['duration'],
      imageUrl: json['image'],
      type: json['type'],
    );
  }
}
