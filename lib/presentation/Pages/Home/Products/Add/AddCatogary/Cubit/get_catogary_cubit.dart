import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/get_catogary_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Model/catogary_model.dart';

class CategoryCubit extends Cubit<CategoryState> {
  CategoryCubit() : super(CategoryInitial());

  Category? selectedCategory;

  Future<void> fetchCategories() async {
    print("🔹 [CategoryCubit] Starting fetchCategories...");
    emit(CategoryLoading());

    try {
      final token = AppSharedPreferences.getToken;
      print("2️⃣ [CategoryCubit] Got token: '$token'");

      if (token.isEmpty) {
        print("❌ [CategoryCubit] No token found, user not authenticated!");
        emit(CategoryError("User not authenticated"));
        return;
      }

      print("🔹 [CategoryCubit] Sending GET request to ${Urls.fatchCatogary}");
      final response = await Dio().get(
        Urls.fatchCatogary,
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
        "✅ [CategoryCubit] Response received with status: ${response.statusCode}",
      );
      print("📡 [CategoryCubit] Response data: ${response.data}");

      if (response.statusCode == 200) {
        final categoryResponse = CategoryResponse.fromJson(response.data);

        final categories = categoryResponse.data.categories;
        print("📋 [CategoryCubit] Parsed categories: $categories");

        emit(CategorySuccess(categories));
      } else {
        print("❌ [CategoryCubit] Unexpected status: ${response.statusCode}");
        emit(CategoryError("Unexpected error: ${response.statusCode}"));
      }
    } on DioException catch (e) {
      print("❌ [CategoryCubit] DioException caught: $e");
      if (e.response != null) {
        print(
          "📡 [CategoryCubit] DioException status: ${e.response?.statusCode}",
        );
        print("📡 [CategoryCubit] DioException data: ${e.response?.data}");
      } else {
        print(
          "⚠️ [CategoryCubit] DioException without response (network issue?)",
        );
      }
      emit(CategoryError(e.response?.data["message"] ?? "Network error"));
    } catch (e, stack) {
      print("❌ [CategoryCubit] Unexpected exception: $e");
      print("📜 [CategoryCubit] StackTrace: $stack");
      emit(CategoryError("Unexpected exception: $e"));
    }
  }

  void selectCategory(Category category) {
    selectedCategory = category;
    print("🔹 [CategoryCubit] Category selected: ${category.name}");
  }
}
