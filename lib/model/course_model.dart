import 'package:app_fluter_e_learning_oline/utils/api_config.dart';

class Course {
  final int? id;
  final String courseName;
  final String? description;
  final int? categoryId;
  final double? price;
  final String? imageUrl;

  Course({
    this.id,
    required this.courseName,
    this.description,
    this.categoryId,
    this.price,
    this.imageUrl,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    final idVal = json['CourseID'] ?? json['id'] ?? json['courseId'];
    final int? id = idVal == null ? null : int.tryParse(idVal.toString());

    final catIdVal = json['CategoryID'] ?? json['categoryId'];
    final int? categoryId = catIdVal == null ? null : int.tryParse(catIdVal.toString());

    final priceVal = json['Price'] ?? json['price'];
    final double? price = priceVal == null ? null : double.tryParse(priceVal.toString());

    String? imageUrlPath = (json['Imag'] ?? json['imag'])?.toString();
    if (imageUrlPath != null && !imageUrlPath.startsWith('http')) {
      // Extract only the filename from the relative path
      final fileName = imageUrlPath.split('/').last;
      // Construct the correct, absolute URL
      imageUrlPath = '${ApiConfig.baseUrl.replaceAll("/api", "")}/images/$fileName';
    }

    return Course(
      id: id,
      courseName: (json['CourseName'] ?? json['courseName'] ?? '').toString(),
      description: (json['Description'] ?? json['description'])?.toString(),
      categoryId: categoryId,
      price: price,
      imageUrl: imageUrlPath,
    );
  }

  Map<String, dynamic> toJson({bool forBackend = true}) {
    final map = <String, dynamic>{
      'CourseID': id,
      'CourseName': courseName,
      if (description != null) 'Description': description,
      if (categoryId != null) 'CategoryID': categoryId,
      'Price': price,
      if (imageUrl != null) 'Image': imageUrl,
    };
    return map;
  }

  Course copyWith({
    int? id,
    String? courseName,
    String? description,
    int? categoryId,
    double? price,
    String? imageUrl,
  }) {
    return Course(
      id: id ?? this.id,
      courseName: courseName ?? this.courseName,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  @override
  String toString() {
    return 'Course(id: $id, courseName: $courseName, description: $description, categoryId: $categoryId, price: $price, imageUrl: $imageUrl)';
  }
}
