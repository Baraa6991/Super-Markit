import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/edit_center_state.dart';

class EditCenterCubit extends Cubit<EditCenterState> {
  EditCenterCubit() : super(EditCenterInitial());

  Future<void> editCenter({
    required int id,
    required String newName,
  }) async {
    emit(EditCenterLoading());
    print("🛠️ بدء تعديل المالك (ID: $id, الاسم الجديد: $newName)");

    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(EditCenterError(message: '⚠️ المستخدم غير مصادق عليه.'));
        return;
      }

      final url = Urls.editCenter(id);
      print("🔹 إرسال طلب تعديل إلى: $url");

      final response = await Dio().put(
        url,
        data: {"name": newName},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/x-www-form-urlencoded',
          },
        ),
      );

      print("📩 Status: ${response.statusCode}");
      print("📩 Data: ${response.data}");

      final data = response.data;

      if (response.statusCode == 200 && data['successful'] == true) {
        emit(EditCenterSuccess(
          message: data['message'] ?? '✅ تم تعديل المالك بنجاح',
        ));
        print("✅ تمت العملية بنجاح");
      } else {
        final errorMsg = _translateMessage(data['message'] ?? 'حدث خطأ غير معروف');
        emit(EditCenterError(message: errorMsg));
      }
    } on DioException catch (e) {
      print("❌ DioException: ${e.message}");
      final msg = e.response?.data['message'] ??
          (e.message ?? 'حدث خطأ في الاتصال بالشبكة.');
      emit(EditCenterError(message: _translateMessage(msg)));
    } catch (e) {
      print("❌ استثناء غير معروف: $e");
      emit(EditCenterError(message: 'حدث خطأ غير متوقع: $e'));
    }
  }

  /// 🌍 ترجمة رسائل السيرفر إلى العربية
  String _translateMessage(String msg) {
    switch (msg) {
      case 'Invalid token':
        return '⚠️ الرمز المميز غير صالح، يرجى تسجيل الدخول مرة أخرى.';
      case 'You are not authorized to update this Owner.':
        return '🚫 ليس لديك صلاحيات لتعديل هذا المالك.';
      case 'Owner Not Found':
        return '❌ لم يتم العثور على المالك المطلوب.';
      case 'The name has already been taken.':
        return '⚠️ هذا الاسم مستخدم مسبقًا، يرجى اختيار اسم آخر.';
      case 'Owner updated successfully!':
        return '✅ تم تعديل المالك بنجاح.';
      default:
        return msg.isNotEmpty ? msg : 'حدث خطأ غير متوقع.';
    }
  }
}
