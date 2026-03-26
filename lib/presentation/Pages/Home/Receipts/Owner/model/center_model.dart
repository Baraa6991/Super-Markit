class OwnersResponse {
  bool successful;
  String message;
  OwnersData data;
  int statusCode;

  OwnersResponse({
    required this.successful,
    required this.message,
    required this.data,
    required this.statusCode,
  });

  factory OwnersResponse.fromJson(Map<String, dynamic> json) => OwnersResponse(
    successful: json['successful'],
    message: json['message'],
    data: OwnersData.fromJson(json['data']),
    statusCode: json['status_code'],
  );

  Map<String, dynamic> toJson() => {
    'successful': successful,
    'message': message,
    'data': data.toJson(),
    'status_code': statusCode,
  };
}

class OwnersData {
  List<Owner> owners;
  int totalPages;
  int currentPage;
  bool hasMorePages;

  OwnersData({
    required this.owners,
    required this.totalPages,
    required this.currentPage,
    required this.hasMorePages,
  });

  factory OwnersData.fromJson(Map<String, dynamic> json) => OwnersData(
    owners: List<Owner>.from(json['Owners'].map((x) => Owner.fromJson(x))),
    totalPages: json['total_pages'],
    currentPage: json['current_page'],
    hasMorePages: json['hasMorePages'],
  );

  Map<String, dynamic> toJson() => {
    'Owners': List<dynamic>.from(owners.map((x) => x.toJson())),
    'total_pages': totalPages,
    'current_page': currentPage,
    'hasMorePages': hasMorePages,
  };
}

class Owner {
  int id;
  String name;

  Owner({required this.id, required this.name});

  factory Owner.fromJson(Map<String, dynamic> json) =>
      Owner(id: json['id'], name: json['name']);

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}
