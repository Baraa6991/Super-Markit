import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/delet_catogary_state.dart';

class DeleteCategoryCubit extends Cubit<DeleteCategoryState> {
  DeleteCategoryCubit() : super(DeleteCategoryInitial());

  /// 🗑️ حذف فئة (تصنيف منتج)
  Future<void> deleteCategory({required int id}) async {
    emit(DeleteCategoryLoading());

    try {
      final token = AppSharedPreferences.getToken;
      print("🔹 استخدام التوكن: $token");

      if (token.isEmpty) {
        emit(DeleteCategoryError(message: '⚠️ المستخدم غير مسجّل الدخول.'));
        return;
      }

      print("🔹 إرسال طلب الحذف إلى: ${Urls.deletCatogary(id)}");

      final response = await Dio().delete(
        Urls.deletCatogary(id),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      print("📩 كود الاستجابة: ${response.statusCode}");
      print("📦 بيانات الاستجابة: ${response.data}");

      final message = response.data['message'] ?? '';

      if (response.statusCode == 200 && response.data['successful'] == true) {
        emit(DeleteCategorySuccess(message: translateDeleteMessage(message)));
      } else {
        emit(DeleteCategoryError(message: translateDeleteMessage(message)));
      }
    } on DioException catch (e) {
      print("❌ DioException: $e");

      final msg = e.response?.data['message'] ?? 'خطأ في الاتصال بالخادم.';
      emit(DeleteCategoryError(message: translateDeleteMessage(msg)));
    } catch (e) {
      print("❌ استثناء غير معروف: $e");
      emit(DeleteCategoryError(message: 'حدث خطأ غير متوقع أثناء حذف الفئة.'));
    }
  }

  /// 🧠 دالة لترجمة رسائل السيرفر إلى اللغة العربية
  String translateDeleteMessage(String msg) {
    switch (msg) {
      case 'Invalid token':
        return '❌ الرمز المميز غير صالح، يرجى تسجيل الدخول مجددًا.';
      case 'Category Not Found':
        return '⚠️ لم يتم العثور على الفئة المطلوبة.';
      case 'You are not authorized to delete this Category. It has associated Products.':
        return '🚫 لا يمكنك حذف هذه الفئة لأنها تحتوي على منتجات مرتبطة بها.';
      case 'Category deleted successfully!':
        return '✅ تم حذف الفئة بنجاح!';
      default:
        return msg.isNotEmpty
            ? msg
            : 'حدث خطأ غير متوقع أثناء تنفيذ العملية.';
    }
  }
}
