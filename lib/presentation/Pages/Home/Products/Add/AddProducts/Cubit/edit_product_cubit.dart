import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/edit_product_state.dart';

class EditProductCubit extends Cubit<EditProductState> {
  EditProductCubit() : super(EditProductInitial());

  Future<void> editProduct({
    required int id,
    String? name,
    int? oldPrice,
    int? currentPrice,
    String? categoryName,
    int? categoryId,
    String? classificationName,
    int? classificationId,
    int? quantity,
    int? quantityClassificationId,
    int? oldCategoryId,
    int? newCategoryId,
    int? oldClassificationId,
    int? newClassificationId,
    String? imagePath,
  }) async {
    emit(EditProductLoading());

    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(EditProductError(message: '⚠️ المستخدم غير مصادق عليه، يرجى تسجيل الدخول.'));
        return;
      }

      final Map<String, dynamic> formDataMap = {};

      if (name != null) formDataMap['name'] = name;
      if (oldPrice != null) formDataMap['old_price'] = oldPrice;
      if (currentPrice != null) formDataMap['current_price'] = currentPrice;
      if (categoryName != null) formDataMap['category_name'] = categoryName;
      if (categoryId != null) formDataMap['category_id'] = categoryId;
      if (classificationName != null) formDataMap['classification_name'] = classificationName;
      if (classificationId != null) formDataMap['classification_id'] = classificationId;
      if (quantity != null) formDataMap['quantity'] = quantity;
      if (quantityClassificationId != null) {
        formDataMap['quantity_classification_id'] = quantityClassificationId;
      }
      if (oldCategoryId != null) formDataMap['old_category_id'] = oldCategoryId;
      if (newCategoryId != null) formDataMap['new_category_id'] = newCategoryId;
      if (oldClassificationId != null) formDataMap['old_classification_id'] = oldClassificationId;
      if (newClassificationId != null) formDataMap['new_classification_id'] = newClassificationId;
      if (imagePath != null) {
        formDataMap['image'] = await MultipartFile.fromFile(imagePath);
      }

      final formData = FormData.fromMap(formDataMap);

      print("🔹 Sending POST request to ${Urls.editProduct(id)} with data=$formDataMap");

      final response = await Dio().post(
        Urls.editProduct(id),
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      print("📡 Response data: ${response.data}");

      final message = response.data['message'] ?? '';

      if (response.statusCode == 200 && response.data['successful'] == true) {
        emit(EditProductSuccess(message: _translateMessage(message)));
      } else {
        // في حال كانت هناك أخطاء تحقق (Validation Errors)
        if (response.statusCode == 400 && response.data['data'] is Map) {
          final errors = response.data['data'] as Map<String, dynamic>;
          String allErrors = errors.values.join('\n');
          emit(EditProductError(message: _translateMessage(allErrors)));
        } else {
          emit(EditProductError(message: _translateMessage(message)));
        }
      }
    } on DioException catch (e) {
      final msg = e.response?.data['message'] ?? 'Network error: ${e.message}';
      emit(EditProductError(message: _translateMessage(msg)));
    } catch (e) {
      emit(EditProductError(message: 'حدث خطأ غير متوقع أثناء تعديل المنتج.'));
    }
  }

  /// 🧩 ترجمة رسائل السيرفر للعربية
  String _translateMessage(String msg) {
    switch (msg) {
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
        return msg.isNotEmpty ? msg : '⚠️ حدث خطأ غير متوقع أثناء تعديل المنتج.';
    }
  }
}
