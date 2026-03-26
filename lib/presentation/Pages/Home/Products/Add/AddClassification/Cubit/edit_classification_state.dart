abstract class EditClassificationState {}

class EditClassificationInitial extends EditClassificationState {}

class EditClassificationLoading extends EditClassificationState {}

class EditClassificationSuccess extends EditClassificationState {
  final String message;
  EditClassificationSuccess({required this.message});
}

class EditClassificationError extends EditClassificationState {
  final String message;
  EditClassificationError({required this.message});
}
