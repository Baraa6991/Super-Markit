import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Model/receipts_model.dart';

abstract class ReceiptsState {}

class ReceiptsInitial extends ReceiptsState {}

class ReceiptsLoading extends ReceiptsState {} // اللودنغ الأول

class ReceiptsPaginationLoading extends ReceiptsState {
  final List<Receipt> receipts;
  ReceiptsPaginationLoading({required this.receipts});
}

class ReceiptsSuccess extends ReceiptsState {
  final ReceiptResponse receiptResponse;
  ReceiptsSuccess({required this.receiptResponse});
}

class ReceiptDetailsLoaded extends ReceiptsState {
  final Receipt receipt;
  ReceiptDetailsLoaded(this.receipt);
}

class ReceiptsError extends ReceiptsState {
  final String masseg;
  ReceiptsError({required this.masseg});
}

