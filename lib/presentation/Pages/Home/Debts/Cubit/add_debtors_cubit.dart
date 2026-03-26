// import 'package:bloc/bloc.dart';
// import 'package:dio/dio.dart';
// import 'package:supermarkit/Core/Apis/Urls.dart';
// import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
// import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/add_debtors_state.dart';

// class AddDebtorUICubit extends Cubit<AddDebtorUIState> {
//   AddDebtorUICubit() : super(AddDebtorUIState.initial());

//   /// تحديث اسم المدين
//   void updateName(String name) {
//     emit(state.copyWith(name: name));
//   }

//   /// تحديث حالة ممنوع (0 = لا, 1 = نعم)
//   void updateIsBlocked(int value) {
//     emit(state.copyWith(isBlocked: value));
//   }

//   /// إرسال البيانات للـ API
//   Future<void> submit() async {
//     if (state.name.trim().isEmpty) {
//       emit(state.copyWith(error: 'الرجاء إدخال اسم المدين'));
//       return;
//     }

//     emit(state.copyWith(isLoading: true, error: ''));

//     try {
//       final token = AppSharedPreferences.getToken;
//       if (token.isEmpty) {
//         emit(state.copyWith(isLoading: false, error: 'المستخدم غير مصرح'));
//         return;
//       }

//       final formData = FormData.fromMap({
//         'name': state.name,
//         'is_blocked': state.isBlocked,
//       });

//       final response = await Dio().post(
//         Urls.addDebtors,
//         data: formData,
//         options: Options(
//           headers: {
//             'Authorization': 'Bearer $token',
//             'Accept': 'application/json',
//           },
//         ),
//       );

//       if (response.statusCode == 201 && response.data['successful'] == true) {
//         emit(state.copyWith(isLoading: false, isSuccess: true));
//       } else {
//         emit(
//           state.copyWith(
//             isLoading: false,
//             error: response.data['message'] ?? 'حدث خطأ غير معروف',
//           ),
//         );
//       }
//     } on DioException catch (e) {
//       emit(
//         state.copyWith(isLoading: false, error: 'Network error: ${e.message}'),
//       );
//     } catch (e) {
//       emit(state.copyWith(isLoading: false, error: 'حدث خطأ غير متوقع: $e'));
//     }
//   }
// }
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/add_debtors_state.dart';

class AddDebtorUICubit extends Cubit<AddDebtorUIState> {
  AddDebtorUICubit() : super(AddDebtorUIState.initial());

  /// تحديث اسم المدين
  void updateName(String name) {
    emit(state.copyWith(name: name));
  }

  /// تحديث حالة ممنوع (0 = لا, 1 = نعم)
  void updateIsBlocked(int value) {
    emit(state.copyWith(isBlocked: value));
  }

  /// إرسال البيانات للـ API
  Future<void> submit() async {
    // التحقق من الاسم
    if (state.name.trim().isEmpty) {
      emit(state.copyWith(error: 'الرجاء إدخال اسم المدين'));
      return;
    }

    emit(state.copyWith(isLoading: true, error: ''));

    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(
          state.copyWith(
            isLoading: false,
            error: 'المستخدم غير مصرح له بالدخول',
          ),
        );
        return;
      }

      final formData = FormData.fromMap({
        'name': state.name,
        'is_blocked': state.isBlocked,
      });

      final response = await Dio().post(
        Urls.addDebtors,
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      // ✅ في حال تم الإضافة بنجاح
      if (response.statusCode == 201 && response.data['successful'] == true) {
        emit(state.copyWith(isLoading: false, isSuccess: true));
      } else {
        // ❌ في حال فشل الإضافة من السيرفر
        emit(
          state.copyWith(
            isLoading: false,
            error:
                response.data['message'] ?? 'حدث خطأ غير معروف أثناء الإضافة',
          ),
        );
      }
    } on DioException catch (e) {
      String errorMessage = 'حدث خطأ في الاتصال بالخادم، يرجى المحاولة لاحقًا.';

      if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'انتهت مهلة الاتصال بالخادم.';
      } else if (e.type == DioExceptionType.sendTimeout) {
        errorMessage = 'انتهت مهلة إرسال البيانات.';
      } else if (e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'انتهت مهلة استلام الرد من الخادم.';
      } else if (e.type == DioExceptionType.badResponse) {
        if (e.response?.statusCode == 400) {
          errorMessage = 'البيانات المدخلة غير صحيحة.';
        } else if (e.response?.statusCode == 401) {
          errorMessage = 'انتهت صلاحية الجلسة، الرجاء تسجيل الدخول مجددًا.';
        } else if (e.response?.statusCode == 404) {
          errorMessage = 'العنوان المطلوب غير موجود.';
        } else if (e.response?.statusCode == 500) {
          errorMessage = 'حدث خطأ في الخادم، حاول لاحقًا.';
        } else {
          errorMessage = 'استجابة غير متوقعة من الخادم.';
        }
      } else if (e.type == DioExceptionType.unknown) {
        errorMessage = 'تعذر الاتصال بالخادم، تحقق من الإنترنت.';
      }

      emit(state.copyWith(isLoading: false, error: errorMessage));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          error: 'حدث خطأ غير متوقع، يرجى المحاولة لاحقًا.',
        ),
      );
    }
  }
}
