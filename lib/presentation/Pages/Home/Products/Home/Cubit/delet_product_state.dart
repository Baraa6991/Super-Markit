abstract class DeletProductState {}

class DeletProductInitial extends DeletProductState {}

class DeletProductLoading extends DeletProductState {}

class DeletProductSuccess extends DeletProductState {
  final String message;
  DeletProductSuccess({required this.message});
}

class DeletProductError extends DeletProductState {
  final String message;
  DeletProductError({required this.message});
}
