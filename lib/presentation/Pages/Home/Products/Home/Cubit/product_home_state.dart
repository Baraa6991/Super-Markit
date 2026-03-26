import 'package:supermarkit/presentation/Pages/Home/Products/Home/Model/product_home_model.dart';

abstract class ProductHomeState {}

class ProductHomeInitial extends ProductHomeState {}

class ProductHomeLoading extends ProductHomeState {} 

class ProductHomePaginationLoading extends ProductHomeState {
  final List<Product> products;
  ProductHomePaginationLoading({required this.products});
}

class ProductHomeSuccess extends ProductHomeState {
  final ProductResponse productResponse;
  ProductHomeSuccess({required this.productResponse});
}

class ProductHomeError extends ProductHomeState {
  final String masseg;
  ProductHomeError({required this.masseg});
}
