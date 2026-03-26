import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/add_center_state.dart';

class AddCenterCubit extends Cubit<AddCenterState> {
  AddCenterCubit() : super(AddCenterInitial());

  Future<void> AddCenter({required String name}) async {
    emit(AddCenterLoading());

    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(AddCenterError(masseg: '⚠️ المستخدم غير مصادق عليه.'));
        return;
      }

      print("📦 Preparing FormData with name: $name");
      final formData = FormData.fromMap({'name': name});

      print("🚀 Sending POST request to: ${Urls.addOwnar}");
      final response = await Dio().post(
        Urls.addOwnar,
        data: formData,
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

      if ((response.statusCode == 201 || response.statusCode == 200) &&
          data['successful'] == true) {
        emit(AddCenterSuccess());
        print("✅ تمت إضافة المركز بنجاح!");
      } else {
        emit(AddCenterError(masseg: _translateMessage(data['message'] ?? 'حدث خطأ غير معروف.')));
      }
    } on DioException catch (e) {
      print("❌ DioException: ${e.message}");
      final msg = e.response?.data['message'] ??
          (e.message ?? 'حدث خطأ في الاتصال بالشبكة.');
      emit(AddCenterError(masseg: _translateMessage(msg)));
    } catch (e) {
      print("❌ Unknown exception: $e");
      emit(AddCenterError(masseg: 'حدث خطأ غير متوقع: $e'));
    }
  }

  /// 🌍 ترجمة الرسائل القادمة من الـ API إلى العربية
  String _translateMessage(String msg) {
    switch (msg) {
      case 'Invalid token':
        return '⚠️ الرمز المميز غير صالح، يرجى تسجيل الدخول مجددًا.';
      case 'The name has already been taken.':
        return '⚠️ هذا الاسم مستخدم بالفعل، اختر اسمًا آخر.';
      case 'Owner created successfully!':
        return '✅ تم إنشاء المالك بنجاح!';
      default:
        return msg.isNotEmpty ? msg : 'حدث خطأ غير متوقع.';
    }
  }
}
