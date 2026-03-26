
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/model/center_model.dart';

abstract class GetCenterState {}

class CenterInitial extends GetCenterState {}

class CenterLoading extends GetCenterState {}

class CenterSuccess extends GetCenterState {
  final List<Owner> owner;
  CenterSuccess(this.owner);
}

class CenterError extends GetCenterState {
  final String message;
  CenterError(this.message);
}