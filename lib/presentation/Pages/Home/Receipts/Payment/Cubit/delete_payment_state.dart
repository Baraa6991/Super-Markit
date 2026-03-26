abstract class DeletPaymentState {}

class DeletPaymentInitial extends DeletPaymentState {}

class DeletPaymentLoading extends DeletPaymentState {}

class DeletPaymentSuccess extends DeletPaymentState {
  final String message;
  DeletPaymentSuccess({required this.message});
}

class DeletPaymentError extends DeletPaymentState {
  final String message;
  DeletPaymentError({required this.message});
}
