import 'package:supermarkit/presentation/Pages/Home/Debts/Model/diptor_model.dart';

abstract class DiptorState {}

class DiptorInitial extends DiptorState {}

class DiptorLoading extends DiptorState {} // أول تحميل

class DiptorPaginationLoading extends DiptorState {
  final List<Debtor> debtors;
  DiptorPaginationLoading({required this.debtors});
}

class DiptorSuccess extends DiptorState {
  final DebtorsResponse debtorsResponse;
  DiptorSuccess({required this.debtorsResponse});
}

class DiptorError extends DiptorState {
  final String masseg;
  DiptorError({required this.masseg});
}
