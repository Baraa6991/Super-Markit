class ClassificationResponse {
  final bool successful;
  final String message;
  final ClassificationData data;
  final int statusCode;

  ClassificationResponse({
    required this.successful,
    required this.message,
    required this.data,
    required this.statusCode,
  });

  factory ClassificationResponse.fromJson(Map<String, dynamic> json) {
    return ClassificationResponse(
      successful: json['successful'] ?? false,
      message: json['message'] ?? '',
      data: ClassificationData.fromJson(json['data']),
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

class ClassificationData {
  final List<Classification> classifications;
  final int totalPages;
  final int currentPage;
  final bool hasMorePages;

  ClassificationData({
    required this.classifications,
    required this.totalPages,
    required this.currentPage,
    required this.hasMorePages,
  });

  factory ClassificationData.fromJson(Map<String, dynamic> json) {
    return ClassificationData(
      classifications: (json['Classifications'] as List)
          .map((e) => Classification.fromJson(e))
          .toList(),
      totalPages: json['total_pages'] ?? 0,
      currentPage: json['current_page'] ?? 0,
      hasMorePages: json['hasMorePages'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "Classifications": classifications.map((e) => e.toJson()).toList(),
      "total_pages": totalPages,
      "current_page": currentPage,
      "hasMorePages": hasMorePages,
    };
  }
}

class Classification {
  final int id;
  final String name;

  Classification({
    required this.id,
    required this.name,
  });

  factory Classification.fromJson(Map<String, dynamic> json) {
    return Classification(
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
