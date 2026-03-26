import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:meta/meta.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());

  Future<void> login({required String email, required String password}) async {
    emit(LoginLoding());
    String fcmToken = AppSharedPreferences.getFcmToken;

    try {
      final formData = FormData.fromMap({
        'email': email,
        'password': password,
        'remember_me': true,
        'fcm_token': fcmToken,
      });

      final response = await Dio().post(
        Urls.login,
        data: formData,
        options: Options(headers: {'Accept': 'application/json'}),
      );

      final responseData = response.data;
      final message = responseData['message'] ?? '';

      if (response.statusCode == 200 && responseData['successful'] == true) {
        // ✅ نجاح تسجيل الدخول
        final data = responseData['data'];
        var token = data['token'];
        var user = data['user'];
        var role = user['role'];

        await AppSharedPreferences.saveToken(token ?? '');
        await AppSharedPreferences.saveRole(role ?? '');

        // 🔹 ترجمة رسالة النجاح إن كانت إنجليزية
        final successMessage = _translateMessage(message, isSuccess: true);

        emit(LoginSuccessful(token: token ?? '', message: successMessage));
        await refreshAuthToken();
      } else {
        // ❌ فشل من السيرفر
        final errorMessage = _translateMessage(message);
        emit(LoginField(massage: errorMessage));
      }
    } on DioException catch (e) {
      // ⚠️ خطأ أثناء الاتصال
      String errorMessage = 'حدث خطأ أثناء الاتصال بالخادم';
      if (e.response != null) {
        final responseData = e.response?.data;
        final message = responseData?['message'];
        errorMessage = _translateMessage(message ?? '');
      }
      emit(LoginField(massage: errorMessage));
    } catch (e) {
      emit(LoginField(massage: 'حدث خطأ غير متوقع'));
    }
  }

  /// 🔁 تحديث التوكن بعد تسجيل الدخول
  Future<void> refreshAuthToken() async {
    final token = AppSharedPreferences.getToken;
    if (token.isEmpty) return;

    try {
      final formData = FormData.fromMap({'token': token});
      final response = await Dio().post(
        '${Urls.baseUrl}/users/refreshToken',
        data: formData,
        options: Options(headers: {'Accept': 'application/json'}),
      );

      if (response.statusCode == 200 && response.data['successful'] == true) {
        final newToken = response.data['data']['token'];
        await AppSharedPreferences.saveToken(newToken);
      }
    } catch (_) {}
  }

  String _translateMessage(String message, {bool isSuccess = false}) {
    final lower = message.toLowerCase().trim();

    if (lower.isEmpty) {
      return isSuccess
          ? 'تمت العملية بنجاح'
          : 'فشل تسجيل الدخول، تحقق من البيانات';
    }

    // ✅ رسائل النجاح
    if (isSuccess) {
      if (lower.contains('logged in successfully') ||
          lower.contains('login successful') ||
          lower.contains('success')) {
        return 'تم تسجيل الدخول بنجاح';
      } else if (lower.contains('authenticated')) {
        return 'تمت المصادقة بنجاح';
      }
      return 'تم تسجيل الدخول بنجاح';
    }

    if (lower.contains('incorrect password')) {
      return 'كلمة المرور غير صحيحة';
    } else if (lower.contains('validation failed')) {
      return 'البريد الإلكتروني غير صالح أو غير موجود';
    } else if (lower.contains('selected email is invalid')) {
      return 'البريد الإلكتروني غير صحيح';
    } else if (lower.contains('invalid credentials')) {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
    } else if (lower.contains('user not found')) {
      return 'المستخدم غير موجود';
    } else if (lower.contains('unauthorized')) {
      return 'غير مصرح لك بتسجيل الدخول، تحقق من بياناتك';
    } else if (lower.contains('email not verified')) {
      return 'لم يتم تفعيل البريد الإلكتروني بعد';
    } else if (lower.contains('too many attempts')) {
      return 'عدد محاولات تسجيل الدخول كبير جدًا، حاول لاحقًا';
    } else if (lower.contains('account') && lower.contains('disabled')) {
      return 'تم تعطيل الحساب، تواصل مع الدعم الفني';
    } else if (lower.contains('server') || lower.contains('internal')) {
      return 'حدث خطأ في الخادم، حاول لاحقًا';
    } else if (lower.contains('network') || lower.contains('connection')) {
      return 'تحقق من اتصال الإنترنت لديك';
    }

    if (RegExp(r'^[a-zA-Z]').hasMatch(message)) {
      return 'فشل تسجيل الدخول، تحقق من البريد الإلكتروني أو كلمة المرور';
    }

    return message;
  }
}
