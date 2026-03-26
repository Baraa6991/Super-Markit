// import 'package:bloc/bloc.dart';
// import 'package:dio/dio.dart';
// import 'package:supermarkit/Core/Apis/Urls.dart';
// import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
// import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/delete_Debtore_state.dart';

// class DeleteDebtoreCubit extends Cubit<DeleteDebtoreState> {
//   DeleteDebtoreCubit() : super(DeleteDebtoreInitial());

//   Future<void> deleteDebtore({required int id}) async {
//     emit(DeleteDebtoreLoading());

//     try {
//       final token = AppSharedPreferences.getToken;
//       print("🔹 Using token: $token");

//       if (token.isEmpty) {
//         emit(DeleteDebtoreError(message: 'User is not authenticated'));
//         return;
//       }

//       print("🔹 Sending DELETE request to ${Urls.deleteDebtore(id)}");

//       final response = await Dio().delete(
//         Urls.deleteDebtore(id),
//         options: Options(
//           headers: {
//             'Authorization': 'Bearer $token',
//             'Accept': 'application/json',
//           },
//         ),
//       );

//       print("🔹 Response status: ${response.statusCode}");
//       print("🔹 Response data: ${response.data}");

//       if (response.statusCode == 200 && response.data['successful'] == true) {
//         emit(DeleteDebtoreSuccess(message: response.data['message']));
//       } else {
//         emit(
//           DeleteDebtoreError(
//             message: response.data['message'] ?? 'Unknown error occurred',
//           ),
//         );
//       }
//     } on DioException catch (e) {
//       print("❌ DioException caught: $e");
//       if (e.response != null) {
//         print("🔹 DioException response data: ${e.response?.data}");
//         print("🔹 DioException status code: ${e.response?.statusCode}");
//       }
//       emit(
//         DeleteDebtoreError(
//           message: e.response?.data['message'] ?? 'Network error: ${e.message}',
//         ),
//       );
//     } catch (e) {
//       print("❌ Unknown exception: $e");
//       emit(DeleteDebtoreError(message: 'An unexpected error occurred'));
//     }
//   }
// }
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'delete_Debtore_state.dart';

class DeleteDebtoreCubit extends Cubit<DeleteDebtoreState> {
  DeleteDebtoreCubit() : super(DeleteDebtoreInitial());

  Future<void> deleteDebtore({required int id}) async {
    emit(DeleteDebtoreLoading());
    print("🟢 [Cubit] بدء حذف المدين");

    try {
      final token = AppSharedPreferences.getToken;
      print("🔹 استخدام الرمز: $token");

      if (token.isEmpty) {
        emit(DeleteDebtoreError(message: 'المستخدم غير مصرح له'));
        print("🔴 الرمز مفقود، تم إيقاف العملية");
        return;
      }

      print("🔹 إرسال طلب الحذف إلى ${Urls.deleteDebtore(id)}");

      final response = await Dio().delete(
        Urls.deleteDebtore(id),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      print("🔹 كود الاستجابة: ${response.statusCode}");
      print("🔹 بيانات الاستجابة: ${response.data}");

      // ✅ حذف ناجح
      if (response.statusCode == 200 && response.data['successful'] == true) {
        emit(DeleteDebtoreSuccess(
          message: response.data['message'] ?? 'تم حذف المدين بنجاح',
        ));
        print("✅ تم حذف المدين بنجاح");
      } 
      // ⚠️ خطأ من الخادم أو غير معروف
      else {
        emit(DeleteDebtoreError(
          message: response.data['message'] ?? 'حدث خطأ غير معروف أثناء الحذف',
        ));
        print("❌ حدث خطأ أثناء الحذف: ${response.data['message']}");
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
          errorMessage = 'طلب الحذف غير صحيح.';
        } else if (statusCode == 401 || statusCode == 403) {
          errorMessage = 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجددًا.';
        } else if (statusCode == 404) {
          errorMessage = 'المستخدم المطلوب غير موجود.';
        } else if (statusCode == 500) {
          errorMessage = 'حدث خطأ في الخادم، حاول لاحقًا.';
        } else {
          errorMessage = 'استجابة غير متوقعة من الخادم.';
        }
      } else if (e.type == DioExceptionType.unknown) {
        errorMessage = 'تعذر الاتصال بالخادم، تحقق من اتصال الإنترنت.';
      }

      emit(DeleteDebtoreError(message: errorMessage));
    } catch (e) {
      print("❌ استثناء غير معروف: $e");
      emit(DeleteDebtoreError(message: 'حدث خطأ غير متوقع، يرجى المحاولة لاحقًا.'));
    }

    print("🟢 نهاية دالة deleteDebtore");
  }
}
