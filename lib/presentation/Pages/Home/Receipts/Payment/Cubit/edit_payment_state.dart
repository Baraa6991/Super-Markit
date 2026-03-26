abstract class UpdatePaymentState {}

class UpdatePaymentInitial extends UpdatePaymentState {}

class UpdatePaymentLoading extends UpdatePaymentState {}

class UpdatePaymentSuccess extends UpdatePaymentState {
  final String message;
  UpdatePaymentSuccess(this.message);
}

class UpdatePaymentError extends UpdatePaymentState {
  final String error;
  UpdatePaymentError(this.error);
}
