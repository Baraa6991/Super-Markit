abstract class DeleteCenterState {}

class DeleteCenterInitial extends DeleteCenterState {}

class DeleteCenterLoading extends DeleteCenterState {}

class DeleteCenterSuccess extends DeleteCenterState {
  final String message;
  DeleteCenterSuccess({required this.message});
}

class DeleteCenterError extends DeleteCenterState {
  final String message;
  DeleteCenterError({required this.message});
}
