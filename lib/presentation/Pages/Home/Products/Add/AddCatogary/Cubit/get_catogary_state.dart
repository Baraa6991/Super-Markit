import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Model/catogary_model.dart';

abstract class CategoryState {}

class CategoryInitial extends CategoryState {}

class CategoryLoading extends CategoryState {}

class CategorySuccess extends CategoryState {
  final List<Category> categories;
  CategorySuccess(this.categories);
}

class CategoryError extends CategoryState {
  final String message;
  CategoryError(this.message);
}