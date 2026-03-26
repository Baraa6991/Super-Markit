abstract class DeleteDenState {}

class DeleteDenInitial extends DeleteDenState {}

class DeleteDenLoading extends DeleteDenState {}

class DeleteDenSuccess extends DeleteDenState {
  final String message;
  DeleteDenSuccess({required this.message});
}

class DeleteDenError extends DeleteDenState {
  final String message;
  DeleteDenError({required this.message});
}
