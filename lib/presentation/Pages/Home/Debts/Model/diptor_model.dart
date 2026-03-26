import 'dart:convert';

class DebtorsResponse {
  final bool successful;
  final String message;
  final DebtorsData data;
  final int statusCode;

  DebtorsResponse({
    required this.successful,
    required this.message,
    required this.data,
    required this.statusCode,
  });

  factory DebtorsResponse.fromMap(Map<String, dynamic> map) {
    return DebtorsResponse(
      successful: map['successful'] ?? false,
      message: map['message'] ?? '',
      data: DebtorsData.fromMap(map['data'] ?? {}),
      statusCode: map['status_code'] ?? 0,
    );
  }

  factory DebtorsResponse.fromJson(String source) =>
      DebtorsResponse.fromMap(json.decode(source));

  Map<String, dynamic> toMap() {
    return {
      'successful': successful,
      'message': message,
      'data': data.toMap(),
      'status_code': statusCode,
    };
  }

  String toJson() => json.encode(toMap());
}

class DebtorsData {
  final List<Debtor> debtors;
  final int totalPages;
  final int currentPage;
  final bool hasMorePages;

  DebtorsData({
    required this.debtors,
    required this.totalPages,
    required this.currentPage,
    required this.hasMorePages,
  });

  factory DebtorsData.fromMap(Map<String, dynamic> map) {
    return DebtorsData(
      debtors: map['debtors'] != null
          ? List<Debtor>.from(
              (map['debtors'] as List).map((x) => Debtor.fromMap(x)))
          : [],
      totalPages: map['total_pages'] ?? 0,
      currentPage: map['current_page'] ?? 0,
      hasMorePages: map['hasMorePages'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'debtors': debtors.map((d) => d.toMap()).toList(),
      'total_pages': totalPages,
      'current_page': currentPage,
      'hasMorePages': hasMorePages,
    };
  }
}

class Debtor {
  final int id;
  final String name;
  final bool isBlocked;
  final String totalPrice;
  final Debts debts;

  Debtor({
    required this.id,
    required this.name,
    required this.isBlocked,
    required this.totalPrice,
    required this.debts,
  });

  factory Debtor.fromMap(Map<String, dynamic> map) {
    final dynamic tp = map['total_price'];
    final String totalPriceString = tp == null ? '0' : tp.toString();

    return Debtor(
      id: map['id'] ?? 0,
      name: map['name'] ?? '',
      isBlocked: (map['is_blocked'] == 1 || map['is_blocked'] == true),
      totalPrice: totalPriceString,
      debts: Debts.fromMap(map['debts'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'is_blocked': isBlocked ? 1 : 0,
      'total_price': totalPrice,
      'debts': debts.toMap(),
    };
  }
}

class Debts {
  final List<DebtItem> data;
  final Pagination pagination;

  Debts({
    required this.data,
    required this.pagination,
  });

  factory Debts.fromMap(Map<String, dynamic> map) {
    return Debts(
      data: map['data'] != null
          ? List<DebtItem>.from(
              (map['data'] as List).map((x) => DebtItem.fromMap(x)))
          : [],
      pagination: Pagination.fromMap(map['pagination'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'data': data.map((d) => d.toMap()).toList(),
      'pagination': pagination.toMap(),
    };
  }
}

class DebtItem {
  final int id;
  final String description;
  final String price;
  final String createdAt;
  final String availableUntil;

  DebtItem({
    required this.id,
    required this.description,
    required this.price,
    required this.createdAt,
    required this.availableUntil,
  });

  factory DebtItem.fromMap(Map<String, dynamic> map) {
    final dynamic priceValue = map['price'];
    final String priceString = priceValue == null ? '0' : priceValue.toString();

    return DebtItem(
      id: map['id'] ?? 0,
      description: map['description'] ?? '',
      price: priceString,
      createdAt: map['created_at'] ?? '',
      availableUntil: map['available_until'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'description': description,
      'price': price,
      'created_at': createdAt,
      'available_until': availableUntil,
    };
  }
}

class Pagination {
  final int totalPages;
  final int currentPage;
  final bool hasMorePages;
  final int totalItems;

  Pagination({
    required this.totalPages,
    required this.currentPage,
    required this.hasMorePages,
    required this.totalItems,
  });

  factory Pagination.fromMap(Map<String, dynamic> map) {
    return Pagination(
      totalPages: map['total_pages'] ?? 0,
      currentPage: map['current_page'] ?? 0,
      hasMorePages: map['hasMorePages'] ?? false,
      totalItems: map['total_items'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'total_pages': totalPages,
      'current_page': currentPage,
      'hasMorePages': hasMorePages,
      'total_items': totalItems,
    };
  }
}
