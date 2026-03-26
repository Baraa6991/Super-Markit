import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/delet_center_state.dart';

class DeleteCenterCubit extends Cubit<DeleteCenterState> {
  DeleteCenterCubit() : super(DeleteCenterInitial());

  Future<void> deleteCenter({required int id}) async {
    emit(DeleteCenterLoading());

    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(DeleteCenterError(message: '⚠️ المستخدم غير مصادق عليه.'));
        return;
      }

      print("🚀 حذف المالك بالمعرف: $id");
      print("🔹 URL: ${Urls.deletCenter(id)}");

      final response = await Dio().delete(
        Urls.deletCenter(id),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      print("📩 Response status: ${response.statusCode}");
      print("📩 Response data: ${response.data}");

      final data = response.data;

      if (response.statusCode == 200 && data['successful'] == true) {
        emit(DeleteCenterSuccess(message: data['message'] ?? 'تم الحذف بنجاح ✅'));
        print("✅ تم حذف المالك بنجاح");
      } else {
        emit(DeleteCenterError(message: _translateMessage(data['message'] ?? 'حدث خطأ غير معروف.')));
      }
    } on DioException catch (e) {
      print("❌ DioException: ${e.message}");
      final msg = e.response?.data['message'] ??
          (e.message ?? 'حدث خطأ في الاتصال بالشبكة.');
      emit(DeleteCenterError(message: _translateMessage(msg)));
    } catch (e) {
      print("❌ Unknown exception: $e");
      emit(DeleteCenterError(message: 'حدث خطأ غير متوقع: $e'));
    }
  }

  /// 🌍 ترجمة رسائل السيرفر إلى العربية
  String _translateMessage(String msg) {
    switch (msg) {
      case 'Invalid token':
        return '⚠️ الرمز المميز غير صالح، يرجى تسجيل الدخول مرة أخرى.';
      case 'Unauthorized. Admin access only.':
        return '🚫 لا تمتلك صلاحيات لحذف هذا المالك (للمسؤولين فقط).';
      case 'Owner Not Found':
        return '❌ لم يتم العثور على هذا المالك.';
      case 'Owner deleted successfully!':
        return '✅ تم حذف المالك بنجاح.';
      default:
        return msg.isNotEmpty ? msg : 'حدث خطأ غير متوقع.';
    }
  }
}
