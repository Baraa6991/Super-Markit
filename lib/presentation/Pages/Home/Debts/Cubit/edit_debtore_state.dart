abstract class EditDebtoreState {}

class EditDebtoreInitial extends EditDebtoreState {}

class EditDebtoreLoading extends EditDebtoreState {}

class EditDebtoreSuccess extends EditDebtoreState {
  final String message;
  EditDebtoreSuccess({required this.message});
}

class EditDebtoreError extends EditDebtoreState {
  final String message;
  EditDebtoreError({required this.message});
}
