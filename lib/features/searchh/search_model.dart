// class Project {
//   final int id;
//   final String name;
//   final String description;
//   final String? details;
//   final String price;
//   final int progress;
//   final int areaSqFt;
//   final int bedrooms;
//   final int bathrooms;
//   final int safetyRating;
//   final String location;
//   final double latitude;
//   final double longitude;
//   final String? image;
//   final String? pdf;

//   Project({
//     required this.id,
//     required this.name,
//     required this.description,
//     this.details,
//     required this.price,
//     required this.progress,
//     required this.areaSqFt,
//     required this.bedrooms,
//     required this.bathrooms,
//     required this.safetyRating,
//     required this.location,
//     required this.latitude,
//     required this.longitude,
//     this.image,
//     this.pdf,
//   });

//   factory Project.fromJson(Map<String, dynamic> json) {
//     return Project(
//       id: json['id'],
//       name: json['name'],
//       description: json['description'] ?? '',
//       details: json['details'],
//       price: json['price'] ?? '0',
//       progress: json['progress'] ?? 0,
//       areaSqFt: json['area_sq_ft'] ?? 0,
//       bedrooms: json['bedrooms'] ?? 0,
//       bathrooms: json['bathrooms'] ?? 0,
//       safetyRating: json['safety_rating'] ?? 0,
//       location: json['location'] ?? '',
//       latitude: double.parse(json['latitude'].toString()),
//       longitude: double.parse(json['longitude'].toString()),
//       image: json['image'],
//       pdf: json['pdf'],
//     );
//   }
// }