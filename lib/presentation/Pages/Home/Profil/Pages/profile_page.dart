import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Auth/Login/Pages/LogIn.dart';
import 'package:supermarkit/presentation/Pages/Home/Profil/Cubit/logout_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Profil/Cubit/logout_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Profil/Cubit/notification_cubit_profile.dart';
import 'package:supermarkit/presentation/Pages/Home/Profil/Cubit/profil_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Profil/Cubit/profile_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Profil/Cubit/update_prfile_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Profil/Cubit/update_profile_state.dart';
import 'package:supermarkit/presentation/Pages/Home/notification/page/notification_page.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class ProfilePage extends StatelessWidget {
  final String token;
  const ProfilePage({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    final role = AppSharedPreferences.getRole;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ProfileCubit()..fetchProfile()),
        BlocProvider(create: (context) => ProfileEditCubit()),
        BlocProvider(create: (context) => LogoutCubit()),
        // BlocProvider(create: (_) => NotificationCountCubit()),
      ],
      child: Scaffold(
        backgroundColor: AppColors.pagebackground,
        appBar: AppBar(
          backgroundColor: AppColors.pagebackground,
          centerTitle: true,
          title: AuthText(
            text: 'الملف الشخصي',
            size: 30,
            color: AppColors.backgroundColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: MultiBlocListener(
          listeners: [
            BlocListener<ProfileCubit, ProfileState>(
              listener: (context, state) {
                if (state is ProfileError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.masseg),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
            BlocListener<ProfileEditCubit, ProfileEditState>(
              listener: (context, state) {
                if (state is ProfileEditSuccess) {
                  context.read<ProfileCubit>().fetchProfile();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else if (state is ProfileEditError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
          ],
          child: BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, state) {
              if (state is ProfileLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is ProfileSuccess) {
                return ListView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  children: [
                    SizedBox(height: 80.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundImage:
                              state.profileResponse.data?.user?.image == null
                                  ? AssetImage('assets/photo_2025-10-12_19-07-09.jpg') as ImageProvider
                                  : NetworkImage(
                                    state.profileResponse.data!.user!.image!,
                                  ),
                        ),
                        IconButton(
                          onPressed: () async {
                            final pickedFile = await ImagePicker().pickImage(
                              source: ImageSource.gallery,
                            );
                            if (pickedFile != null) {
                              File imageFile = File(pickedFile.path);
                              context.read<ProfileEditCubit>().updateImage(
                                imageFile,
                              );
                            }
                          },
                          icon: const Icon(Icons.camera_alt_outlined),
                        ),
                      ],
                    ),
                    SizedBox(height: 50.h),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.primaryColors,
                          width: 3,
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(15.r)),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AuthText(
                              text:
                                  '${state.profileResponse.data?.user?.firstName ?? ''} ${state.profileResponse.data?.user?.lastName ?? ''}',
                              size: 20,
                              color: AppColors.backgroundColor,
                              fontWeight: FontWeight.w700,
                            ),
                            IconButton(
                              onPressed: () async {
                                final result = await showDialog<
                                  Map<String, String>
                                >(
                                  context: context,
                                  builder: (_) {
                                    final firstController =
                                        TextEditingController();
                                    final lastController =
                                        TextEditingController();

                                    return StatefulBuilder(
                                      builder: (context, setState) {
                                        return AlertDialog(
                                          title: const Text('تعديل الاسم'),
                                          content: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              TextField(
                                                controller: firstController,
                                                decoration:
                                                    const InputDecoration(
                                                      labelText: 'الاسم الأول',
                                                    ),
                                              ),
                                              TextField(
                                                controller: lastController,
                                                decoration:
                                                    const InputDecoration(
                                                      labelText: 'الاسم الأخير',
                                                    ),
                                              ),
                                            ],
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed:
                                                  () => Navigator.pop(context),
                                              child: const Text('إلغاء'),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                final first =
                                                    firstController.text.trim();
                                                final last =
                                                    lastController.text.trim();

                                                if (first.isEmpty ||
                                                    last.isEmpty) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'يرجى ملء كلا الحقلين قبل الحفظ',
                                                      ),
                                                      backgroundColor:
                                                          Colors.red,
                                                    ),
                                                  );
                                                  return; // لا يغلق الـ Dialog
                                                }

                                                Navigator.pop(context, {
                                                  'first_name': first,
                                                  'last_name': last,
                                                });
                                              },
                                              child: const Text('حفظ'),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                );

                                if (result != null) {
                                  context.read<ProfileEditCubit>().updateName(
                                    firstName: result['first_name'],
                                    lastName: result['last_name'],
                                  );
                                }
                              },

                              icon: const Icon(Icons.edit),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 30.h),
                    Container(
                      height: 50,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.primaryColors,
                          width: 3,
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(15.r)),
                      ),
                      child: Center(
                        child: AuthText(
                          text: state.profileResponse.data?.user?.email ?? '',
                          size: 20,
                          color: AppColors.backgroundColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(height: 30.h),
                    if (role == "admin")
                      BlocBuilder<NotificationCountCubit, int>(
                        builder: (context, count) {
                          return InkWell(
                            onTap: () async {
                              context
                                  .read<NotificationCountCubit>()
                                  .resetCount();

                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const NotificationPage(),
                                ),
                              );
                            },
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  height: 50,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.primaryColors,
                                      width: 3,
                                    ),
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(15.r),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.notifications_none,
                                        color: Colors.amber,
                                        size: 30.r,
                                      ),
                                      SizedBox(width: 20.w),
                                      AuthText(
                                        text: "Notifications",
                                        size: 20,
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        textAlign: TextAlign.left,
                                      ),
                                    ],
                                  ),
                                ),

                                if (count > 0)
                                  Positioned(
                                    top: -5,
                                    left: -5,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '$count',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),

                    SizedBox(height: 60.h),
                    BlocConsumer<LogoutCubit, LogoutState>(
                      listener: (context, state) {
                        if (state is LogoutSuccess) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(state.message),
                              backgroundColor: Colors.green,
                            ),
                          );

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const Login(),
                            ),
                          );
                        } else if (state is LogoutError) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(state.message),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      builder: (context, state) {
                        if (state is LogoutLoading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        return GestureDetector(
                          onTap: () {
                            final logoutCubit = context.read<LogoutCubit>();
                            showDialog(
                              context: context,
                              builder:
                                  (dialogContext) => AlertDialog(
                                    title: const Text("تسجيل الخروج"),
                                    content: const Text(
                                      "هل تريد تسجيل الخروج؟",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed:
                                            () => Navigator.pop(dialogContext),
                                        child: const Text("إلغاء"),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(dialogContext);
                                          logoutCubit.logout();
                                        },
                                        child: const Text(
                                          "تأكيد",
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ),
                                    ],
                                  ),
                            );
                          },

                          child: OnBordingContainer(
                            height: 50,
                            color: AppColors.primaryColors,
                            widget: AuthText(
                              text: 'تسجيل الخروج',
                              size: 15,
                              color: AppColors.colorsSearsh,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              } else {
                return const Center(child: Text("لا يوجد بيانات"));
              }
            },
          ),
        ),
      ),
    );
  }
}
