import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/Apis/dio_helper.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Profil/Cubit/profil_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Profil/Model/profile_model.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileInitial());

  Future<void> fetchProfile() async {
    emit(ProfileLoading());

    try {
      print("1️⃣ Before fetching token");

      final token = AppSharedPreferences.getToken;
      print("2️⃣ Got token: $token");

      if (token.isEmpty) {
        emit(ProfileError(masseg: 'User is not authenticated'));
        return;
      }

      print("3️⃣ Sending GET request with DioHelper");
      final response = await DioHelper.getData(
        url: Urls.profile,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print("4️⃣ Response received: ${response.data}");
      print("✅ Response status code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final Profile = ProfileResponse.fromJson(response.data);

        emit(ProfileSuccess(profileResponse: Profile));
      } else {
        emit(
          ProfileError(
            masseg: 'Failed with status code: ${response.statusCode}',
          ),
        );
      }
    } on DioException catch (e) {
      print("❌ Dio error while fetching products: $e");
      if (e.response != null) {
        print("Error response: ${e.response?.data}");
        print("Status code: ${e.response?.statusCode}");
      }
      emit(ProfileError(masseg: 'Exception occurred: ${e.message}'));
    } catch (e) {
      print("❌ Unknown error: $e");
      emit(ProfileError(masseg: 'Unknown error: $e'));
    }
  }
}
