abstract class AddReceiptsState {}

class AddReceiptsInitial extends AddReceiptsState {}

class AddReceiptsLoading extends AddReceiptsState {}

class AddReceiptsSuccess extends AddReceiptsState {
  final int receiptId;
  AddReceiptsSuccess(this.receiptId);
}

class AddReceiptsError extends AddReceiptsState {
  final String masseg;
  AddReceiptsError({required this.masseg});
}