import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'add_payment_state.dart';

class AddPaymentCubit extends Cubit<AddPaymentState> {
  AddPaymentCubit() : super(AddPaymentInitial());

  Future<void> addPayment({
    required int receiptId,
    required int paidAmount,
  }) async {
    emit(AddPaymentLoading());

    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(AddPaymentError('⚠️ المستخدم غير مصادق عليه.'));
        return;
      }

      final formData = FormData.fromMap({
        'receipt_id': receiptId,
        'paid_amount': paidAmount,
      });

      final response = await Dio().post(
        Urls.addpayment,
        data: formData,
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
        case 201:
        case 200:
          if (data['successful'] == true) {
            emit(AddPaymentSuccess('✅ تمت إضافة الدفعة بنجاح'));
          } else {
            emit(AddPaymentError(_translateMessage(msg)));
          }
          break;
        case 400:
          emit(AddPaymentError(_translateMessage(msg)));
          break;
        case 401:
          emit(AddPaymentError('⚠️ الرمز المميز غير صالح أو غير مصادق عليه.'));
          break;
        case 403:
          emit(AddPaymentError(_translateMessage(msg)));
          break;
        default:
          emit(AddPaymentError('❌ حدث خطأ غير معروف (Status: ${response.statusCode})'));
      }
    } on DioException catch (e) {
      emit(AddPaymentError('⚠️ خطأ في الاتصال: ${e.message}'));
    } catch (e) {
      emit(AddPaymentError('❌ حدث خطأ غير متوقع: $e'));
    }
  }

  /// إرسال عدة دفعات بالتسلسل
  Future<void> addPaymentsBatch({
    required int receiptId,
    required List<int> amounts,
  }) async {
    for (final amount in amounts) {
      await addPayment(receiptId: receiptId, paidAmount: amount);
    }
  }

  /// ترجمة بعض رسائل السيرفر إلى العربية
  String _translateMessage(String msg) {
    switch (msg) {
      case 'Invalid token':
        return '⚠️ الرمز المميز غير صالح.';
      case 'The selected receipt id is invalid.':
        return '❌ معرف الإيصال غير صالح.';
      case 'You are not authorized to create this payment. The receipt is cash':
        return '🚫 غير مصرح لك بإضافة دفعة، الإيصال نقدي.';
      case 'ReceiptPayment created successfully!':
        return '✅ تم إنشاء الدفعة بنجاح.';
      default:
        return msg;
    }
  }
}
