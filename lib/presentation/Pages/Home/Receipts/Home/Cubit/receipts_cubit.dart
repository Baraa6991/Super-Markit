import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/Apis/dio_helper.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Cubit/receipts_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Model/receipts_model.dart';

class ReceiptsCubit extends Cubit<ReceiptsState> {
  ReceiptsCubit() : super(ReceiptsInitial());

  int _currentPage = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  final List<Receipt> _allReceipts = [];

  bool get canLoadMore => _hasMore && !_isLoading;
  bool get isLoading => _isLoading;

  Future<void> fetchAllReceipts({bool reset = false}) async {
    if (_isLoading) return;
    if (!_hasMore && !reset) return;

    _isLoading = true;

    if (reset) {
      _currentPage = 1;
      _hasMore = true;
      _allReceipts.clear();
      emit(ReceiptsLoading());
    } else {
      emit(
        ReceiptsPaginationLoading(receipts: List<Receipt>.from(_allReceipts)),
      );
    }

    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(ReceiptsError(masseg: 'User is not authenticated'));
        return;
      }

      final response = await DioHelper.getData(
        url: Urls.receipts,
        query: {'page': _currentPage, 'items': 20},
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final receiptsResponse = ReceiptResponse.fromJson(response.data);
        final receipts = receiptsResponse.data?.receipts ?? [];

        if (receipts.isEmpty) {
          _hasMore = false;
        } else {
          _allReceipts.addAll(receipts);
          _currentPage++;
        }

        emit(
          ReceiptsSuccess(
            receiptResponse: ReceiptResponse(
              successful: receiptsResponse.successful,
              message: receiptsResponse.message,
              data: ReceiptData(
                receipts: List<Receipt>.from(_allReceipts),
                totalPages: receiptsResponse.data?.totalPages ?? 1,
                currentPage: _currentPage - 1,
                hasMorePages: _hasMore,
              ),
              statusCode: receiptsResponse.statusCode,
            ),
          ),
        );
      } else {
        emit(
          ReceiptsError(
            masseg: 'Failed with status code: ${response.statusCode}',
          ),
        );
      }
    } on DioException catch (e) {
      emit(ReceiptsError(masseg: 'Dio Exception: ${e.message}'));
    } catch (e) {
      emit(ReceiptsError(masseg: 'Unknown error: $e'));
    } finally {
      _isLoading = false;
    }
  }

  // 🔹 لجلب تفاصيل فاتورة معينة (لا تغيير عليها)
  Future<void> fetchReceiptDetails(int receiptId) async {
    try {
      emit(ReceiptsLoading());

      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(ReceiptsError(masseg: 'User is not authenticated'));
        return;
      }

      final url = "${Urls.receipts}/$receiptId";
      final response = await DioHelper.getData(
        url: url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final receipt = Receipt.fromJson(response.data['data']);
        emit(ReceiptDetailsLoaded(receipt));
      } else {
        emit(
          ReceiptsError(
            masseg: 'Failed with status code: ${response.statusCode}',
          ),
        );
      }
    } on DioException catch (e) {
      emit(ReceiptsError(masseg: "DioException: ${e.message}"));
    } catch (e) {
      emit(ReceiptsError(masseg: "فشل في جلب تفاصيل الفاتورة"));
    }
  }
}
