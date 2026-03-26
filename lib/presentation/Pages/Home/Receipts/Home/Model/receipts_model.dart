class ReceiptResponse {
  final bool successful;
  final String message;
  final ReceiptData? data;
  final int statusCode;

  ReceiptResponse({
    required this.successful,
    required this.message,
    required this.data,
    required this.statusCode,
  });

  factory ReceiptResponse.fromJson(Map<String, dynamic> json) {
    return ReceiptResponse(
      successful: json['successful'] == true,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null ? ReceiptData.fromJson(json['data']) : null,
      statusCode: (json['status_code'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        "successful": successful,
        "message": message,
        "data": data?.toJson(),
        "status_code": statusCode,
      };
}

class ReceiptData {
  final List<Receipt> receipts;
  final int totalPages;
  final int currentPage;
  final bool hasMorePages;

  ReceiptData({
    required this.receipts,
    required this.totalPages,
    required this.currentPage,
    required this.hasMorePages,
  });

  factory ReceiptData.fromJson(Map<String, dynamic> json) {
    final list = (json['receipts'] as List?) ?? const [];
    return ReceiptData(
      receipts: list.map((e) => Receipt.fromJson(e as Map<String, dynamic>)).toList(),
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 0,
      currentPage: (json['current_page'] as num?)?.toInt() ?? 0,
      hasMorePages: json['hasMorePages'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        "receipts": receipts.map((e) => e.toJson()).toList(),
        "total_pages": totalPages,
        "current_page": currentPage,
        "hasMorePages": hasMorePages,
      };
}

class Receipt {
  final int id;
  final int totalPrice;
  final int? remainingPrice;
  final String nameOfCenter;
  final String paymentWay;
  final String receiptDateTime;
  final List<ReceiptPayment> receiptPayments;
  final List<ReceiptImage> images;

  Receipt({
    required this.id,
    required this.totalPrice,
    this.remainingPrice,
    required this.nameOfCenter,
    required this.paymentWay,
    required this.receiptDateTime,
    required this.receiptPayments,
    required this.images,
  });

  factory Receipt.fromJson(Map<String, dynamic> json) {
    final payments = (json['receipt_payments'] as List?) ?? const [];
    final imgs = (json['images'] as List?) ?? const [];

    return Receipt(
      id: (json['id'] as num?)?.toInt() ?? (json['receipt_id'] as num?)?.toInt() ?? 0,
      totalPrice: (json['total_price'] as num?)?.toInt() ?? 0,
      remainingPrice: (json['remaining_price'] as num?)?.toInt(),
      nameOfCenter: json['name_of_center']?.toString() ?? '',
      paymentWay: json['payment_way']?.toString() ?? '',
      receiptDateTime: json['receipt_dateTime']?.toString() ?? '',
      receiptPayments: payments.map((e) => ReceiptPayment.fromJson(e as Map<String, dynamic>)).toList(),
      images: imgs.map((e) => ReceiptImage.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "total_price": totalPrice,
        if (remainingPrice != null) "remaining_price": remainingPrice,
        "name_of_center": nameOfCenter,
        "payment_way": paymentWay,
        "receipt_dateTime": receiptDateTime,
        "receipt_payments": receiptPayments.map((e) => e.toJson()).toList(),
        "images": images.map((e) => e.toJson()).toList(),
      };
}

class ReceiptPayment {
  final int id;
  final int paidAmount;
  final String paidAt;

  ReceiptPayment({
    required this.id,
    required this.paidAmount,
    required this.paidAt,
  });

  factory ReceiptPayment.fromJson(Map<String, dynamic> json) {
    return ReceiptPayment(
      id: (json['id'] as num?)?.toInt() ?? 0,
      paidAmount: (json['paid_amount'] as num?)?.toInt() ?? 0,
      paidAt: json['paid_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() =>
      {"id": id, "paid_amount": paidAmount, "paid_at": paidAt};
}

class ReceiptImage {
  final int id;
  final String? image;

  ReceiptImage({required this.id, required this.image});

  factory ReceiptImage.fromJson(Map<String, dynamic> json) {
    return ReceiptImage(
      id: (json['id'] as num?)?.toInt() ?? 0,
      image: json['image']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {"id": id, "image": image};
}
