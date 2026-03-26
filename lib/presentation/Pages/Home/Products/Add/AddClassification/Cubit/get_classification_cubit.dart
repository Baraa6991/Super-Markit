import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/get_classification_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Model/classification_model.dart';

class GetClassificationCubit extends Cubit<GetClassificationState> {
  GetClassificationCubit() : super(GetClassificationInitial());

  Classification? selectedClassification;

  Future<void> fetchClassification() async {
    emit(GetClassificationLoading());
    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(GetClassificationError("User not authenticated"));
        return;
      }

      final response = await Dio().get(
        Urls.facheClassification,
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

      if (response.statusCode == 200) {
        final classificationResponse = ClassificationResponse.fromJson(response.data);
        emit(GetClassificationSuccess(classificationResponse.data.classifications));
      } else {
        emit(GetClassificationError("Unexpected error: ${response.statusCode}"));
      }
    } on DioException catch (e) {
      emit(GetClassificationError(e.response?.data["message"] ?? "Network error"));
    } catch (e) {
      emit(GetClassificationError("Unexpected exception: $e"));
    }
  }

  void selectClassification(Classification classification) {
    selectedClassification = classification;
  }
}
