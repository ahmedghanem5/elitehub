import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Core Pages
import 'package:carhup/core/presentation/pages/splash_page.dart';
import 'package:carhup/core/presentation/pages/onboarding_page.dart';
import 'package:carhup/core/presentation/pages/settings_page.dart';
import 'package:carhup/core/theme/theme_cubit.dart';

// User
import 'package:carhup/features/user/presentation/pages/user_home_page.dart';
import 'package:carhup/features/user/presentation/cubit/user_car_cubit.dart';
import 'package:carhup/features/user/presentation/cubit/favorites_cubit.dart';

// Admin
import 'package:carhup/auth/presentation/pages/admin_login_page.dart';
import 'package:carhup/auth/admin/presentation/pages/admin_car_list_page.dart';
import 'package:carhup/auth/admin/presentation/pages/admin_add_car_page.dart';
import 'package:carhup/auth/admin/data/repositories/car_repository.dart';

// ===============================
// المفتاح اللي هيسمح لنا نفتح Dialog / Navigation من برّه الواجهة
// ===============================
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class CarHubApp extends StatelessWidget {
  const CarHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Cubit بتاع عربيات اليوزر – متوفر لكل الأبلكيشن
        BlocProvider<UserCarCubit>(
          create: (_) => UserCarCubit(CarRepository())..loadCars(),
        ),

        // Cubit بتاع المفضلة – متوفر لكل الأبلكيشن
        BlocProvider<FavoritesCubit>(
          create: (_) => FavoritesCubit(),
        ),

        // Cubit بتاع الثيم
        BlocProvider<ThemeCubit>(
          create: (_) => ThemeCubit(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          final darkTheme = ThemeData(
            brightness: Brightness.dark,
            primarySwatch: Colors.deepOrange,
            scaffoldBackgroundColor: const Color(0xFF121212),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1F1F1F),
              foregroundColor: Colors.white,
            ),
          );

          final lightTheme = ThemeData(
            brightness: Brightness.light,
            primarySwatch: Colors.deepOrange,
            scaffoldBackgroundColor: Colors.white,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
            ),
          );

          return MaterialApp(
            navigatorKey: navigatorKey,
            title: 'CarHub',
            debugShowCheckedModeBanner: false,
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: themeMode,
            initialRoute: '/splash',
            routes: {
              // Core
              '/splash': (_) => const SplashPage(),
              '/onboarding': (_) => const OnboardingPage(),
              '/settings': (_) => const SettingsPage(),

              // User
              '/userHome': (_) => const UserHomePage(),

              // Admin
              '/adminLogin': (_) => const AdminLoginPage(),
              '/adminCars': (_) => const AdminCarListPage(),
              '/adminAddCar': (_) => const AdminAddCarPage(),
            },
          );
        },
      ),
    );
  }
}
