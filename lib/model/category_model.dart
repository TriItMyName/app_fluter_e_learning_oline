
class Category {
  final int? id;
  final String categoryName;
  final int? parentCategoryId;

  Category({
    this.id,
    required this.categoryName,
    this.parentCategoryId,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    final idVal = json['CategoryID'] ?? json['id'] ?? json['categoryId'];
    final int? id = idVal == null ? null : int.tryParse(idVal.toString());

    final parentIdVal = json['ParentCategoryID'] ?? json['parentCategoryId'];
    final int? parentCategoryId = parentIdVal == null ? null : int.tryParse(parentIdVal.toString());

    return Category(
      id: id,
      categoryName: (json['CategoryName'] ?? json['categoryName'] ?? '').toString(),
      parentCategoryId: parentCategoryId,
    );
  }

  Map<String, dynamic> toJson({bool forBackend = true}) {
    final map = <String, dynamic>{
      if (forBackend && id != null) 'CategoryID': id,
      'CategoryName': categoryName,
      if (parentCategoryId != null) 'ParentCategoryID': parentCategoryId,
    };
    return map;
  }

  Category copyWith({
    int? id,
    String? categoryName,
    int? parentCategoryId,
  }) {
    return Category(
      id: id ?? this.id,
      categoryName: categoryName ?? this.categoryName,
      parentCategoryId: parentCategoryId ?? this.parentCategoryId,
    );
  }

  @override
  String toString() =>
      'Category(id: $id, categoryName: $categoryName, parentCategoryId: $parentCategoryId)';
}
