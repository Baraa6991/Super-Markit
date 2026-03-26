import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:supermarkit/Core/Apis/Urls.dart';
import 'package:supermarkit/Core/Apis/dio_helper.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Home/notification/model/notification_model.dart';
import 'package:supermarkit/presentation/Pages/Home/notification/cubit/notification_state.dart';

import 'package:shared_preferences/shared_preferences.dart';

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit() : super(NotificationInitial());

  final List<NotificationItem> notifications = [];
  int _currentPage = 1;
  bool isLoadingMore = false;
  bool hasMore = true;

  /// 🧹 تابع يتحقق كل 30 يوم ويمسح الإشعارات القديمة
  Future<void> clearOldNotificationsIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final lastClearDateString = prefs.getString(
      'last_clear_notifications_date',
    );
    final now = DateTime.now();

    if (lastClearDateString != null) {
      final lastClearDate = DateTime.parse(lastClearDateString);
      final difference = now.difference(lastClearDate).inDays;

     
      if (difference < 30) {
        return; 
      }
    }

    try {
      final response = await DioHelper.getData(
        url: Urls.deleteNotifications,
        headers: {
          'Accept': 'application/json',
          'X-CRON-TOKEN': 'mySuperSecretKey123',
        },
      );

      if (response.statusCode == 200) {
        await prefs.setString(
          'last_clear_notifications_date',
          now.toIso8601String(),
        );
        print("✅ Old notifications cleared successfully at $now");
      } else {
        print("⚠️ Failed to clear notifications: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Error clearing notifications: $e");
    }
  }

  /// 📨 جلب أول صفحة من الإشعارات
  Future<void> getAllNotifications() async {
    emit(NotificationLoading());
    _currentPage = 1;
    hasMore = true;
    notifications.clear();

    // ⬅️ استدعاء التابع هنا قبل جلب الإشعارات
    await clearOldNotificationsIfNeeded();

    try {
      final token = AppSharedPreferences.getToken;
      final response = await DioHelper.getData(
        url: '${Urls.getAllNotifications}?page=$_currentPage',
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = NotificationResponse.fromJson(response.data);
        notifications.addAll(data.data.notifications);
        hasMore = data.data.hasMorePages ?? false;
        emit(NotificationSuccess(response: data));
      } else {
        emit(NotificationError(message: 'Failed: ${response.statusCode}'));
      }
    } on DioException catch (e) {
      emit(NotificationError(message: 'Dio Error: ${e.message}'));
    } catch (e) {
      emit(NotificationError(message: 'Error: $e'));
    }
  }

  /// 📜 تحميل المزيد من الإشعارات (Pagination)
  Future<void> loadMoreNotifications() async {
    if (isLoadingMore || !hasMore) return;

    isLoadingMore = true;
    emit(NotificationLoadingMore());

    try {
      final token = AppSharedPreferences.getToken;
      final nextPage = _currentPage + 1;

      final response = await DioHelper.getData(
        url: '${Urls.getAllNotifications}?page=$nextPage',
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = NotificationResponse.fromJson(response.data);
        final newNotifications = data.data.notifications;

        if (newNotifications.isNotEmpty) {
          notifications.addAll(newNotifications);
          _currentPage = nextPage;
          hasMore = data.data.hasMorePages ?? false;
          emit(NotificationLoadMoreSuccess());
        } else {
          hasMore = false;
        }
      } else {
        emit(NotificationError(message: 'Failed: ${response.statusCode}'));
      }
    } catch (e) {
      emit(NotificationError(message: 'Error: $e'));
    } finally {
      isLoadingMore = false;
    }
  }
}
