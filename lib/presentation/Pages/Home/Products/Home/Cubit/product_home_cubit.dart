import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/Apis/dio_helper.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Home/Cubit/product_home_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Home/Model/product_home_model.dart';

class ProductHomeCubit extends Cubit<ProductHomeState> {
  ProductHomeCubit() : super(ProductHomeInitial());

  int _currentPage = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  final List<Product> _allProducts = [];

  bool get canLoadMore => _hasMore && !_isLoading;
  bool get isLoading => _isLoading;

  Future<void> fetchAllProducts({bool reset = false}) async {
    if (_isLoading) return;
    if (!_hasMore && !reset) return;

    _isLoading = true;

    if (reset) {
      _currentPage = 1;
      _hasMore = true;
      _allProducts.clear();
      emit(ProductHomeLoading());
    } else {
      emit(ProductHomePaginationLoading(
        products: List<Product>.from(_allProducts),
      ));
    }

    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(ProductHomeError(masseg: '⚠️ المستخدم غير مصادق عليه. يرجى تسجيل الدخول.'));
        return;
      }

      print("🔹 Fetching page $_currentPage ...");

      final response = await DioHelper.getData(
        url: Urls.getAllProductHome(),
        query: {'page': _currentPage, 'items': 20},
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print("🔹 Response: ${response.data}");

      if (response.statusCode == 200 && response.data['successful'] == true) {
        final productHome = ProductResponse.fromJson(response.data);

        final List<Product> newProducts = productHome.data;
        final hasMorePages = response.data['data']['hasMorePages'] ?? false;

        if (newProducts.isEmpty) {
          _hasMore = false;
        } else {
          _allProducts.addAll(newProducts);
          _currentPage++;
          _hasMore = hasMorePages;
        }

        emit(ProductHomeSuccess(
          productResponse: ProductResponse(
            successful: true,
            message: _translateMessage(productHome.message),
            data: List<Product>.from(_allProducts),
            statusCode: productHome.statusCode,
          ),
        ));
      } else {
        final message = response.data['message'] ?? 'Unknown error';
        emit(ProductHomeError(masseg: _translateMessage(message)));
      }
    } on DioException catch (e) {
      print("❌ DioException: ${e.message}");
      if (e.response != null) {
        final message = e.response?.data['message'] ?? 'Request failed';
        emit(ProductHomeError(masseg: _translateMessage(message)));
      } else {
        emit(ProductHomeError(masseg: '❌ خطأ في الاتصال: ${e.message}'));
      }
    } catch (e) {
      print("❌ Unknown error: $e");
      emit(ProductHomeError(masseg: 'حدث خطأ غير متوقع: $e'));
    } finally {
      _isLoading = false;
    }
  }

  /// 🧩 دالة لترجمة رسائل الـ API إلى اللغة العربية
  String _translateMessage(String msg) {
    switch (msg) {
      case 'Products retrieved successfully':
        return '✅ تم جلب المنتجات بنجاح';
      case 'Invalid token':
        return '⚠️ الرمز المميز غير صالح، يرجى تسجيل الدخول مجددًا.';
      case 'Product Not Found':
        return '❌ لم يتم العثور على المنتج.';
      default:
        return msg.isNotEmpty ? msg : '⚠️ حدث خطأ غير متوقع أثناء تحميل المنتجات.';
    }
  }
}
