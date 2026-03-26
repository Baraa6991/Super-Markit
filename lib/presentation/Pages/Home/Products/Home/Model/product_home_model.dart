class ProductResponse {
  final bool successful;
  final String message;
  final List<Product> data;
  final int statusCode;

  ProductResponse({
    required this.successful,
    required this.message,
    required this.data,
    required this.statusCode,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    List<Product> products = [];

    // التعديل: استخدام 'Products' بدلاً من 'products'
    if (json['data']?['Products'] != null) {
      products =
          (json['data']['Products'] as List)
              .map((e) => Product.fromJson(e))
              .toList();
    }
    // يمكنك حذف الجزء الخاص بالمنتج الواحد إذا لم يكن مطلوباً

    return ProductResponse(
      successful: json['successful'] ?? false,
      message: json['message'] ?? '',
      data: products,
      statusCode: json['status_code'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'successful': successful,
      'message': message,
      'data': {'products': data.map((e) => e.toJson()).toList()},
      'status_code': statusCode,
    };
  }
}

class Product {
  final int id;
  final String name;
  final String? image;
  final int currentPrice;
  final int oldPrice;
  final String categoryName;
  final List<Amount> amounts;

  Product({
    required this.id,
    required this.name,
    this.image,
    required this.currentPrice,
    required this.oldPrice,
    required this.categoryName,
    required this.amounts,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      image: json['image'],
      currentPrice: json['current_price'] ?? 0,
      oldPrice: json['old_price'] ?? 0,
      categoryName: json['category'] ?? '', 
      amounts:
          (json['amounts'] as List?)?.map((e) => Amount.fromJson(e)).toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'current_price': currentPrice,
      'old_price': oldPrice,
      'category_name': categoryName,
      'amounts': amounts.map((e) => e.toJson()).toList(),
    };
  }
}

class Amount {
  final Classification classification;
  final int quantity;

  Amount({required this.classification, required this.quantity});

  factory Amount.fromJson(Map<String, dynamic> json) {
    return Amount(
      classification: Classification.fromJson(json['classification']),
      quantity: json['quantity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'classification': classification.toJson(), 'quantity': quantity};
  }
}

class Classification {
  final int id;
  final String name;

  Classification({required this.id, required this.name});

  factory Classification.fromJson(Map<String, dynamic> json) {
    return Classification(id: json['id'] ?? 0, name: json['name'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }
}
