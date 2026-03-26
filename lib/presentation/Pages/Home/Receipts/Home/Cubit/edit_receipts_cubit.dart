import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'edit_receipts_state.dart';

class EditReceiptsCubit extends Cubit<EditReceiptsState> {
  EditReceiptsCubit() : super(EditReceiptsInitial());

  Future<void> editReceipts({
    required int id,
    required int price,
    required String paymentWay,
    required int ownerId,
  }) async {
    emit(EditReceiptsLoading());
    print("🟡 [EditReceiptsCubit] بدأ تنفيذ editReceipts...");

    try {
      final token = AppSharedPreferences.getToken;
      print("🔑 [Token]: $token");

      if (token.isEmpty) {
        print("❌ [Error]: المستخدم غير مصادق عليه");
        emit(EditReceiptsError(message: '⚠️ المستخدم غير مصادق عليه'));
        return;
      }

      final url = Urls.editReceipts(id);
      print("🌐 [PUT URL]: $url");
      print("📤 [Request Body]: {payment_way: $paymentWay, price: $price, owner_id: $ownerId}");

      final response = await Dio().put(
        url,
        data: {
          "payment_way": paymentWay,
          "price": price,
          "owner_id": ownerId,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      print("📥 [Response Status]: ${response.statusCode}");
      print("📥 [Response Data]: ${response.data}");

      final data = response.data;
      final msg = data['message'] ?? 'حدث خطأ غير معروف';

      switch (response.statusCode) {
        case 200:
          if (data['successful'] == true) {
            print("✅ [Success]: تم تحديث الفاتورة بنجاح");
            emit(EditReceiptsSuccess(
              message: '✅ تم تحديث الفاتورة بنجاح',
            ));
          } else {
            emit(EditReceiptsError(message: msg));
          }
          break;
        case 400:
          emit(EditReceiptsError(
            message: '⚠️ التحقق من البيانات فشل: ${data['data']?['payment_way'] ?? msg}',
          ));
          break;
        case 401:
          emit(EditReceiptsError(message: '⚠️ الرمز المميز غير صالح'));
          break;
        default:
          emit(EditReceiptsError(message: '❌ حدث خطأ غير معروف (رمز الحالة: ${response.statusCode})'));
      }
    } on DioException catch (e) {
      print("🔥 [DioException]: ${e.message}");
      if (e.response != null) {
        print("📥 [Error Response Data]: ${e.response?.data}");
        emit(EditReceiptsError(
          message: e.response?.data['message'] ?? 'فشل الطلب',
        ));
      } else {
        emit(EditReceiptsError(message: '⚠️ خطأ في الاتصال: ${e.message}'));
      }
    } catch (e) {
      print("💥 [Unexpected Error]: $e");
      emit(EditReceiptsError(message: '❌ حدث خطأ غير متوقع: $e'));
    }
  }
}
