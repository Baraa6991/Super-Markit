import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:dio/dio.dart' as dio;
import 'package:supermarkit/Core/Apis/Urls.dart';

part 'code_ckeck_state.dart';

class CodeCkeckCubit extends Cubit<CodeCkeckState> {
  CodeCkeckCubit() : super(CodeCkeckInitial());

  Future<void> connectAfterRegister() async {
    try {
      print("🔗 Trying to connect after successful register...");

      final response = await dio.Dio().get(
        "${Urls.baseUrl}/queue-run",
        options: dio.Options(headers: {"X-CRON-TOKEN": "mySuperSecretKey123"}),
      );

      print("✅ Connected successfully: ${response.statusCode}");
      print("📦 Response Data: ${response.data}");
    } catch (e, stack) {
      print("❌ Error in connectAfterRegister: $e");
      print("📛 Stack Trace: $stack");
    }
  }

  // 🔹 دالة التحقق من الكود OTP
  Future<void> checkingCode({
    required String email,
    required String otp,
  }) async {
    print("🔍 Starting OTP verification...");
    print("📧 Email: $email | 🔢 OTP: $otp");

    emit(CodeCkeckLoding());

    try {
      final dioInstance = dio.Dio();
      dioInstance.options.headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      final response = await dioInstance.post(
        Urls.sendveryfi,
        data: {'email': email, 'otp': otp},
      );

      print("📡 Response status: ${response.statusCode}");
      print("📦 Response data: ${response.data}");

      final data = response.data;
      final message = data['message'] ?? '';
      final extraData = data['data'];

      if (response.statusCode == 200 && data['successful'] == true) {
        print("✅ OTP verified successfully!");
        emit(CodeCkeckSuccessful());
      } else {
        final translated = _translateOtpMessage(message, extraData);
        emit(CodeCkeckFaild(message: translated));
      }
    } on dio.DioException catch (e) {
      print("❌ DioException in checkingCode:");
      print("📛 Message: ${e.message}");
      print("📦 Response: ${e.response?.data}");

      final data = e.response?.data;
      final message = data?['message'] ?? '';
      final extraData = data?['data'];
      final translated = _translateOtpMessage(message, extraData);

      emit(CodeCkeckFaild(message: translated));
    } catch (e, stack) {
      print("❌ Unexpected error in checkingCode: $e");
      print("📛 Stack trace: $stack");
      emit(CodeCkeckFaild(message: 'حدث خطأ أثناء التحقق'));
    }
  }

  // 🔹 دالة إعادة إرسال OTP
  Future<void> resendOTP({
    required String email,
    required String subject,
  }) async {
    print("🔁 Starting resendOTP...");
    print("📧 Email: $email | 📨 Subject: $subject");

    emit(CodeCkeckLoding());
    try {
      final dioInstance = dio.Dio();
      dio.FormData formData = dio.FormData.fromMap({'email': email});

      print("📤 Sending request to: ${Urls.sendveryfi}?subject=$subject");

      final response = await dioInstance.post(
        '${Urls.resendOtp}?subject=$subject',
        data: {'email': email},
        options: dio.Options(headers: {'Content-Type': 'application/json'}),
      );

      print("📡 Response status: ${response.statusCode}");
      print("📦 Response data: ${response.data}");

      if (response.statusCode == 200 && response.data['successful'] == true) {
        print("✅ OTP resend successful!");
        emit(ResendOTPSuccessful(message: response.data['message']));
        connectAfterRegister();
      } else {
        print("⚠️ OTP resend failed: ${response.data['message']}");
        emit(
          CodeCkeckFaild(
            message: response.data['message'] ?? 'فشل في إرسال الرمز',
          ),
        );
      }
    } on dio.DioException catch (e) {
      print("❌ DioException in resendOTP:");
      print("📛 Message: ${e.message}");
      print("📦 Response: ${e.response?.data}");
      if (e.response != null) {
        emit(
          CodeCkeckFaild(
            message: e.response?.data['message'] ?? 'خطأ في السيرفر',
          ),
        );
      } else {
        emit(CodeCkeckFaild(message: 'حدث خطأ في الاتصال'));
      }
    } catch (e, stack) {
      print("❌ Unexpected error in resendOTP: $e");
      print("📛 Stack trace: $stack");
      emit(CodeCkeckFaild(message: 'حدث خطأ غير متوقع'));
    }
  }

  String _translateOtpMessage(String message, Map<String, dynamic>? extraData) {
    final lower = message.toLowerCase().trim();

    // 🧩 معالجة الرسائل القادمة داخل data
    if (extraData != null && extraData.isNotEmpty) {
      final otpError = extraData['otp']?.toString().toLowerCase();
      if (otpError != null) {
        if (otpError.contains('invalid'))
          return 'رمز التحقق غير صالح، حاول مرة أخرى';
        if (otpError.contains('expired'))
          return 'انتهت صلاحية رمز التحقق، أعد الإرسال مجددًا';
        if (otpError.contains('incorrect')) return 'رمز التحقق غير صحيح';
      }
    }

    // 🧠 معالجة الرسائل العامة
    if (lower.contains('validation failed')) {
      return 'فشل التحقق من الرمز، تأكد من إدخاله بشكل صحيح';
    } else if (lower.contains('invalid otp') ||
        lower.contains('provided otp is invalid')) {
      return 'رمز التحقق غير صالح، حاول مرة أخرى';
    } else if (lower.contains('expired')) {
      return 'انتهت صلاحية رمز التحقق، أعد الإرسال';
    } else if (lower.contains('failed')) {
      return 'فشل التحقق من الرمز، حاول مرة أخرى';
    }

    if (RegExp(r'^[a-zA-Z]').hasMatch(message)) {
      return 'حدث خطأ أثناء التحقق من الرمز، حاول مجددًا';
    }

    return message;
  }
}
