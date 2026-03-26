abstract class AddPaymentState {}

class AddPaymentInitial extends AddPaymentState {}

class AddPaymentLoading extends AddPaymentState {}

class AddPaymentSuccess extends AddPaymentState {
  final String message;
  AddPaymentSuccess(this.message);
}

class AddPaymentError extends AddPaymentState {
  final String error;
  AddPaymentError(this.error);
}