abstract class EditCenterState {}

class EditCenterInitial extends EditCenterState {}

class EditCenterLoading extends EditCenterState {}

class EditCenterSuccess extends EditCenterState {
  final String message;
  EditCenterSuccess({required this.message});
}

class EditCenterError extends EditCenterState {
  final String message;
  EditCenterError({required this.message});
}
