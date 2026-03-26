import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/add_product_state.dart';

class AddProductCubit extends Cubit<AddProductState> {
  AddProductCubit() : super(AddProductInitial());

  Future<void> addProduct({
    required String name,
    required int oldPrice,
    required int currentPrice,
    required int quantity,
    String? categoryName,
    int? categoryId,
    String? classificationName,
    int? classificationId,
    String? imagePath,
  }) async {
    emit(AddProductLoading());

    try {
      print("🔹 Preparing form data...");

      final formData = FormData.fromMap({
        'name': name,
        'old_price': oldPrice,
        'current_price': currentPrice,
        'quantity': quantity,
        if (categoryName != null) 'category_name': categoryName,
        if (categoryId != null) 'category_id': categoryId,
        if (classificationName != null) 'classification_name': classificationName,
        if (classificationId != null) 'classification_id': classificationId,
        if (imagePath != null && imagePath.isNotEmpty)
          'image': await MultipartFile.fromFile(imagePath),
      });

      final token = AppSharedPreferences.getToken;
      print("🔑 Got token: $token");

      if (token.isEmpty) {
        emit(AddProductError(masseg: '⚠️ المستخدم غير مصادق عليه، يرجى تسجيل الدخول.'));
        return;
      }

      print("🔹 Sending POST request to ${Urls.addProduct}");
      final response = await Dio().post(
        Urls.addProduct,
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      print("📡 Response data: ${response.data}");

      final message = response.data['message'] ?? '';
      final data = response.data['data'];

      if (response.statusCode == 200 && response.data['successful'] == true) {
        emit(AddProductSuccess(
          message: _translateMessage(message),
        ));
      } else {
        // إذا كانت البيانات تحتوي على تفاصيل الأخطاء
        if (response.data['data'] is Map && response.data['message'] == 'Validation failed') {
          final errors = response.data['data'] as Map<String, dynamic>;
          String allErrors = errors.values.join('\n');
          emit(AddProductError(masseg: _translateMessage(allErrors)));
        } else {
          emit(AddProductError(masseg: _translateMessage(message)));
        }
      }
    } on DioException catch (e) {
      final msg = e.response?.data['message'] ?? 'Network error: ${e.message}';
      emit(AddProductError(masseg: _translateMessage(msg)));
    } catch (e) {
      emit(AddProductError(masseg: 'حدث خطأ غير متوقع أثناء إضافة المنتج.'));
    }
  }

  /// 🧩 ترجمة رسائل السيرفر للعربية
  String _translateMessage(String msg) {
    switch (msg) {
      case 'Product Created Successfully!':
        return '✅ تم إنشاء المنتج بنجاح!';
      case 'Product Updated successfully!':
        return '✅ تم تعديل المنتج بنجاح!';
      case 'Validation failed':
        return '⚠️ التحقق من البيانات فشل، يرجى التأكد من إدخال الحقول بشكل صحيح.';
      case 'Invalid token':
        return '⚠️ الرمز المميز غير صالح، يرجى تسجيل الدخول مجددًا.';
      case 'Product Not Found':
        return '❌ لم يتم العثور على المنتج.';
      case 'You are not authorized to update this product.':
        return '🚫 لا تملك صلاحية لتعديل هذا المنتج.';
      default:
        return msg.isNotEmpty ? msg : '⚠️ حدث خطأ غير متوقع أثناء إضافة المنتج.';
    }
  }
}
