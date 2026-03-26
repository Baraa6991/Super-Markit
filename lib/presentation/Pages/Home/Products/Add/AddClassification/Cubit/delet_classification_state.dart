abstract class DeletClassificationState {}

class DeletClassificationInitial extends DeletClassificationState {}

class DeletClassificationLoading extends DeletClassificationState {}

class DeletClassificationSuccess extends DeletClassificationState {
  final String message;
  DeletClassificationSuccess({required this.message});
}

class DeletClassificationError extends DeletClassificationState {
  final String message;
  DeletClassificationError({required this.message});
}
