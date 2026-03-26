import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Model/classification_model.dart';

abstract class GetClassificationState {}

class GetClassificationInitial extends GetClassificationState {}

class GetClassificationLoading extends GetClassificationState {}

class GetClassificationSuccess extends GetClassificationState {
  final List<Classification> classifications;
  GetClassificationSuccess(this.classifications);
}

class GetClassificationError extends GetClassificationState {
  final String message;
  GetClassificationError(this.message);
}
