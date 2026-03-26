import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/add_classfifation_state.dart';

class AddClassificationCubit extends Cubit<AddClassfifationState> {
  AddClassificationCubit() : super(AddClassfifcationInitial());

  /// 🏷️ إضافة تصنيف جديد
  Future<void> AddClassification({required String name}) async {
    emit(AddClassfifcationLoading());

    try {
      print("🔹 تجهيز بيانات النموذج للإرسال");
      final formData = FormData.fromMap({'name': name});
      final token = AppSharedPreferences.getToken;
      print("🔹 التوكن المستخدم: $token");

      if (token.isEmpty) {
        emit(AddClassfifcationError(masseg: '⚠️ المستخدم غير مسجّل الدخول.'));
        return;
      }

      print("🔹 إرسال طلب POST إلى ${Urls.addClassification}");

      final response = await Dio().post(
        Urls.addClassification,
        data: formData,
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

      if (response.statusCode == 201 && response.data['successful'] == true) {
        // ✅ نجاح العملية
        emit(AddClassfifcationSuccess(masseg: translateClassificationMessage(message)));
      } else {
        // ❌ فشل العملية
        emit(AddClassfifcationError(masseg: translateClassificationMessage(message)));
      }
    } on DioException catch (e) {
      print("❌ DioException: $e");
      final msg = e.response?.data['message'] ?? 'خطأ في الاتصال بالخادم.';
      emit(AddClassfifcationError(masseg: translateClassificationMessage(msg)));
    } catch (e) {
      print("❌ استثناء غير متوقع: $e");
      emit(AddClassfifcationError(masseg: 'حدث خطأ غير متوقع أثناء إضافة التصنيف.'));
    }
  }

  /// 🧠 دالة لترجمة رسائل السيرفر إلى اللغة العربية
  String translateClassificationMessage(String msg) {
    switch (msg) {
      case 'Invalid token':
        return '❌ الرمز المميز غير صالح، يرجى تسجيل الدخول مجددًا.';
      case 'The name has already been taken.':
        return '⚠️ هذا الاسم مستخدم بالفعل لتصنيف آخر.';
      case 'Classification created successfully!':
        return '✅ تم إنشاء التصنيف بنجاح!';
      default:
        return msg.isNotEmpty
            ? msg
            : 'حدث خطأ غير متوقع أثناء تنفيذ العملية.';
    }
  }
}
