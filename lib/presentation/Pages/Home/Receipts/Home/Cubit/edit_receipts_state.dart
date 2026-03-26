abstract class EditReceiptsState {}

class EditReceiptsInitial extends EditReceiptsState {}

class EditReceiptsLoading extends EditReceiptsState {}

class EditReceiptsSuccess extends EditReceiptsState {
  final String message;
  EditReceiptsSuccess({required this.message});
}

class EditReceiptsError extends EditReceiptsState {
  final String message;
  EditReceiptsError({required this.message});
}
