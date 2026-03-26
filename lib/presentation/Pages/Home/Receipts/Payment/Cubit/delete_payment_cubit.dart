import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'delete_payment_state.dart';

class DeletPaymentCubit extends Cubit<DeletPaymentState> {
  DeletPaymentCubit() : super(DeletPaymentInitial());

  Future<void> deletePayment({required int id}) async {
    emit(DeletPaymentLoading());

    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(DeletPaymentError(message: '⚠️ المستخدم غير مصادق عليه.'));
        return;
      }

      final response = await Dio().delete(
        Urls.deletPayment(id),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
          validateStatus: (_) => true, // لقبول جميع الحالات
        ),
      );

      final data = response.data;
      final msg = data['message'] ?? 'حدث خطأ غير معروف';

      switch (response.statusCode) {
        case 200:
          if (data['successful'] == true) {
            emit(DeletPaymentSuccess(message: '✅ تم حذف الدفعة بنجاح'));
          } else {
            emit(DeletPaymentError(message: (msg)));
          }
          break;
        case 401:
          emit(DeletPaymentError(message: '⚠️ الرمز المميز غير صالح أو المستخدم غير مصادق عليه.'));
          break;
        case 403:
          emit(DeletPaymentError(message: (msg)));
          break;
        case 404:
          emit(DeletPaymentError(message: '❌ الدفعة المطلوبة غير موجودة.'));
          break;
        default:
          emit(DeletPaymentError(message: '❌ حدث خطأ غير معروف (Status: ${response.statusCode})'));
      }
    } on DioException catch (e) {
      emit(DeletPaymentError(message: '⚠️ خطأ في الاتصال: ${e.message}'));
    } catch (e) {
      emit(DeletPaymentError(message: '❌ حدث خطأ غير متوقع: $e'));
    }
  }

}
