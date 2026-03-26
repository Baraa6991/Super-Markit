import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'delete_receipts_state.dart';

class DeleteReceiptsCubit extends Cubit<DeleteReceiptsState> {
  DeleteReceiptsCubit() : super(DeleteReceiptsInitial());

  Future<void> deleteReceipts({required int id}) async {
    emit(DeleteReceiptsLoading());

    try {
      final token = AppSharedPreferences.getToken;

      if (token.isEmpty) {
        emit(DeleteReceiptsError(message: '⚠️ المستخدم غير مصادق عليه'));
        return;
      }

      final response = await Dio().delete(
        Urls.deleteReceipts(id),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
          validateStatus: (_) => true,
        ),
      );

      final data = response.data;
      final msg = data['message'] ?? 'حدث خطأ غير معروف';

      switch (response.statusCode) {
        case 200:
          if (data['successful'] == true) {
            emit(DeleteReceiptsSuccess(message: '✅ تم حذف الفاتورة بنجاح'));
          } else {
            emit(DeleteReceiptsError(message: msg));
          }
          break;
        case 401:
          emit(
            DeleteReceiptsError(
              message: '⚠️ الرمز المميز غير صالح أو المستخدم غير مصادق عليه',
            ),
          );
          break;
        case 404:
          emit(DeleteReceiptsError(message: '❌ الفاتورة المطلوبة غير موجودة'));
          break;
        default:
          emit(
            DeleteReceiptsError(
              message:
                  '❌ حدث خطأ غير معروف (رمز الحالة: ${response.statusCode})',
            ),
          );
      }
    } on DioException catch (e) {
      emit(DeleteReceiptsError(message: '⚠️ خطأ في الاتصال: ${e.message}'));
    } catch (e) {
      emit(DeleteReceiptsError(message: '❌ حدث خطأ غير متوقع: $e'));
    }
  }
}
