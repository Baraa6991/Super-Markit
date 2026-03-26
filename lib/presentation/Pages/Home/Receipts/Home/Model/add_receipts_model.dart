class AddReceiptResponse {
  final bool successful;
  final String message;
  final ReceiptData? data;
  final int statusCode;

  AddReceiptResponse({
    required this.successful,
    required this.message,
    required this.data,
    required this.statusCode,
  });

  factory AddReceiptResponse.fromJson(Map<String, dynamic> json) {
    return AddReceiptResponse(
      successful: json['successful'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? ReceiptData.fromJson(json['data']) : null,
      statusCode: json['status_code'] ?? 0,
    );
  }
}

class ReceiptData {
  final Receipt? receipt;

  ReceiptData({this.receipt});

  factory ReceiptData.fromJson(Map<String, dynamic> json) {
    return ReceiptData(
      receipt:
          json['receipt'] != null ? Receipt.fromJson(json['receipt']) : null,
    );
  }
}

class Receipt {
  final int id;

  Receipt({required this.id});

  factory Receipt.fromJson(Map<String, dynamic> json) {
    return Receipt(id: json['id'] ?? 0);
  }
}
