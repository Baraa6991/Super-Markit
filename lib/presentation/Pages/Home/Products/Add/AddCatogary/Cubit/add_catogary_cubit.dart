import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/add_catogary_state.dart';

class AddCatogaryCubit extends Cubit<AddCatogaryState> {
  AddCatogaryCubit() : super(AddCatogaryInitial());

  /// 🏷️ إضافة فئة جديدة (تصنيف منتج)
  Future<void> AddCatogary({required String name}) async {
    emit(AddCatogaryLoading());

    try {
      print("🔹 تجهيز بيانات النموذج للإرسال");
      final formData = FormData.fromMap({'name': name});
      final token = AppSharedPreferences.getToken;
      print("🔹 التوكن المستخدم: $token");

      if (token.isEmpty) {
        emit(AddCatogaryError(masseg: '⚠️ المستخدم غير مسجّل الدخول'));
        return;
      }

      print("🔹 إرسال طلب إضافة الفئة إلى: ${Urls.AddCatogary}");
      final response = await Dio().post(
        Urls.AddCatogary,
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

      if (response.statusCode == 201 && response.data['successful'] == true) {
        // ✅ نجاح العملية
        final msg = response.data['message'] ?? 'تمت إضافة الفئة بنجاح ✅';
        emit(AddCatogarySuccess(masseg: translateMessage(msg)));
      } else if (response.statusCode == 400) {
        // ⚠️ خطأ في البيانات المُرسلة
        final msg = response.data['message'] ?? 'حدث خطأ في التحقق من البيانات';
        emit(AddCatogaryError(masseg: translateMessage(msg)));
      } else if (response.statusCode == 401) {
        // 🚫 غير مصرح
        final msg = response.data['message'] ?? 'رمز الدخول غير صالح';
        emit(AddCatogaryError(masseg: translateMessage(msg)));
      } else {
        // ❌ خطأ غير معروف
        emit(AddCatogaryError(masseg: 'حدث خطأ غير متوقع أثناء إضافة الفئة'));
      }
    } on DioException catch (e) {
      print("❌ تم التقاط DioException: $e");
      if (e.response != null) {
        print("📦 بيانات الخطأ: ${e.response?.data}");
      }

      final msg = e.response?.data['message'] ?? 'خطأ في الاتصال بالخادم';
      emit(AddCatogaryError(masseg: translateMessage(msg)));
    } catch (e) {
      print("❌ خطأ غير متوقع: $e");
      emit(AddCatogaryError(masseg: 'حدث خطأ غير متوقع أثناء العملية'));
    }
  }

  /// 🧠 دالة لترجمة الرسائل القادمة من الـ Backend إلى العربية
  String translateMessage(String msg) {
    switch (msg) {
      case 'Invalid token':
        return '❌ الرمز المميز (Token) غير صالح، يرجى تسجيل الدخول من جديد.';
      case 'Category created successfully!':
        return '✅ تم إنشاء الفئة بنجاح!';
      case 'Validation failed':
        return '⚠️ فشل التحقق من البيانات المدخلة.';
      case 'Incorrect email or password':
        return '❌ البريد الإلكتروني أو كلمة المرور غير صحيحة.';
      case 'User is not authenticated':
        return '⚠️ المستخدم غير مصرح له بالدخول.';
      case 'Invalid data':
        return '⚠️ البيانات المرسلة غير صحيحة.';
      default:
        return msg; // في حال لم توجد ترجمة، نُعيد النص كما هو
    }
  }
}
