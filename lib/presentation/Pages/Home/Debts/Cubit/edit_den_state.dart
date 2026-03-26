abstract class EditDenState {}

class EditDenInitial extends EditDenState {}

class EditDenLoading extends EditDenState {}

class EditDenSuccess extends EditDenState {
  final String message;
  EditDenSuccess({required this.message});
}

class EditDenError extends EditDenState {
  final String message;
  EditDenError({required this.message});
}
