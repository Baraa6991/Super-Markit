import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'add_receipts_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Model/add_receipts_model.dart';

class AddReceiptsCubit extends Cubit<AddReceiptsState> {
  AddReceiptsCubit() : super(AddReceiptsInitial());

  Future<void> addReceipts({
    required int price,
    required String paymentWay, // "cash" | "deferred"
    int? ownerId,
    String? ownerName, // لا ترسله مع owner_id
    int? paidAmount, // نرسله فقط إذا deferred
    List<String>? imagePaths,
  }) async {
    emit(AddReceiptsLoading());

    try {
      final formData = FormData();
      formData.fields.add(MapEntry('price', price.toString()));
      formData.fields.add(MapEntry('payment_way', paymentWay));

      if (paymentWay == "deferred" && paidAmount != null) {
        formData.fields.add(MapEntry('paid_amount', paidAmount.toString()));
      }

      if (ownerId != null) {
        formData.fields.add(MapEntry('owner_id', ownerId.toString()));
      } else if (ownerName != null && ownerName.isNotEmpty) {
        formData.fields.add(MapEntry('owner_name', ownerName));
      }

      if (imagePaths != null && imagePaths.isNotEmpty) {
        for (int i = 0; i < imagePaths.length; i++) {
          final path = imagePaths[i];
          formData.files.add(
            MapEntry(
              'images[$i]',
              await MultipartFile.fromFile(
                path,
                filename: path.split('/').last,
              ),
            ),
          );
        }
      }

      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(AddReceiptsError(masseg: "⚠️ المستخدم غير مصادق عليه"));
        return;
      }

      final dio = Dio(
        BaseOptions(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'multipart/form-data',
          },
          validateStatus: (_) => true,
        ),
      );

      final response = await dio.post(Urls.addReceipts, data: formData);
      final data = response.data;

      switch (response.statusCode) {
        case 200:
        case 201:
          final parsed = AddReceiptResponse.fromJson(data);
          if (parsed.successful && parsed.data?.receipt != null) {
            emit(AddReceiptsSuccess(parsed.data!.receipt!.id));
          } else {
            emit(AddReceiptsError(
                masseg: parsed.message.isNotEmpty
                    ? parsed.message
                    : "تم إنشاء الفاتورة لكن لم يتم العثور على رقم الفاتورة"));
          }
          break;
        case 400:
          String msg = "⚠️ تحقق من البيانات المدخلة";
          if (data['data'] != null) {
            data['data'].forEach((key, value) {
              msg += "\n$key: $value";
            });
          } else if (data['message'] != null) {
            msg = data['message'];
          }
          emit(AddReceiptsError(masseg: msg));
          break;
        case 401:
          emit(AddReceiptsError(masseg: "⚠️ توكن غير صالح أو المستخدم غير مصادق عليه"));
          break;
        default:
          emit(AddReceiptsError(
              masseg: "❌ حدث خطأ غير معروف (رمز الحالة: ${response.statusCode})"));
      }
    } on DioException catch (e) {
      emit(AddReceiptsError(masseg: "⚠️ خطأ في الاتصال: ${e.message}"));
    } catch (e) {
      emit(AddReceiptsError(masseg: "❌ حدث خطأ غير متوقع: $e"));
    }
  }
}
