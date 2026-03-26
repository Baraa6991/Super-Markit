// import 'package:bloc/bloc.dart';
// import 'package:dio/dio.dart';
// import 'package:supermarkit/Core/Apis/Urls.dart';
// import 'package:supermarkit/Core/Apis/dio_helper.dart';
// import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
// import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/diptor_state.dart';
// import 'package:supermarkit/presentation/Pages/Home/Debts/Model/diptor_model.dart';

// class DiptorCubit extends Cubit<DiptorState> {
//   DiptorCubit() : super(DiptorInitial());

//   int _currentPage = 1;
//   bool _isLoading = false;
//   bool _hasMore = true;
//   final List<Debtor> _allDebtors = [];

//   bool get canLoadMore => _hasMore && !_isLoading;
//   bool get isLoading => _isLoading;

//   Future<void> fetchAllDiptor({bool reset = false}) async {
//     if (_isLoading) return;

//     if (reset) {
//       _currentPage = 1;
//       _hasMore = true;
//       _allDebtors.clear();
//       emit(DiptorLoading());
//     } else {
//       if (!_hasMore) return;
//       emit(DiptorPaginationLoading(debtors: List<Debtor>.from(_allDebtors)));
//     }

//     _isLoading = true;

//     try {
//       final token = AppSharedPreferences.getToken;
//       if (token.isEmpty) {
//         emit(DiptorError(masseg: 'User is not authenticated'));
//         _isLoading = false;
//         return;
//       }

//       final response = await DioHelper.getData(
//         url: Urls.getDiptor,
//         query: {'page': _currentPage, 'items': 20},
//         headers: {
//           'Authorization': 'Bearer $token',
//           'Accept': 'application/json',
//         },
//       );

//       print('📄 Response Data Page $_currentPage: ${response.data}');

//       if (response.statusCode == 200) {
//         final result = DebtorsResponse.fromMap(response.data);

//         final newDebtors = result.data.debtors;

//         // دمج الصفحات
//         _allDebtors.addAll(newDebtors);

//         // تحديث معلومات الباجينيشن من الـ API
//         _hasMore = result.data.hasMorePages;
//         _currentPage = result.data.currentPage + 1;

//         print(
//           '✅ Loaded page: $_currentPage | hasMore: $_hasMore | total: ${_allDebtors.length}',
//         );

//         emit(DiptorSuccess(
//           debtorsResponse: DebtorsResponse(
//             successful: true,
//             message: result.message,
//             data: DebtorsData(
//               debtors: List<Debtor>.from(_allDebtors),
//               totalPages: result.data.totalPages,
//               currentPage: _currentPage,
//               hasMorePages: _hasMore,
//             ),
//             statusCode: result.statusCode,
//           ),
//         ));
//       } else {
//         emit(DiptorError(
//           masseg: 'Failed with status code: ${response.statusCode}',
//         ));
//       }
//     } on DioException catch (e) {
//       emit(DiptorError(masseg: 'Dio Error: ${e.message}'));
//     } catch (e) {
//       emit(DiptorError(masseg: 'Error: $e'));
//     } finally {
//       _isLoading = false;
//     }
//   }

//   List<DebtItem> getDebtsByDebtorId(int debtorId) {
//     final debtor = _allDebtors.firstWhere(
//       (d) => d.id == debtorId,
//       orElse: () => Debtor(
//         id: 0,
//         name: '',
//         isBlocked: false,
//         totalPrice: '0',
//         debts: Debts(
//           data: [],
//           pagination: Pagination(
//             totalPages: 0,
//             currentPage: 0,
//             hasMorePages: false,
//             totalItems: 0,
//           ),
//         ),
//       ),
//     );
//     return debtor.debts.data;
//   }
// }
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/Apis/dio_helper.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'diptor_state.dart';
import '../Model/diptor_model.dart';

class DiptorCubit extends Cubit<DiptorState> {
  DiptorCubit() : super(DiptorInitial());

  int _currentPage = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  final List<Debtor> _allDebtors = [];

  bool get canLoadMore => _hasMore && !_isLoading;
  bool get isLoading => _isLoading;

  Future<void> fetchAllDiptor({bool reset = false}) async {
    if (_isLoading) return;

    if (reset) {
      _currentPage = 1;
      _hasMore = true;
      _allDebtors.clear();
      emit(DiptorLoading());
    } else {
      if (!_hasMore) return;
      emit(DiptorPaginationLoading(debtors: List<Debtor>.from(_allDebtors)));
    }

    _isLoading = true;

    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(DiptorError(masseg: 'المستخدم غير مصرح له'));
        _isLoading = false;
        return;
      }

      final response = await DioHelper.getData(
        url: Urls.getDiptor,
        query: {'page': _currentPage, 'items': 20},
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('📄 بيانات الاستجابة الصفحة $_currentPage: ${response.data}');

      if (response.statusCode == 200) {
        final result = DebtorsResponse.fromMap(response.data);
        final newDebtors = result.data.debtors;

        // دمج الصفحات
        _allDebtors.addAll(newDebtors);

        // تحديث معلومات الباجينيشن من الـ API
        _hasMore = result.data.hasMorePages;
        _currentPage = result.data.currentPage + 1;

        print(
          '✅ تم تحميل الصفحة: $_currentPage | مزيد من الصفحات: $_hasMore | العدد الكلي: ${_allDebtors.length}',
        );

        emit(DiptorSuccess(
          debtorsResponse: DebtorsResponse(
            successful: true,
            message: result.message,
            data: DebtorsData(
              debtors: List<Debtor>.from(_allDebtors),
              totalPages: result.data.totalPages,
              currentPage: _currentPage,
              hasMorePages: _hasMore,
            ),
            statusCode: result.statusCode,
          ),
        ));
      } else {
        emit(DiptorError(
          masseg: 'فشل الطلب، رمز الحالة: ${response.statusCode}',
        ));
      }
    } on DioException catch (e) {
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
          errorMessage = 'طلب غير صحيح.';
        } else if (statusCode == 401 || statusCode == 403) {
          errorMessage = 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجددًا.';
        } else if (statusCode == 404) {
          errorMessage = 'المستخدم أو البيانات غير موجودة.';
        } else if (statusCode == 500) {
          errorMessage = 'حدث خطأ في الخادم، حاول لاحقًا.';
        } else {
          errorMessage = 'استجابة غير متوقعة من الخادم.';
        }
      } else if (e.type == DioExceptionType.unknown) {
        errorMessage = 'تعذر الاتصال بالخادم، تحقق من اتصال الإنترنت.';
      }

      emit(DiptorError(masseg: errorMessage));
    } catch (e) {
      emit(DiptorError(masseg: 'حدث خطأ غير متوقع، يرجى المحاولة لاحقًا.'));
    } finally {
      _isLoading = false;
    }
  }

  List<DebtItem> getDebtsByDebtorId(int debtorId) {
    final debtor = _allDebtors.firstWhere(
      (d) => d.id == debtorId,
      orElse: () => Debtor(
        id: 0,
        name: '',
        isBlocked: false,
        totalPrice: '0',
        debts: Debts(
          data: [],
          pagination: Pagination(
            totalPages: 0,
            currentPage: 0,
            hasMorePages: false,
            totalItems: 0,
          ),
        ),
      ),
    );
    return debtor.debts.data;
  }
}
