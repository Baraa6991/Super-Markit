// import 'package:bloc/bloc.dart';
// import 'package:dio/dio.dart';
// import 'package:supermarkit/Core/Apis/Urls.dart';
// import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
// import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/edit_debtore_state.dart';

// class EditDebtoreCubit extends Cubit<EditDebtoreState> {
//   EditDebtoreCubit() : super(EditDebtoreInitial());

//   Future<void> editDebtore({required int id, required String newName}) async {
//     emit(EditDebtoreLoading());

//     try {
//       final token = AppSharedPreferences.getToken;
//       if (token.isEmpty) {
//         emit(EditDebtoreError(message: 'User is not authenticated'));
//         return;
//       }

//       print("🔹 Sending PUT request to ${Urls.editDebtore(id)} with name=$newName");

//       final response = await Dio().put(
//         Urls.editDebtore(id), 
//         data: {
//           "name": newName, 
//         },
//         options: Options(
//           headers: {
//             'Authorization': 'Bearer $token',
//             'Accept': 'application/json',
//             'Content-Type': 'application/x-www-form-urlencoded',
//           },
//         ),
//       );

//       print("🔹 Response: ${response.data}");

//       if (response.statusCode == 200 && response.data['successful'] == true) {
//         emit(EditDebtoreSuccess(
//           message: response.data['message'] ?? 'تمت العملية بنجاح',
//         ));
//       } else {
//         emit(EditDebtoreError(
//           message: response.data['message'] ?? 'Unknown error occurred',
//         ));
//       }
//     } on DioException catch (e) {
//       if (e.response != null) {
//         emit(EditDebtoreError(
//           message: e.response?.data['message'] ?? 'Request failed',
//         ));
//       } else {
//         emit(EditDebtoreError(message: 'Network error: ${e.message}'));
//       }
//     } catch (e) {
//       emit(EditDebtoreError(message: 'An unexpected error occurred: $e'));
//     }
//   }
// }
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'edit_debtore_state.dart';

class EditDebtoreCubit extends Cubit<EditDebtoreState> {
  EditDebtoreCubit() : super(EditDebtoreInitial());

  Future<void> editDebtore({required int id, required String newName}) async {
    emit(EditDebtoreLoading());

    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(EditDebtoreError(message: 'المستخدم غير مصرح له'));
        return;
      }

      print("🔹 إرسال طلب تعديل إلى ${Urls.editDebtore(id)} مع الاسم الجديد: $newName");

      final response = await Dio().put(
        Urls.editDebtore(id), 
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

      print("🔹 بيانات الاستجابة: ${response.data}");

      if (response.statusCode == 200 && response.data['successful'] == true) {
        emit(EditDebtoreSuccess(
          message: response.data['message'] ?? 'تم تعديل اسم المدين بنجاح',
        ));
      } else if (response.statusCode == 400) {
        emit(EditDebtoreError(
          message: response.data['message'] ?? 'خطأ في البيانات المدخلة',
        ));
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        emit(EditDebtoreError(
          message: response.data['message'] ?? 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجددًا',
        ));
      } else if (response.statusCode == 500) {
        emit(EditDebtoreError(
          message: 'حدث خطأ في الخادم، يرجى المحاولة لاحقًا',
        ));
      } else {
        emit(EditDebtoreError(
          message: response.data['message'] ?? 'حدث خطأ غير معروف',
        ));
      }
    } on DioException catch (e) {
      if (e.response != null) {
        emit(EditDebtoreError(
          message: e.response?.data['message'] ?? 'فشل الطلب، يرجى المحاولة لاحقًا',
        ));
      } else {
        emit(EditDebtoreError(message: 'خطأ في الاتصال: ${e.message}'));
      }
    } catch (e) {
      emit(EditDebtoreError(message: 'حدث خطأ غير متوقع، يرجى المحاولة لاحقًا'));
    }
  }
}
