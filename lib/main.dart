import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/Apis/dio_helper.dart';
import 'package:supermarkit/Core/Apis/firebase_fun.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/presentation/Pages/Auth/Login/Pages/LogIn.dart';
import 'package:supermarkit/presentation/Pages/Auth/Login/Cubit/login_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/NavigationBarWidged/navigationBarWidget.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/image_packer_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Profil/Cubit/notification_cubit_profile.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Cubit/receipts_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSharedPreferences.init();
  print("Token at start: ${AppSharedPreferences.getToken}");
  print("Has token: ${AppSharedPreferences.hasToken}");

  await Firebase.initializeApp();
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print("📩 إشعار foreground: ${message.notification?.title}");
  });

  setupForegroundMessageListener();
  setupOnMessageOpenedAppListener();
  await requestNotificationPermission();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await getFcmToken();
  await Supabase.initialize(
    url: "https://gozfigxltymmookkrmyg.supabase.co",
    anonKey:
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdvemZpZ3hsdHltbW9va2tybXlnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTkwMTIyNTUsImV4cCI6MjA3NDU4ODI1NX0.DZIdQ92w7PPpff00ZPNEFnmdcQJ7rLSG3Ui9w6n0DNA",
  );
  DioHelper.init();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LoginCubit()),
        BlocProvider(create: (_) => ImagePickerCubit()),
        // BlocProvider(create: (_) => PaymentCubit()),
        BlocProvider(create: (_) => ReceiptsCubit()..fetchAllReceipts()),
         BlocProvider(create: (_) => NotificationCountCubit()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'البشير ماركت',
            theme: ThemeData(primarySwatch: Colors.blue),
            home:
                AppSharedPreferences.hasToken
                    ? NavigationBarwidget(token: AppSharedPreferences.getToken)
                    : const Login(),
          );
        },
      ),
    );
  }
}
