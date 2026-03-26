import 'package:dio/dio.dart' as dio;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/presentation/Pages/Auth/Register/Cubit/regester_state.dart';

class RegisterCubit extends Cubit<Regesterstate> {
  RegisterCubit() : super(RegesterInit());

  Future<void> connectAfterRegister() async {
    try {
      print("🔗 Trying to connect after successful register...");
      final response = await dio.Dio().get(
        "${Urls.baseUrl}/queue-run",
        options: dio.Options(headers: {"X-CRON-TOKEN": "mySuperSecretKey123"}),
      );
      print("✅ Connected successfully: ${response.data}");
    } catch (e) {
      print("❌ Error in connectAfterRegister: $e");
    }
  }

  Future<void> regester({
    required String firstName,
    required String lastName,
    required String email,
    required String passwordConfirmation,
    required String password,
    required String app_password,
    String? image,
  }) async {
    emit(RegesterLoding());
    print("🔵 Register process started...");

    try {
      var formdata = dio.FormData.fromMap({
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "password_confirmation": passwordConfirmation,
        "password": password,
        if (image != null)
          'image': await dio.MultipartFile.fromFile(
            image,
            filename: "image.png",
          ),
        "app_password": app_password,
      });

      print("🌍 Register URL: ${Urls.register}");
      final response = await dio.Dio().post(Urls.register, data: formdata);

      print("✅ Response status: ${response.statusCode}");
      print("📩 Response data: ${response.data}");

      final responseData = response.data as Map<String, dynamic>? ?? {};
      final messageFromServer = (responseData['message'] ?? '').toString();
      final dataFromServer = responseData['data'] as Map<String, dynamic>?;

      if (response.statusCode == 201 && responseData['successful'] == true) {
        final successMessage = _translateRegisterMessage(
          messageFromServer,
          isSuccess: true,
        );
        emit(RegesterSuccessful());
        print("🎉 $successMessage");
        Future.delayed(const Duration(seconds: 10), () async {
          await connectAfterRegister();
        });
        return;
      }

      // إذا لم يكن 201، نقرأ رسالة السيرفر أو أخطاء الحقول
      final errorMessage = _translateRegisterMessage(
        messageFromServer,
        extraData: dataFromServer,
      );
      emit(RegesterField(message: errorMessage));
      print("⚠️ Registration failed: $errorMessage");
    } on dio.DioException catch (dioErr) {
      // نحاول استخراج رسالة من dioErr.response إن وُجدت
      String translated = 'حدث خطأ أثناء الاتصال بالخادم، حاول لاحقًا';
      if (dioErr.response != null) {
        final resp = dioErr.response?.data;
        // اطبع الرسائل الحقيقية للتصحيح
        print("🔍 DioException response data: $resp");
        if (resp is Map<String, dynamic>) {
          final msg = (resp['message'] ?? '').toString();
          final data =
              resp['data'] is Map<String, dynamic>
                  ? resp['data'] as Map<String, dynamic>
                  : null;
          translated = _translateRegisterMessage(msg, extraData: data);
        } else if (resp is String && resp.isNotEmpty) {
          translated = _translateRegisterMessage(resp);
        } else {
          translated = 'تحقق من اتصال الإنترنت لديك';
        }
      } else {
        // رسالة عامة من dioErr
        final errMsg = dioErr.message ?? '';
        if (errMsg.toLowerCase().contains('socket') ||
            errMsg.toLowerCase().contains('connection')) {
          translated = 'تحقق من اتصال الإنترنت لديك';
        }
      }

      emit(RegesterField(message: translated));
      print("❌ DioException during register: ${dioErr.message} -> $translated");
    } catch (e, stacktrace) {
      print("❌ Exception occurred: $e");
      print("📌 Stacktrace: $stacktrace");
      emit(RegesterField(message: 'حدث خطأ غير متوقع، حاول مجددًا'));
    }
  }

  /// 🌐 دالة ترجمة الرسائل من السيرفر إلى العربية
  String _translateRegisterMessage(
    String message, {
    bool isSuccess = false,
    Map<String, dynamic>? extraData,
  }) {
    final lower = message.toLowerCase().trim();

    // مساعدة لتحويل اسم الحقل إلى تسمية عربية ودودة
    String fieldNameArabic(String key) {
      key = key.toLowerCase();
      if (key.contains('password')) return 'كلمة المرور';
      if (key.contains('email')) return 'البريد الإلكتروني';
      if (key.contains('first') || key.contains('first_name'))
        return 'الاسم الأول';
      if (key.contains('last') || key.contains('last_name'))
        return 'اسم العائلة';
      if (key.contains('app_password')) return 'كلمة مرور التطبيق';
      return key; // افتراضي: نعيد الاسم كما هو (أو يمكنك تحويله أكثر)
    }

    // استخراج أرقام من نص (مثل "at least 6")
    int? extractNumber(String text) {
      final m = RegExp(r'(\d+)').firstMatch(text);
      if (m != null) return int.tryParse(m.group(1)!);
      return null;
    }

    if (isSuccess) {
      if (lower.contains('registered successfully') ||
          lower.contains('check your email')) {
        return 'تم التسجيل بنجاح! تحقق من بريدك الإلكتروني للحصول على رمز التفعيل';
      }
      return 'تم التسجيل بنجاح';
    }

   
    if ((extraData != null && extraData.isNotEmpty) ||
        lower.contains('validation failed')) {
      final List<String> parts = [];

      if (extraData != null && extraData.isNotEmpty) {
        extraData.forEach((key, value) {
        
          final List<String> values = [];
          if (value is List) {
            for (var v in value) {
              values.add(v.toString());
            }
          } else {
            values.add(value.toString());
          }

          for (var v in values) {
            final lv = v.toLowerCase();

            // حالة: "has already been taken"
            if (lv.contains('already been taken') ||
                lv.contains('has already been taken')) {
              parts.add('${fieldNameArabic(key)} مستخدم/مستخدم مسبقًا');
              continue;
            }

            // حالة: "invalid" عامة
            if (lv.contains('invalid')) {
              if (key.toLowerCase().contains('app_password')) {
                parts.add('كلمة مرور التطبيق غير صالحة');
              } else {
                parts.add('${fieldNameArabic(key)} غير صالحة');
              }
              continue;
            }

            // حالة: "must be at least X characters" أو "must be at least X"
            final n = extractNumber(v);
            if (n != null &&
                (lv.contains('must be at least') || lv.contains('at least'))) {
              // اذا الحقل password نكتب بشكل لطيف
              if (key.toLowerCase().contains('password')) {
                parts.add('يجب ألا تقل ${fieldNameArabic(key)} عن $n أحرف');
              } else {
                parts.add('يجب ألا تقل قيمة ${fieldNameArabic(key)} عن $n');
              }
              continue;
            }

            // حالة شائعة أخرى: "must be a string", "must be an integer"
            if (lv.contains('must be a string')) {
              parts.add('${fieldNameArabic(key)} يجب أن تكون نصًا');
              continue;
            }
            if (lv.contains('must be an integer') ||
                lv.contains('must be an int')) {
              parts.add('${fieldNameArabic(key)} يجب أن تكون رقمًا صحيحًا');
              continue;
            }

            // fallback: نعيد الرسالة كما هي أو مترجمة جزئيًا
            parts.add(v);
          }
        });
      }

      // إن لم نجمع أي جزء من extraData، حاول تحليل الرسالة العامة
      if (parts.isEmpty) {
        if (lower.contains('validation failed')) {
          return 'فشل التحقق من الحقول، يرجى مراجعة البيانات';
        }
      }

      return parts.join('\n');
    }

    // أخطاء عامة أخرى
    if (lower.contains('the email has already been taken') ||
        lower.contains('already been taken')) {
      return 'البريد الإلكتروني مستخدم مسبقًا';
    } else if (lower.contains('selected app password is invalid') ||
        (lower.contains('app password') && lower.contains('invalid'))) {
      return 'كلمة مرور التطبيق غير صالحة';
    } else if (lower.contains('incorrect password')) {
      return 'كلمة المرور غير صحيحة';
    } else if (lower.contains('password') && lower.contains('confirmation')) {
      return 'تأكيد كلمة المرور غير متطابق';
    } else if (lower.contains('server') || lower.contains('internal')) {
      return 'حدث خطأ في الخادم، حاول لاحقًا';
    }

    // رسالة إنجليزية عامة -> نعيد ترجمة عامة
    if (RegExp(r'^[a-zA-Z]').hasMatch(message)) {
      return 'حدث خطأ أثناء عملية التسجيل، تحقق من البيانات وحاول مجددًا';
    }

    // إذا كانت الرسالة عربية بالفعل
    return message;
  }
}
