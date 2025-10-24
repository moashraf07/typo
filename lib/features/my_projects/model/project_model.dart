class ProjectsResponse {
  final String status;
  final List<Project> data;

  ProjectsResponse({
    required this.status,
    required this.data,
  });

  factory ProjectsResponse.fromJson(Map<String, dynamic> json) {
    try {
      print('Debug: Parsing ProjectsResponse JSON: $json');

      // Check for projects key first
      if (json.containsKey('projects')) {
        print('Debug: Found projects key');
        final projectsList = json['projects'];
        if (projectsList is List) {
          return ProjectsResponse(
            status: 'success',
            data: projectsList.map((e) => Project.fromJson(e)).toList(),
          );
        }
      }

      // Then check for data key
      if (json.containsKey('data')) {
        print('Debug: Found data key');
        final data = json['data'];
        if (data is List) {
          return ProjectsResponse(
            status: json['status']?.toString() ?? 'success',
            data: data.map((e) => Project.fromJson(e)).toList(),
          );
        } else {
          print('Debug: Data is not a List: ${data.runtimeType}');
        }
      }

      // If response itself is a list
      if (json.containsKey('items')) {
        print('Debug: Found items key');
        final items = json['items'];
        if (items is List) {
          return ProjectsResponse(
            status: 'success',
            data: items.map((e) => Project.fromJson(e)).toList(),
          );
        }
      }

      print('Debug: No valid data structure found in response');
      return ProjectsResponse(
        status: json['status']?.toString() ?? 'error',
        data: [],
      );
    } catch (e) {
      print('Error parsing projects response: $e');
      print('JSON data: $json');
      throw Exception('فشل في تحليل البيانات الواردة من الخادم');
    }
  }
}

class Project {
  final int id;
  final String title;
  final String description;
  final String address;
  final String size;
  final int rooms;
  final int bathrooms;
  final int garages;
  final String status;
  final int completionPercentage;
  final String image;
  final String createdAt;
  final String updatedAt;

  Project({
    required this.id,
    required this.title,
    required this.description,
    required this.address,
    required this.size,
    required this.rooms,
    required this.bathrooms,
    required this.garages,
    required this.status,
    required this.completionPercentage,
    required this.image,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    try {
      print('Debug: Parsing project JSON: $json');
      
      // Handle both camelCase and snake_case field names
      final title = json['title'] ?? json['projectTitle'] ?? json['name'] ?? '';
      final description = json['description'] ?? json['projectDescription'] ?? '';
      final address = json['address'] ?? json['location'] ?? '';
      final size = json['size'] ?? json['area'] ?? json['area_sq_ft']?.toString() ?? '0';
      final status = json['status'] ?? json['projectStatus'] ?? 'pending';
      
      // Handle completion percentage with multiple possible field names and types
      var completionPercentage = 0;
      final rawCompletion = json['completion_percentage'] ?? 
                           json['completionPercentage'] ?? 
                           json['progress'] ??
                           json['completion'] ?? 0;
                           
      if (rawCompletion is int) {
        completionPercentage = rawCompletion;
      } else if (rawCompletion is double) {
        completionPercentage = rawCompletion.round();
      } else if (rawCompletion is String) {
        // Try to parse percentage strings like "75%" or "75"
        final cleanedValue = rawCompletion.replaceAll('%', '').trim();
        completionPercentage = int.tryParse(cleanedValue) ?? 0;
      }
      
      print('Debug: Raw completion value: $rawCompletion');
      print('Debug: Parsed completion percentage: $completionPercentage');
      
      print('Debug: Parsed values:');
      print('Title: $title');
      print('Description: $description');
      print('Address: $address');
      print('Size: $size');
      print('Status: $status');
      print('Completion: $completionPercentage');
      
      final imageUrl = json['image']?.toString() ?? '';
      // Clean up the image URL if it's duplicated
      final cleanedImageUrl = imageUrl.startsWith('https://estates.arabcomputeresa.com/storage/https://')
          ? imageUrl.replaceFirst('https://estates.arabcomputeresa.com/storage/', '')
          : imageUrl;

      print('Debug: Original image URL: $imageUrl');
      print('Debug: Cleaned image URL: $cleanedImageUrl');

      return Project(
        id: json['id'] ?? 0,
        title: title,
        description: description,
        address: address,
        size: size,
        rooms: (json['rooms'] ?? 0) is String ? int.tryParse(json['rooms']) ?? 0 : json['rooms'] ?? 0,
        bathrooms: (json['bathrooms'] ?? 0) is String ? int.tryParse(json['bathrooms']) ?? 0 : json['bathrooms'] ?? 0,
        garages: (json['garages'] ?? 0) is String ? int.tryParse(json['garages']) ?? 0 : json['garages'] ?? 0,
        status: status,
        completionPercentage: completionPercentage,
        image: cleanedImageUrl,
        createdAt: json['created_at']?.toString() ?? '',
        updatedAt: json['updated_at']?.toString() ?? '',
      );
    } catch (e) {
      print('Error parsing project: $e');
      print('JSON data: $json');
      rethrow;
    }
    
  }
}
