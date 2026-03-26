abstract class DeleteDebtoreState {}

class DeleteDebtoreInitial extends DeleteDebtoreState {}

class DeleteDebtoreLoading extends DeleteDebtoreState {}

class DeleteDebtoreSuccess extends DeleteDebtoreState {
  final String message;
  DeleteDebtoreSuccess({required this.message});
}

class DeleteDebtoreError extends DeleteDebtoreState {
  final String message;
  DeleteDebtoreError({required this.message});
}
