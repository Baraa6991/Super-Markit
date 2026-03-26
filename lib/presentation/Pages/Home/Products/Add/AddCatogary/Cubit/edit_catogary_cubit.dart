import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/edit_catogary_state.dart';

class EditCatogaryCubit extends Cubit<EditCatogaryState> {
  EditCatogaryCubit() : super(EditCatogaryInitial());

  /// ✏️ تعديل فئة موجودة
  Future<void> editCatogary({required int id, required String newName}) async {
    emit(EditCatogaryLoading());

    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(EditCatogaryError(message: '⚠️ المستخدم غير مسجّل الدخول.'));
        return;
      }

      print("🔹 إرسال طلب تعديل إلى: ${Urls.editCatogary(id)} باسم جديد: $newName");

      final response = await Dio().put(
        Urls.editCatogary(id),
        data: {
          "name": newName,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/x-www-form-urlencoded',
          },
        ),
      );

      print("📩 كود الاستجابة: ${response.statusCode}");
      print("📦 بيانات الاستجابة: ${response.data}");

      final message = response.data['message'] ?? '';

      if (response.statusCode == 200 && response.data['successful'] == true) {
        emit(EditCatogarySuccess(message: translateEditMessage(message)));
      } else {
        emit(EditCatogaryError(message: translateEditMessage(message)));
      }
    } on DioException catch (e) {
      print("❌ DioException: $e");

      final msg = e.response?.data['message'] ?? 'خطأ في الاتصال بالخادم.';
      emit(EditCatogaryError(message: translateEditMessage(msg)));
    } catch (e) {
      print("❌ استثناء غير معروف: $e");
      emit(EditCatogaryError(message: 'حدث خطأ غير متوقع أثناء تعديل الفئة.'));
    }
  }

  /// 🧠 دالة لترجمة رسائل السيرفر إلى العربية
  String translateEditMessage(String msg) {
    switch (msg) {
      case 'Category updated successfully!':
        return '✅ تم تعديل الفئة بنجاح!';
      case 'The name has already been taken.':
        return '⚠️ هذا الاسم مستخدم بالفعل لفئة أخرى.';
      case 'Invalid token':
        return '❌ الرمز المميز غير صالح، يرجى تسجيل الدخول مجددًا.';
      case 'Category Not Found':
        return '⚠️ لم يتم العثور على الفئة المطلوبة.';
      default:
        return msg.isNotEmpty
            ? msg
            : 'حدث خطأ غير متوقع أثناء تنفيذ العملية.';
    }
  }
}
