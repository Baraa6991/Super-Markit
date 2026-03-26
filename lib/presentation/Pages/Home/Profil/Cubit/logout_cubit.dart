import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/Apis/dio_helper.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'logout_state.dart';

class LogoutCubit extends Cubit<LogoutState> {
  LogoutCubit() : super(LogoutInitial());

  Future<void> logout() async {
    emit(LogoutLoading());
    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(LogoutError(message: 'User is not authenticated'));
        return;
      }

      final response = await DioHelper.postData(
        url: Urls.logout,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200 && response.data['successful'] == true) {
        // 🗑️ امسح التوكن فقط
        AppSharedPreferences.removeToken();
        AppSharedPreferences.removeUserId();

        emit(LogoutSuccess(message: response.data['message']));
      } else {
        emit(LogoutError(message: 'Logout failed with status code: ${response.statusCode}'));
      }
    } on DioException catch (e) {
      emit(LogoutError(message: e.message ?? 'Dio error'));
    } catch (e) {
      emit(LogoutError(message: e.toString()));
    }
  }
}
