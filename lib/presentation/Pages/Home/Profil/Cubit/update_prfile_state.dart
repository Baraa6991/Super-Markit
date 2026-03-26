import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/Apis/dio_helper.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/Profil/Cubit/update_profile_state.dart';

class ProfileEditCubit extends Cubit<ProfileEditState> {
  ProfileEditCubit() : super(ProfileEditInitial());

  /// 🧩 تحديث الاسم الأول واسم العائلة
  Future<void> updateName({String? firstName, String? lastName}) async {
    emit(ProfileEditLoading());
    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(ProfileEditError(message: '⚠️ المستخدم غير مصادق عليه.'));
        return;
      }

      final formData = FormData.fromMap({
        if (firstName != null && firstName.isNotEmpty) 'first_name': firstName,
        if (lastName != null && lastName.isNotEmpty) 'last_name': lastName,
      });

      print("🟦 Sending name update request with data: ${formData.fields}");

      final response = await DioHelper.postFormData(
        url: Urls.updateprofile,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        postData: formData,
      );

      print("📩 Response: ${response.data}");

      _handleProfileResponse(response);
    } on DioException catch (e) {
      print("❌ DioException: ${e.message}");
      emit(ProfileEditError(message: _translateMessage(e.response?.data['message'] ?? e.message ?? 'حدث خطأ في الشبكة.')));
    } catch (e) {
      print("❌ Unexpected Error: $e");
      emit(ProfileEditError(message: 'حدث خطأ غير متوقع: $e'));
    }
  }

  /// 🧩 تحديث صورة الملف الشخصي
  Future<void> updateImage(File imageFile) async {
    emit(ProfileEditLoading());
    try {
      final token = AppSharedPreferences.getToken;
      if (token.isEmpty) {
        emit(ProfileEditError(message: '⚠️ المستخدم غير مصادق عليه.'));
        return;
      }

      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: 'profile.png',
        ),
      });

      print("🟦 Uploading profile image: ${imageFile.path}");

      final response = await DioHelper.postFormData(
        url: Urls.updateprofile,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        postData: formData,
      );

      print("📩 Response: ${response.data}");

      _handleProfileResponse(response);
    } on DioException catch (e) {
      print("❌ DioException: ${e.message}");
      emit(ProfileEditError(message: _translateMessage(e.response?.data['message'] ?? e.message ?? 'حدث خطأ في الشبكة.')));
    } catch (e) {
      print("❌ Unexpected Error: $e");
      emit(ProfileEditError(message: 'حدث خطأ غير متوقع: $e'));
    }
  }

  /// 🎯 دالة موحدة لمعالجة الاستجابة من السيرفر
  void _handleProfileResponse(Response response) {
    final data = response.data;
    if (response.statusCode == 200 && data['successful'] == true) {
      emit(
        ProfileEditSuccess(
          message: _translateMessage(data['message']),
          imageUrl: data['data']['user']['image'],
        ),
      );
    } else if (data['status_code'] == 401) {
      emit(ProfileEditError(message: _translateMessage(data['message'])));
    } else {
      emit(
        ProfileEditError(
          message: _translateMessage(data['message'] ?? 'حدث خطأ غير معروف.'),
        ),
      );
    }
  }

  /// 🌍 ترجمة الرسائل القادمة من الـ API إلى العربية
  String _translateMessage(String msg) {
    switch (msg) {
      case 'Unauthenticated':
        return '⚠️ انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجددًا.';
      case 'profile updated successfully':
        return '✅ تم تحديث الملف الشخصي بنجاح.';
      case 'Invalid token':
        return '⚠️ الرمز المميز غير صالح.';
      default:
        return msg.isNotEmpty ? msg : 'حدث خطأ غير متوقع.';
    }
  }
}
