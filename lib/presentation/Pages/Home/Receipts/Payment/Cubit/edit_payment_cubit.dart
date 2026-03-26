import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'edit_payment_state.dart';

class UpdatePaymentCubit extends Cubit<UpdatePaymentState> {
  UpdatePaymentCubit() : super(UpdatePaymentInitial());

  Future<void> updatePayment({
    required int paymentId,
    required int receiptId,
    required int paidAmount,
  }) async {
    emit(UpdatePaymentLoading());

    final token = AppSharedPreferences.getToken;
    if (token.isEmpty) {
      emit(UpdatePaymentError("⚠️ المستخدم غير مصادق عليه"));
      return;
    }

    try {
      print("🔹 Preparing form data for payment update");

      final response = await Dio().put(
        "${Urls.UpdatePayment}/$paymentId",
        data: {"receipt_id": receiptId, "paid_amount": paidAmount},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          validateStatus: (_) => true, // لقبول جميع الحالات
        ),
      );

      print("🔹 Response: status=${response.statusCode}, data=${response.data}");

      final msg = response.data['message'] ?? 'حدث خطأ غير معروف';

      switch (response.statusCode) {
        case 200:
        case 201:
          if (response.data['successful'] == true) {
            emit(UpdatePaymentSuccess("✅ تم تعديل الدفعة بنجاح"));
          } else {
            emit(UpdatePaymentError(_translateMessage(msg)));
          }
          break;
        case 400:
          emit(UpdatePaymentError("⚠️ البيانات غير صحيحة: $msg"));
          break;
        case 401:
          emit(UpdatePaymentError("⚠️ توكن غير صالح أو المستخدم غير مصادق عليه"));
          break;
        case 403:
          emit(UpdatePaymentError("🚫 غير مصرح لك بتعديل هذه الدفعة"));
          break;
        case 404:
          emit(UpdatePaymentError("❌ الدفعة المطلوبة غير موجودة"));
          break;
        default:
          emit(UpdatePaymentError("❌ حدث خطأ غير معروف (Status: ${response.statusCode})"));
      }
    } on DioException catch (e) {
      emit(UpdatePaymentError("⚠️ خطأ في الاتصال: ${e.message}"));
    } catch (e) {
      emit(UpdatePaymentError("❌ حدث خطأ غير متوقع: $e"));
    }
  }

  String _translateMessage(String msg) {
    switch (msg) {
      case "Invalid token":
        return "⚠️ التوكن غير صالح";
      case "ReceiptPayment Not Found":
        return "❌ الدفعة غير موجودة";
      case "You are not authorized to update this ReceiptPayment.":
        return "🚫 غير مصرح لك بتعديل هذه الدفعة";
      case "The selected receipt id is invalid.":
        return "⚠️ رقم الإيصال المختار غير صالح";
      default:
        return msg;
    }
  }
}
