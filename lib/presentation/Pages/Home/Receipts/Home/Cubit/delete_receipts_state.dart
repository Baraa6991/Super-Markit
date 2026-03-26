abstract class DeleteReceiptsState {}

class DeleteReceiptsInitial extends DeleteReceiptsState {}

class DeleteReceiptsLoading extends DeleteReceiptsState {}

class DeleteReceiptsSuccess extends DeleteReceiptsState {
  final String message;
  DeleteReceiptsSuccess({required this.message});
}

class DeleteReceiptsError extends DeleteReceiptsState {
  final String message;
  DeleteReceiptsError({required this.message});
}
