import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Pages/depts_page.dart';
import 'package:supermarkit/presentation/Pages/Home/NavigationBarWidged/navigation_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Home/Page/products_page.dart';
import 'package:supermarkit/presentation/Pages/Home/Profil/Cubit/notification_cubit_profile.dart';
import 'package:supermarkit/presentation/Pages/Home/Profil/Pages/profile_page.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Pages/receipts_page.dart';

class NavigationBarwidget extends StatefulWidget {
  final String token;
  // final int userId;
  const NavigationBarwidget({
    super.key,
    required this.token,
    // required this.userId,
  });

  @override
  State<NavigationBarwidget> createState() => _NavigationBarwidgetState();
}

class _NavigationBarwidgetState extends State<NavigationBarwidget> {
  final List<Widget> pages = [];

  @override
  void initState() {
    super.initState();
    pages.addAll([
      ProductsPage(token: widget.token),
      ReceiptsPage(token: widget.token),
      DeptsPage(token: widget.token),
      ProfilePage(token: widget.token),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NavigationCubit(),
      child: BlocBuilder<NavigationCubit, int>(
        builder: (context, state) {
          return Scaffold(
            body: pages[state],
            bottomNavigationBar: BlocBuilder<NotificationCountCubit, int>(
              builder: (context, count) {
                return BottomNavigationBar(
                  currentIndex: state,
                  onTap: (index) {
                    context.read<NavigationCubit>().changePage(index);
                  },
                  selectedItemColor: AppColors.primaryColors,
                  unselectedItemColor: AppColors.backgroundColor,
                  type: BottomNavigationBarType.fixed,
                  items: [
                    BottomNavigationBarItem(
                      icon: Icon(
                        Icons.inventory_2,
                        color:
                            state == 0
                                ? AppColors.primaryColors
                                : AppColors.backgroundColor,
                      ),
                      label: 'المنتجات',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(
                        Icons.receipt_long,
                        color:
                            state == 1
                                ? AppColors.primaryColors
                                : AppColors.backgroundColor,
                      ),
                      label: 'الفواتير',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(
                        Icons.trending_down,
                        color:
                            state == 2
                                ? AppColors.primaryColors
                                : AppColors.backgroundColor,
                      ),
                      label: 'الديون',
                    ),
                    BottomNavigationBarItem(
                      icon: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            Icons.person_2_outlined,
                            color:
                                state == 3
                                    ? AppColors.primaryColors
                                    : AppColors.backgroundColor,
                          ),

                          // ✅ الدائرة الحمراء فوق الأيقونة
                          if (count > 0)
                            Positioned(
                              right: -2,
                              top: -2,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '$count',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      label: 'الملف',
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
