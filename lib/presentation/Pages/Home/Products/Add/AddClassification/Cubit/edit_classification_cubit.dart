import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/edit_Classification_state.dart';

class EditClassificationCubit extends Cubit<EditClassificationState> {
  EditClassificationCubit() : super(EditClassificationInitial());

  Future<void> editClassification({required int id, required String newName}) async {
    emit(EditClassificationLoading());

    try {
      final token = AppSharedPreferences.getToken;

      if (token.isEmpty) {
        emit(EditClassificationError(message: '⚠️ المستخدم غير مصادق عليه، يرجى تسجيل الدخول.'));
        return;
      }

      print("🔹 Sending PUT request to ${Urls.editClassification(id)} with name=$newName");

      final response = await Dio().put(
        Urls.editClassification(id),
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

      print("🔹 Response: ${response.data}");

      final message = response.data['message'] ?? '';

      if (response.statusCode == 200 && response.data['successful'] == true) {
        emit(EditClassificationSuccess(message: _translateMessage(message)));
      } else {
        emit(EditClassificationError(message: _translateMessage(message)));
      }
    } on DioException catch (e) {
      final msg = e.response?.data['message'] ?? 'Network error: ${e.message}';
      emit(EditClassificationError(message: _translateMessage(msg)));
    } catch (e) {
      emit(EditClassificationError(message: 'حدث خطأ غير متوقع أثناء تعديل التصنيف.'));
    }
  }

  /// 🧩 ترجمة الرسائل القادمة من السيرفر إلى العربية
  String _translateMessage(String msg) {
    switch (msg) {
      case 'Classification updated successfully!':
        return '✅ تم تعديل التصنيف بنجاح!';
      case 'The name has already been taken.':
        return '⚠️ الاسم مستخدم بالفعل، يرجى اختيار اسم آخر.';
      case 'Invalid token':
        return '⚠️ الرمز المميز غير صالح، يرجى تسجيل الدخول مجددًا.';
      case 'Classification Not Found':
        return '❌ لم يتم العثور على هذا التصنيف.';
      case 'You are not authorized to update this Classification. You must have products in this classification.':
        return '🚫 لا يمكنك تعديل هذا التصنيف، يجب أن تكون لديك منتجات ضمن هذا التصنيف.';
      default:
        return msg.isNotEmpty ? msg : '⚠️ حدث خطأ غير متوقع أثناء تعديل التصنيف.';
    }
  }
}
