class CategoryResponse {
  final bool successful;
  final String message;
  final Data data;
  final int statusCode;

  CategoryResponse({
    required this.successful,
    required this.message,
    required this.data,
    required this.statusCode,
  });

  factory CategoryResponse.fromJson(Map<String, dynamic> json) {
    return CategoryResponse(
      successful: json['successful'] ?? false,
      message: json['message'] ?? '',
      data: Data.fromJson(json['data']),
      statusCode: json['status_code'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "successful": successful,
      "message": message,
      "data": data.toJson(),
      "status_code": statusCode,
    };
  }
}

class Data {
  final List<Category> categories;
  final int totalPages;
  final int currentPage;
  final bool hasMorePages;

  Data({
    required this.categories,
    required this.totalPages,
    required this.currentPage,
    required this.hasMorePages,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      categories: (json['Categories'] as List)
          .map((e) => Category.fromJson(e))
          .toList(),
      totalPages: json['total_pages'] ?? 0,
      currentPage: json['current_page'] ?? 0,
      hasMorePages: json['hasMorePages'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "Categories": categories.map((e) => e.toJson()).toList(),
      "total_pages": totalPages,
      "current_page": currentPage,
      "hasMorePages": hasMorePages,
    };
  }
}

class Category {
  final int id;
  final String name;

  Category({
    required this.id,
    required this.name,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
    };
  }
}
