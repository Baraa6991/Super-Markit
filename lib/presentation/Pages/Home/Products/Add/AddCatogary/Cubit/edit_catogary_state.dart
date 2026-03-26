abstract class EditCatogaryState {}

class EditCatogaryInitial extends EditCatogaryState {}

class EditCatogaryLoading extends EditCatogaryState {}

class EditCatogarySuccess extends EditCatogaryState {
  final String message;
  EditCatogarySuccess({required this.message});
}

class EditCatogaryError extends EditCatogaryState {
  final String message;
  EditCatogaryError({required this.message});
}
