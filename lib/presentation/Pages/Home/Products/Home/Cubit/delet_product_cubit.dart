import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Home/Cubit/delet_product_state.dart';

class DeletProductCubit extends Cubit<DeletProductState> {
  DeletProductCubit() : super(DeletProductInitial());

  Future<void> deleteProduct({required int id}) async {
    emit(DeletProductLoading());

    try {
      final token = AppSharedPreferences.getToken;
      print("🔹 Using token: $token");

      if (token.isEmpty) {
        emit(DeletProductError(message: '⚠️ المستخدم غير مصادق عليه، يرجى تسجيل الدخول.'));
        return;
      }

      print("🔹 Sending DELETE request to ${Urls.deletProduct(id)}");

      final response = await Dio().delete(
        Urls.deletProduct(id),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      print("🔹 Response status: ${response.statusCode}");
      print("🔹 Response data: ${response.data}");

      final message = response.data['message'] ?? '';

      if (response.statusCode == 200 && response.data['successful'] == true) {
        emit(DeletProductSuccess(message: _translateMessage(message)));
      } else {
        emit(
          DeletProductError(
            message: _translateMessage(message),
          ),
        );
      }
    } on DioException catch (e) {
      print("❌ DioException caught: $e");
      if (e.response != null) {
        print("🔹 DioException response data: ${e.response?.data}");
        print("🔹 DioException status code: ${e.response?.statusCode}");
      }

      final errorMessage = e.response?.data['message'] ?? 'Network error: ${e.message}';
      emit(DeletProductError(message: _translateMessage(errorMessage)));
    } catch (e) {
      print("❌ Unknown exception: $e");
      emit(DeletProductError(message: 'حدث خطأ غير متوقع أثناء حذف المنتج.'));
    }
  }

  /// 🧩 دالة ترجمة رسائل السيرفر إلى اللغة العربية
  String _translateMessage(String msg) {
    switch (msg) {
      case 'Product deleted successfully!':
        return '✅ تم حذف المنتج بنجاح!';
      case 'Product Not Found':
        return '❌ لم يتم العثور على المنتج.';
      case 'You are not authorized to delete this Product.':
        return '🚫 لا تملك صلاحية لحذف هذا المنتج.';
      case 'Invalid token':
        return '⚠️ الرمز المميز غير صالح، يرجى تسجيل الدخول مجددًا.';
      default:
        return msg.isNotEmpty ? msg : '⚠️ حدث خطأ غير متوقع أثناء حذف المنتج.';
    }
  }
}
