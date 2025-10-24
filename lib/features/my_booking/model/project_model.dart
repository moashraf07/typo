// import 'dart:convert';

// class ProjectResponse {
//   final String status;
//   final List<Project> data;

//   ProjectResponse({
//     required this.status,
//     required this.data,
//   });

//   factory ProjectResponse.fromJson(Map<String, dynamic> json) {
//     return ProjectResponse(
//       status: json['status'],
//       data: (json['data'] as List).map((e) => Project.fromJson(e)).toList(),
//     );
//   }
// }

// class Project {
//   final int id;
//   final String name;
//   final String reservedBy;
//   final String description;
//   final String details;
//   final int areaSqFt;
//   final int bedrooms;
//   final int bathrooms;
//   final int safetyRating;
//   final String location;
//   final String latitude;
//   final String longitude;
//   final String price;
//   final String image;
//   final List<String> videos;
//   final String pdf;
//   final List<String> additionalImages;
//   final List<ProjectService> services;
//   final Map<String, ServiceDetail> additionalDetails;

//   Project({
//     required this.id,
//     required this.name,
//     required this.reservedBy,
//     required this.description,
//     required this.details,
//     required this.areaSqFt,
//     required this.bedrooms,
//     required this.bathrooms,
//     required this.safetyRating,
//     required this.location,
//     required this.latitude,
//     required this.longitude,
//     required this.price,
//     required this.image,
//     required this.videos,
//     required this.pdf,
//     required this.additionalImages,
//     required this.services,
//     required this.additionalDetails,
//   });

//   factory Project.fromJson(Map<String, dynamic> json) {
//     return Project(
//       id: json['id'],
//       name: json['name'],
//       reservedBy: json['reserved_by'],
//       description: json['description'],
//       details: json['details'],
//       areaSqFt: json['area_sq_ft'],
//       bedrooms: json['bedrooms'],
//       bathrooms: json['bathrooms'],
//       safetyRating: json['safety_rating'],
//       location: json['location'],
//       latitude: json['latitude'],
//       longitude: json['longitude'],
//       price: json['price'],
//       image: json['image'],
//       videos: List<String>.from(json['videos']),
//       pdf: json['pdf'],
//       additionalImages: List<String>.from(json['additional_images']),
//       services: (json['services'] as List).map((s) => ProjectService.fromJson(s)).toList(),
//       additionalDetails: parseAdditionalDetails(json['additional_details']),
//     );
//   }

//   static Map<String, ServiceDetail> parseAdditionalDetails(String jsonString) {
//     try {
//       // Remove escaped quotes and parse the string
//       final cleanString = jsonString.replaceAll('\\"', '"');
//       final Map<String, dynamic> parsed = Map<String, dynamic>.from(
//         json.decode(cleanString) as Map,
//       );
      
//       return parsed.map((key, value) => MapEntry(
//         key,
//         ServiceDetail.fromJson(value as Map<String, dynamic>),
//       ));
//     } catch (e) {
//       print('Error parsing additional details: $e');
//       return {};
//     }
//   }
// }

// class ProjectService {
//   final String name;
//   final String logo;

//   ProjectService({
//     required this.name,
//     required this.logo,
//   });

//   factory ProjectService.fromJson(Map<String, dynamic> json) {
//     return ProjectService(
//       name: json['name'],
//       logo: json['logo'],
//     );
//   }
// }

// class ServiceDetail {
//   final String value;
//   final String icon;

//   ServiceDetail({
//     required this.value,
//     required this.icon,
//   });

//   factory ServiceDetail.fromJson(Map<String, dynamic> json) {
//     return ServiceDetail(
//       value: json['value'],
//       icon: json['icon'],
//     );
//   }
// }