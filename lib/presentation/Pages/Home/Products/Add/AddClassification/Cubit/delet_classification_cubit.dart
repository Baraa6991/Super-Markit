import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/delet_classification_state.dart';

class DeletClassificationCubit extends Cubit<DeletClassificationState> {
  DeletClassificationCubit() : super(DeletClassificationInitial());

  Future<void> deleteClassification({required int id}) async {
    emit(DeletClassificationLoading());

    try {
      final token = AppSharedPreferences.getToken;
      print("🔹 Using token: $token");

      if (token.isEmpty) {
        emit(DeletClassificationError(message: '⚠️ المستخدم غير مصادق عليه، يرجى تسجيل الدخول.'));
        return;
      }

      print("🔹 Sending DELETE request to ${Urls.deletClassification(id)}");

      final response = await Dio().delete(
        Urls.deletClassification(id),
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
        emit(DeletClassificationSuccess(message: _translateMessage(message)));
      } else {
        emit(DeletClassificationError(message: _translateMessage(message)));
      }
    } on DioException catch (e) {
      print("❌ DioException caught: $e");
      final msg = e.response?.data['message'] ?? 'Network error: ${e.message}';
      emit(DeletClassificationError(message: _translateMessage(msg)));
    } catch (e) {
      print("❌ Unknown exception: $e");
      emit(DeletClassificationError(message: 'حدث خطأ غير متوقع أثناء حذف التصنيف.'));
    }
  }

  /// 🧩 دالة ترجمة الرسائل إلى اللغة العربية
  String _translateMessage(String msg) {
    switch (msg) {
      case 'Classification deleted successfully!':
        return '✅ تم حذف التصنيف بنجاح!';
      case 'Invalid token':
        return '⚠️ الرمز المميز غير صالح، يرجى تسجيل الدخول مجددًا.';
      case 'Classification Not Found':
        return '❌ لم يتم العثور على هذا التصنيف.';
      case 'You are not authorized to delete this Classification. This classification related with product from other users.':
        return '🚫 لا يمكنك حذف هذا التصنيف لأنه مرتبط بمنتجات تابعة لمستخدمين آخرين.';
      default:
        return msg.isNotEmpty ? msg : '⚠️ حدث خطأ غير متوقع أثناء حذف التصنيف.';
    }
  }
}
