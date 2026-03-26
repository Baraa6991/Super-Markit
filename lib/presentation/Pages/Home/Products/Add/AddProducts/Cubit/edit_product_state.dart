abstract class EditProductState {}

class EditProductInitial extends EditProductState {}

class EditProductLoading extends EditProductState {}

class EditProductSuccess extends EditProductState {
  final String message;
  EditProductSuccess({required this.message});
}

class EditProductError extends EditProductState {
  final String message;
  EditProductError({required this.message});
}
