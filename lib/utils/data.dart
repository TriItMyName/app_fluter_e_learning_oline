import 'dart:convert';
import 'package:app_fluter_e_learning_oline/repositories/category_repository.dart';
import 'package:app_fluter_e_learning_oline/repositories/course_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/category_model.dart';


var profile = {
  "name" : "",
  "image" : "assets/image/icon_user.png",
  "email" : ""
};

Future<int?> getUserId() async {
  try {
    final sp = await SharedPreferences.getInstance();
    final userJson = sp.getString('user');
    if (userJson == null || userJson.isEmpty) {
      // If no user is saved, just return null peacefully.
      return null;
    }
    final Map<String, dynamic> map = jsonDecode(userJson) as Map<String, dynamic>;
    return map['UserID'] ?? map['id'] ?? map['Id'];
  } catch (e) {
    print('Failed to get user ID: $e');
    // If any error occurs (e.g., JSON parsing), return null.
    return null;
  }
}

Future<void> setProfileFromMap(Map<String, dynamic> apiResponse) async {
  try {
    final Map<String, dynamic> userMap = apiResponse.containsKey('user')
        ? apiResponse['user'] as Map<String, dynamic>
        : apiResponse;

    final name = (userMap['UserName'] ?? userMap['username'] ?? userMap['name']);
    final email = (userMap['Email'] ?? userMap['email']);

    if (name != null) profile['name'] = name.toString();
    if (email != null) profile['email'] = email.toString();
    if (userMap['Image'] != null) {
      profile['image'] = userMap['Image'].toString();
    }
    final sp = await SharedPreferences.getInstance();
    await sp.setString('user', jsonEncode(userMap));
  } catch (e) {
    // ignore
  }
}

Future<void> clearProfile() async {
  try {
    profile['name'] = '';
    profile['email'] = '';
    profile['image'] = 'assets/image/icon_user.png';
    final sp = await SharedPreferences.getInstance();
    await sp.remove('user');
  } catch (_) {}
}

Future<void> loadProfileFromStorage() async {
  try {
    final sp = await SharedPreferences.getInstance();
    final userJson = sp.getString('user');
    if (userJson != null && userJson.isNotEmpty) {
      final Map<String, dynamic> map = jsonDecode(userJson) as Map<String, dynamic>;
      final name = (map['UserName'] ?? map['username'] ?? map['name']);
      final email = (map['Email'] ?? map['email']);
      final image = (map['Image'] ?? map['image']);
      if (name != null) profile['name'] = name.toString();
      if (email != null) profile['email'] = email.toString();
      if (image != null) profile['image'] = image.toString();
    }
  } catch (_) {}
}

Future<void> loadCategoriesFromApi() async {
  const Map<String, String> categoryIconMap = {
    'Toán học': 'math.svg',
    'Anh văn': 'english.svg',
    'Văn học': 'education.svg',
    'Thiết kế': 'design.svg',
    'Nấu ăn': 'cooking.svg',
    'Lập trình': 'coding.svg',
    // Add any other categories you expect from the API here
  };

  try {
    final categoryRepository = CategoryRepository();
    final apiCategories = await categoryRepository.getAllCategories();

    final List<Map<String, dynamic>> newCategories = [
      {
        "id": null, // Special ID for "All"
        "name": "All",
        "icon": "assets/icons/categories/all.svg",
      }
    ];

    for (Category category in apiCategories) {
      final iconFile = categoryIconMap[category.categoryName] ?? 'all.svg';
      newCategories.add({
        "id": category.id,
        "name": category.categoryName,
        "icon": "assets/icons/categories/$iconFile",
      });
    }

    categories = newCategories;
  } catch (e) {
    print('Error loading categories from API: $e');
  }
}

Future<void> loadMyProgressCourses() async {
  final courseRepository = CourseRepository();
  final userId = await getUserId();
  if (userId != null) {
    try {
      print('Loading enrolled courses for userId: $userId');
      final enrolledCourses = await courseRepository.getEnrolledCourses(userId);
      print('Received enrolled courses data: $enrolledCourses');
      myProgressCourses = List<Map<String, dynamic>>.from(enrolledCourses);
    } catch (e) {
      print('Error loading enrolled courses: $e');
    }
  } else {
    print('Could not load enrolled courses because userId is null.');
  }
}

Map<String, dynamic>? getCourseById(int id) {
  try {
    return courses.firstWhere((course) => course['id'] == id);
  } catch (e) {
    return null;
  }
}

List categories =[];

List courses = [
  {
    "id" : 100,
    "name" : "UI/UX Design",
    "image" : "https://images.unsplash.com/photo-1596638787647-904d822d751e?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$110.00",
    "duration" : "10 hours",
    "session" : "6 lessons",
    "review" : "4.5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 101,
    "name" : "Programming",
    "image" : "https://images.unsplash.com/photo-1517694712202-14dd9538aa97?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$155.00",
    "duration" : "20 hours",
    "session" : "12 lessons",
    "review" : "5",
    "is_favorited" : true,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 102,
    "name" : "English Writing",
    "image" : "https://images.unsplash.com/photo-1503676260728-1c00da094a0b?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$65.00",
    "duration" : "12 hours",
    "session" : "4 lessons",
    "review" : "4.5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 103,
    "name" : "Mix Salad",
    "image" : "https://images.unsplash.com/photo-1507048331197-7d4ac70811cf?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$80.00",
    "duration" : "4 hours",
    "session" : "3 lessons",
    "review" : "4.5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 104,
    "name" : "Guitar Class",
    "image" : "https://images.unsplash.com/photo-1549298240-0d8e60513026?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$125.00",
    "duration" : "12 hours",
    "session" : "4 lessons",
    "review" : "5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 105,
    "name" : "Painting",
    "image" : "https://images.unsplash.com/photo-1596548438137-d51ea5c83ca5?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$65.00",
    "duration" : "12 hours",
    "session" : "8 lessons",
    "review" : "4.5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 106,
    "name" : "Communication Skill",
    "image" : "https://images.unsplash.com/photo-1552664730-d307ca884978?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$135.00",
    "duration" : "6 hours",
    "session" : "4 lessons",
    "review" : "4",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 107,
    "name" : "Caster",
    "image" : "https://images.unsplash.com/photo-1554446422-d05db23719d2?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$95.00",
    "duration" : "8 hours",
    "session" : "4 lessons",
    "review" : "4.5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum. ",
  },
  {
    "id" : 108,
    "name" : "Management",
    "image" : "https://images.unsplash.com/photo-1542626991-cbc4e32524cc?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$75.00",
    "duration" : "9 hours",
    "session" : "5 lessons",
    "review" : "4.5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum may be used as a placeholder before the final copy is available.",
  }
];

List features = [
  {
    "id" : 100,
    "name" : "UI/UX Design",
    "image" : "https://images.unsplash.com/photo-1596638787647-904d822d751e?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$110.00",
    "duration" : "10 hours",
    "session" : "6 lessons",
    "review" : "4.5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 101,
    "name" : "Programming",
    "image" : "https://images.unsplash.com/photo-1517694712202-14dd9538aa97?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$155.00",
    "duration" : "20 hours",
    "session" : "12 lessons",
    "review" : "5",
    "is_favorited" : true,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 102,
    "name" : "English Writing",
    "image" : "https://images.unsplash.com/photo-1503676260728-1c00da094a0b?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$65.00",
    "duration" : "12 hours",
    "session" : "4 lessons",
    "review" : "4.5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 103,
    "name" : "Photography",
    "image" : "https://images.unsplash.com/photo-1472393365320-db77a5abbecc?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$80.00",
    "duration" : "4 hours",
    "session" : "3 lessons",
    "review" : "4.5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 104,
    "name" : "Guitar Class",
    "image" : "https://images.unsplash.com/photo-1549298240-0d8e60513026?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$125.00",
    "duration" : "12 hours",
    "session" : "4 lessons",
    "review" : "5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
];

List recommends = [
  {
    "id" : 105,
    "name" : "Painting",
    "image" : "https://images.unsplash.com/photo-1596548438137-d51ea5c83ca5?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$65.00",
    "duration" : "12 hours",
    "session" : "8 lessons",
    "review" : "4.5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 106,
    "name" : "Social Media",
    "image" : "https://images.unsplash.com/photo-1611162617213-7d7a39e9b1d7?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$135.00",
    "duration" : "6 hours",
    "session" : "4 lessons",
    "review" : "4",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 107,
    "name" : "Caster",
    "image" : "https://images.unsplash.com/photo-1554446422-d05db23719d2?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$95.00",
    "duration" : "8 hours",
    "session" : "4 lessons",
    "review" : "4.5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 108,
    "name" : "Management",
    "image" : "https://images.unsplash.com/photo-1542626991-cbc4e32524cc?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$75.00",
    "duration" : "9 hours",
    "session" : "5 lessons",
    "review" : "4.5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum may be used as a placeholder before the final copy is available.",
  }
];

List myProgressCourses = [
  {
    "id" : 100,
    "name" : "UI/UX Design",
    "image" : "https://images.unsplash.com/photo-1596638787647-904d822d751e?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$110.00",
    "duration" : "10 hours",
    "session" : "6 lessons",
    "progress" : "4 lessons",
    "completed" : "2 lessons",
    "complete_percent" : 0.33,
    "review" : "4.5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 105,
    "name" : "Painting",
    "image" : "https://images.unsplash.com/photo-1596548438137-d51ea5c83ca5?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$65.00",
    "duration" : "12 hours",
    "session" : "10 lessons",
    "progress" : "3 lessons",
    "completed" : "7 lessons",
    "complete_percent" : 0.7,
    "review" : "4.5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 106,
    "name" : "Mobile App Development",
    "image" : "https://images.unsplash.com/photo-1498050108023-c5249f4df085?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$135.00",
    "duration" : "30 hours",
    "session" : "10 lessons",
    "progress" : "2 lessons",
    "completed" : "8 lessons",
    "complete_percent" : 0.8,
    "review" : "4",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  },
  {
    "id" : 104,
    "name" : "Photography",
    "image" : "https://images.unsplash.com/photo-1472393365320-db77a5abbecc?ixid=MXwxMjA3fDB8MHxzZWFyY2h8MTF8fGZhc2hpb258ZW58MHx8MHw%3D&lib=rb-1.2.1&auto=format&fit=crop&w=800&q=60",
    "price" : "\$80.00",
    "duration" : "4 hours",
    "session" : "3 lessons",
    "progress" : "3 lessons",
    "completed" : "0 lessons",
    "complete_percent" : 1.0,
    "review" : "4.5",
    "is_favorited" : false,
    "description" : "In publishing and graphic design, Lorem ipsum is a placeholder text commonly used to demonstrate the visual form of a document or a typeface without relying on meaningful content. Lorem ipsum may be used as a placeholder before the final copy is available.",
  }
];
