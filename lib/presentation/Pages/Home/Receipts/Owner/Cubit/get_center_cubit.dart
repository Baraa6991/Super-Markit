import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/get_center_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/model/center_model.dart';

class GetCenterCubit extends Cubit<GetCenterState> {
  GetCenterCubit() : super(CenterInitial());

  Owner? selectedCenter;

  Future<void> fetchCenter() async {
    print("🔹 [CenterCubit] Starting fetchCenter...");
    emit(CenterLoading());

    try {
      final token = AppSharedPreferences.getToken;
      print("2️⃣ [CenterCubit] Got token: '$token'");

      if (token.isEmpty) {
        print("❌ [CenterCubit] No token found, user not authenticated!");
        emit(CenterError("User not authenticated"));
        return;
      }

      print("🔹 [CenterCubit] Sending GET request to ${Urls.getOwnar}");
      final response = await Dio().get(
        Urls.getOwnar,
        queryParameters: {
          "page": 1,
          "items": 50,
          "column": "name",
          "direction": "asc",
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Accept": "application/json",
          },
        ),
      );

      print(
        "✅ [CenterCubit] Response received with status: ${response.statusCode}",
      );
      print("📡 [CenterCubit] Response data: ${response.data}");

      if (response.statusCode == 200) {
        final CenterResponse = OwnersResponse.fromJson(response.data);

        final Center = CenterResponse.data.owners;
        print("📋 [CenterCubit] Parsed Center: $Center");

        emit(CenterSuccess(Center));
      } else {
        print("❌ [CenterCubit] Unexpected status: ${response.statusCode}");
        emit(CenterError("Unexpected error: ${response.statusCode}"));
      }
    } on DioException catch (e) {
      print("❌ [CenterCubit] DioException caught: $e");
      if (e.response != null) {
        print(
          "📡 [CenterCubit] DioException status: ${e.response?.statusCode}",
        );
        print("📡 [CenterCubit] DioException data: ${e.response?.data}");
      } else {
        print(
          "⚠️ [CenterCubit] DioException without response (network issue?)",
        );
      }
      emit(CenterError(e.response?.data["message"] ?? "Network error"));
    } catch (e, stack) {
      print("❌ [CenterCubit] Unexpected exception: $e");
      print("📜 [CenterCubit] StackTrace: $stack");
      emit(CenterError("Unexpected exception: $e"));
    }
  }

  void selectCenter(Owner Center) {
    selectedCenter = Center;
    print("🔹 [CenterCubit] Center selected: ${Center.name}");
  }
}
