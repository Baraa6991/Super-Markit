// import 'package:bloc/bloc.dart';
// import 'package:dio/dio.dart';
// import 'package:supermarkit/Core/Apis/Urls.dart';
// import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
// import 'edit_den_state.dart';

// class EditDenCubit extends Cubit<EditDenState> {
//   EditDenCubit() : super(EditDenInitial());

//   /// تحديث دين موجود
//   /// [id] هو معرف الدين
//   /// [debtorId] هو معرف المدين
//   /// [description] تفاصيل الدين
//   /// [price] السعر
//   Future<void> editDen({
//     required int id,
//     required int debtorId,
//     required String description,
//     required int price,
//   }) async {
//     emit(EditDenLoading());
//     print("🟢 [Cubit] Start editDen for id: $id");

//     try {
//       final token = AppSharedPreferences.getToken;
//       if (token.isEmpty) {
//         emit(EditDenError(message: 'User is not authenticated'));
//         print("🔴 Token empty, aborting");
//         return;
//       }

//       print("🔹 Sending PUT request to ${Urls.editDen(id)}");
//       final response = await Dio().put(
//         Urls.editDen(id),
//         data: {
//           "debtor_id": debtorId,
//           "description": description,
//           "price": price,
//         },
//         options: Options(
//           headers: {
//             'Authorization': 'Bearer $token',
//             'Accept': 'application/json',
//             'Content-Type': 'application/x-www-form-urlencoded',
//           },
//         ),
//       );

//       print("🟢 Response status: ${response.statusCode}");
//       print("🟢 Response data: ${response.data}");

//       if (response.statusCode == 200 && response.data['successful'] == true) {
//         print("✅ Debt updated successfully");
//         emit(EditDenSuccess(
//           message: response.data['message'] ?? 'تمت العملية بنجاح',
//         ));
//       } else if (response.statusCode == 401 || response.statusCode == 403) {
//         print("❌ Unauthorized / Forbidden: ${response.data['message']}");
//         emit(EditDenError(
//           message: response.data['message'] ?? 'Unauthorized',
//         ));
//       } else if (response.statusCode == 404) {
//         print("❌ Debt not found");
//         emit(EditDenError(
//           message: response.data['message'] ?? 'Debt not found',
//         ));
//       } else if (response.statusCode == 400) {
//         print("❌ Validation error: ${response.data['data']}");
//         emit(EditDenError(
//           message: response.data['message'] ?? 'Validation failed',
//         ));
//       } else {
//         print("❌ Unknown error with status: ${response.statusCode}");
//         emit(EditDenError(
//           message: 'Unknown error with status: ${response.statusCode}',
//         ));
//       }
//     } on DioException catch (e) {
//       print("❌ DioException caught: $e");
//       if (e.response != null) {
//         print("🔹 Dio response data: ${e.response?.data}");
//         emit(EditDenError(
//           message: e.response?.data['message'] ?? 'Request failed',
//         ));
//       } else {
//         emit(EditDenError(message: 'Network error: ${e.message}'));
//       }
//     } catch (e, stackTrace) {
//       print("❌ Unknown exception: $e");
//       print("📌 StackTrace: $stackTrace");
//       emit(EditDenError(message: 'An unexpected error occurred: $e'));
//     }

//     print("🟢 End of editDen method");
//   }
// }
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'edit_den_state.dart';

class EditDenCubit extends Cubit<EditDenState> {
  EditDenCubit() : super(EditDenInitial());

  /// تحديث دين موجود
  /// [id] هو معرف الدين
  /// [debtorId] هو معرف المدين
  /// [description] تفاصيل الدين
  /// [price] السعر
  Future<void> editDen({
    required int id,
    required int debtorId,
    required String description,
    required int price,
  }) async {
    emit(EditDenLoading());
    print("🟢 [Cubit] Start editDen for id: $id");

    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(EditDenError(message: 'المستخدم غير مصرح له'));
        print("🔴 Token empty, aborting");
        return;
      }

      print("🔹 إرسال طلب تعديل إلى ${Urls.editDen(id)}");
      final response = await Dio().put(
        Urls.editDen(id),
        data: {
          "debtor_id": debtorId,
          "description": description,
          "price": price,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/x-www-form-urlencoded',
          },
        ),
      );

      print("🟢 Response status: ${response.statusCode}");
      print("🟢 Response data: ${response.data}");

      if (response.statusCode == 200 && response.data['successful'] == true) {
        print("✅ تم تعديل الدين بنجاح");
        emit(EditDenSuccess(
          message: response.data['message'] ?? 'تم تعديل الدين بنجاح',
        ));
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        print("❌ غير مصرح / ممنوع الوصول: ${response.data['message']}");
        emit(EditDenError(
          message: response.data['message'] ?? 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجددًا',
        ));
      } else if (response.statusCode == 404) {
        print("❌ لم يتم العثور على الدين");
        emit(EditDenError(
          message: response.data['message'] ?? 'الدين غير موجود',
        ));
      } else if (response.statusCode == 400) {
        print("❌ خطأ في البيانات المدخلة: ${response.data['data']}");
        emit(EditDenError(
          message: response.data['message'] ?? 'خطأ في البيانات المدخلة',
        ));
      } else if (response.statusCode == 500) {
        print("❌ خطأ في الخادم");
        emit(EditDenError(
          message: 'حدث خطأ في الخادم، يرجى المحاولة لاحقًا',
        ));
      } else {
        print("❌ خطأ غير معروف مع الكود: ${response.statusCode}");
        emit(EditDenError(
          message: response.data['message'] ?? 'حدث خطأ غير معروف',
        ));
      }
    } on DioException catch (e) {
      print("❌ DioException caught: $e");
      if (e.response != null) {
        print("🔹 بيانات استجابة Dio: ${e.response?.data}");
        emit(EditDenError(
          message: e.response?.data['message'] ?? 'فشل الطلب، يرجى المحاولة لاحقًا',
        ));
      } else {
        emit(EditDenError(message: 'خطأ في الاتصال: ${e.message}'));
      }
    } catch (e, stackTrace) {
      print("❌ استثناء غير معروف: $e");
      print("📌 StackTrace: $stackTrace");
      emit(EditDenError(message: 'حدث خطأ غير متوقع، يرجى المحاولة لاحقًا'));
    }

    print("🟢 End of editDen method");
  }
}
