// notification_count_cubit.dart
import 'package:bloc/bloc.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationCountCubit extends Cubit<int> {
  NotificationCountCubit() : super(0) {
    _listenForNotifications();
  }

  void _listenForNotifications() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      emit(state + 1);
    });
  }

  void resetCount() => emit(0);
}
