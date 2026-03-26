abstract class AddProductState {}

class AddProductInitial extends AddProductState {}

class AddProductLoading extends AddProductState {}

class AddProductSuccess extends AddProductState {
  final String message;
  AddProductSuccess({required this.message});
}

class AddProductError extends AddProductState {
  final String masseg;
  AddProductError({required this.masseg});
}
