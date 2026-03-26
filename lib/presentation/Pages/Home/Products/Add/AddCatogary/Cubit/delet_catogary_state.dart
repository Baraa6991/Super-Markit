abstract class DeleteCategoryState {}

class DeleteCategoryInitial extends DeleteCategoryState {}

class DeleteCategoryLoading extends DeleteCategoryState {}

class DeleteCategorySuccess extends DeleteCategoryState {
  final String message;
  DeleteCategorySuccess({required this.message});
}

class DeleteCategoryError extends DeleteCategoryState {
  final String message;
  DeleteCategoryError({required this.message});
}
