// import 'package:bloc/bloc.dart';
// import 'package:dio/dio.dart';
// import 'package:supermarkit/Core/Apis/Urls.dart';
// import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
// import 'add_den_state.dart';

// class AddDenCubit extends Cubit<AddDenState> {
//   AddDenCubit() : super(AddDenInitial());

//   Future<void> addDebt({
//     int? debtorId,
//     String? debtorName,
//     int? isBlocked,
//     required int price,
//     required String description,
//     required String availableUntil,
//   }) async {
//     emit(AddDenLoading());
//     print("🟢 [Cubit] Start addDebt");
//     print(
//       "🟢 debtorId: $debtorId, debtorName: $debtorName, isBlocked: $isBlocked, price: $price, description: $description, availableUntil: $availableUntil",
//     );

//     try {
//       final token = AppSharedPreferences.getToken;
//       if (token.isEmpty) {
//         emit(AddDenError(masseg: 'User is not authenticated'));
//         print("🔴 Token empty, aborting");
//         return;
//       }

//       final formData = FormData.fromMap({
//         if (debtorId != null) 'debtor_id': debtorId,
//         if (debtorName != null) 'debtor_name': debtorName,
//         'price': price,
//         'description': description,
//         'available_until': availableUntil,
//       });

//       print("🟢 FormData prepared: ${formData.fields}");

//       final response = await Dio().post(
//         Urls.addDen,
//         data: formData,
//         options: Options(
//           headers: {
//             'Authorization': 'Bearer $token',
//             'Accept': 'application/json',
//           },
//         ),
//       );
//       print("🧾 FormData fields => ${formData.fields}");

//       print("🟢 Response status: ${response.statusCode}");
//       print("🟢 Response data: ${response.data}");

//       if (response.statusCode == 200 && response.data['successful'] == true) {
//         print("✅ Debt added successfully");
//         emit(AddDenSuccess());
//       } else if (response.statusCode == 400) {
//         print("❌ Validation error: ${response.data['data']}");
//         emit(
//           AddDenError(masseg: response.data['message'] ?? 'Validation failed'),
//         );
//       } else if (response.statusCode == 401 || response.statusCode == 403) {
//         print("❌ Unauthorized / Forbidden: ${response.data['message']}");
//         emit(AddDenError(masseg: response.data['message'] ?? 'Unauthorized'));
//       } else {
//         print("❌ Unknown error with status: ${response.statusCode}");
//         emit(
//           AddDenError(
//             masseg: 'Unknown error with status ${response.statusCode}',
//           ),
//         );
//       }
//     } on DioException catch (e) {
//       print("❌ DioException: $e");
//       if (e.response != null) {
//         print("🔹 Dio response data: ${e.response?.data}");
//         print("🔹 Dio status code: ${e.response?.statusCode}");
//       }
//       emit(AddDenError(masseg: 'Network error: ${e.message}'));
//     } catch (e, stackTrace) {
//       print("❌ Unknown exception: $e");
//       print("📌 StackTrace: $stackTrace");
//       emit(AddDenError(masseg: 'An unexpected error occurred: $e'));
//     }

//     print("🟢 End of addDebt method");
//   }
// }
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'add_den_state.dart';

class AddDenCubit extends Cubit<AddDenState> {
  AddDenCubit() : super(AddDenInitial());

  Future<void> addDebt({
    int? debtorId,
    String? debtorName,
    int? isBlocked,
    required int price,
    required String description,
    required String availableUntil,
  }) async {
    emit(AddDenLoading());
    print("🟢 [Cubit] بدء عملية إضافة الدين");
    print(
      "🟢 debtorId: $debtorId, debtorName: $debtorName, isBlocked: $isBlocked, price: $price, description: $description, availableUntil: $availableUntil",
    );

    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(AddDenError(masseg: 'المستخدم غير مصرح له بالدخول'));
        print("🔴 الرمز مفقود، تم إيقاف العملية");
        return;
      }

      final formData = FormData.fromMap({
        if (debtorId != null) 'debtor_id': debtorId,
        if (debtorName != null) 'debtor_name': debtorName,
        'price': price,
        'description': description,
        'available_until': availableUntil,
      });

      print("🟢 تم تجهيز بيانات النموذج: ${formData.fields}");

      final response = await Dio().post(
        Urls.addDen,
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      print("🟢 كود الاستجابة: ${response.statusCode}");
      print("🟢 بيانات الاستجابة: ${response.data}");

      // ✅ في حال تم الإضافة بنجاح
      if (response.statusCode == 200 && response.data['successful'] == true) {
        print("✅ تم إضافة الدين بنجاح");
        emit(AddDenSuccess());
      } 
      // ⚠️ خطأ في البيانات
      else if (response.statusCode == 400) {
        print("❌ خطأ في التحقق من البيانات: ${response.data['data']}");
        emit(
          AddDenError(
            masseg: response.data['message'] ?? 'الرجاء التأكد من البيانات المدخلة',
          ),
        );
      } 
      // 🚫 صلاحيات مفقودة
      else if (response.statusCode == 401 || response.statusCode == 403) {
        print("❌ غير مصرح / مرفوض: ${response.data['message']}");
        emit(
          AddDenError(
            masseg: response.data['message'] ?? 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجددًا',
          ),
        );
      } 
      // ❌ خطأ غير معروف
      else {
        print("❌ خطأ غير معروف، كود الحالة: ${response.statusCode}");
        emit(
          AddDenError(
            masseg: 'حدث خطأ غير متوقع أثناء إضافة الدين (كود: ${response.statusCode})',
          ),
        );
      }

    } on DioException catch (e) {
      print("❌ DioException: $e");

      String errorMessage = 'حدث خطأ في الاتصال، يرجى المحاولة لاحقًا.';

      if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'انتهت مهلة الاتصال بالخادم.';
      } else if (e.type == DioExceptionType.sendTimeout) {
        errorMessage = 'انتهت مهلة إرسال البيانات.';
      } else if (e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'انتهت مهلة استلام الرد من الخادم.';
      } else if (e.type == DioExceptionType.badResponse) {
        final statusCode = e.response?.statusCode;
        if (statusCode == 400) {
          errorMessage = 'البيانات المدخلة غير صحيحة.';
        } else if (statusCode == 401) {
          errorMessage = 'انتهت صلاحية الجلسة، الرجاء تسجيل الدخول مجددًا.';
        } else if (statusCode == 404) {
          errorMessage = 'العنوان المطلوب غير موجود.';
        } else if (statusCode == 500) {
          errorMessage = 'حدث خطأ في الخادم، حاول لاحقًا.';
        } else {
          errorMessage = 'استجابة غير متوقعة من الخادم.';
        }
      } else if (e.type == DioExceptionType.unknown) {
        errorMessage = 'تعذر الاتصال بالخادم، تحقق من اتصال الإنترنت.';
      }

      emit(AddDenError(masseg: errorMessage));

    } catch (e, stackTrace) {
      print("❌ استثناء غير معروف: $e");
      print("📌 StackTrace: $stackTrace");
      emit(AddDenError(masseg: 'حدث خطأ غير متوقع، يرجى المحاولة لاحقًا.'));
    }

    print("🟢 نهاية دالة addDebt");
  }
}
