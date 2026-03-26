import 'package:supermarkit/presentation/Pages/Home/notification/model/notification_model.dart';

abstract class NotificationState {}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationSuccess extends NotificationState {
  final NotificationResponse response;
  NotificationSuccess({required this.response});
}

class NotificationError extends NotificationState {
  final String message;
  NotificationError({required this.message});
}

class NotificationReadSuccess extends NotificationState {
  final NotificationResponse response;
  NotificationReadSuccess({required this.response});
}

// ⬇️ للحالات الجديدة
class NotificationLoadingMore extends NotificationState {}

class NotificationLoadMoreSuccess extends NotificationState {}
