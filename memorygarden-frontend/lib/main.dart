import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:memorygarden/screens/auth/login_screen.dart';
import 'package:memorygarden/screens/auth/register_screen.dart';
import 'package:memorygarden/screens/garden_screen.dart';
import 'package:memorygarden/screens/diary_entry_screen.dart';
import 'package:memorygarden/screens/statistics_screen.dart';
import 'package:memorygarden/screens/profile_screen.dart';
import 'package:memorygarden/providers/auth_provider.dart';
import 'package:memorygarden/providers/diary_provider.dart';
import 'package:memorygarden/theme/app_theme.dart';
import 'package:memorygarden/utils/constants.dart';
import 'package:memorygarden/widgets/error_widget.dart';
import 'package:memorygarden/widgets/loading_animation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Hiển thị LoadingApp ngay để user thấy splash screen
  runApp(
    const LoadingApp(
      key: Key('loading_app'),
    ),
  );

  try {
    // 2. Nếu bạn vẫn muốn delay cho splash hiển thị lâu hơn một chút,
    //    hãy giữ hoặc chỉnh độ dài ở đây. Không dùng Firebase nữa.
    await Future.delayed(const Duration(milliseconds: 500));

    // 3. Khởi động MultiProvider với AuthProvider và DiaryProvider
    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider(),
          ),
          ChangeNotifierProxyProvider<AuthProvider, DiaryProvider>(
            create: (_) => DiaryProvider(),
            update: (_, auth, diary) {
              // inject token mỗi khi AuthProvider thay đổi
              if (diary == null) {
                return DiaryProvider()
                  ..setAuthToken(auth.authToken);
              }
              diary.setAuthToken(auth.authToken);
              return diary;
            },
          ),
        ],
        child: const MyApp(
          key: Key('main_app'),
        ),
      ),
    );
  } catch (e) {
    // Nếu có lỗi khởi động (ví dụ network, cấu hình), chuyển sang ErrorApp
    print('Failed to initialize app: $e');
    runApp(
      ErrorApp(
        message: 'Failed to initialize app',
        details: e.toString(),
        onRetry: () => main(),
      ),
    );
  }
}

class LoadingApp extends StatelessWidget {
  const LoadingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const Scaffold(
        body: LoadingAnimation(
          message: AppConstants.loadingMessage,
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: '/login',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/login':
            return MaterialPageRoute(
              builder: (_) => const LoginScreen(),
            );
          case '/register':
            return MaterialPageRoute(
              builder: (_) => const RegisterScreen(),
            );
          case '/':
            return MaterialPageRoute(
              builder: (_) => const AuthWrapper(),
            );
          case '/profile':
            return MaterialPageRoute(
              builder: (_) => const ProfileScreen(),
            );
          case '/diary-entry':
            return MaterialPageRoute(
              builder: (_) => const DiaryEntryScreen(),
              fullscreenDialog: true,
            );
          case '/statistics':
            return MaterialPageRoute(
              builder: (_) => const StatisticsScreen(),
            );
          default:
            return MaterialPageRoute(
              builder: (_) => ErrorScreen(
                message: 'Page not found',
                details:
                    'The requested route "${settings.name}" does not exist.',
              ),
            );
        }
      },
      builder: (context, child) {
        // Add a global error boundary
        ErrorWidget.builder = (FlutterErrorDetails details) {
          return CustomErrorWidget(
            message: 'An unexpected error occurred',
            details: details.exception.toString(),
          );
        };
        return child!;
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          // Khi đang kiểm tra authentication, hiện loading trong app
          return const LoadingAnimation(
            message: 'Checking authentication...',
          );
        }
        if (!authProvider.isAuthenticated) {
          // Nếu chưa login, chuyển về màn LoginScreen
          return const LoginScreen();
        }
        // Nếu đã login rồi, vào GardenScreen chính
        return const GardenScreen();
      },
    );
  }
}

class ErrorApp extends StatelessWidget {
  final String message;
  final String? details;
  final VoidCallback onRetry;

  const ErrorApp({
    super.key,
    required this.message,
    this.details,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '${AppConstants.appName} - Error',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: CustomErrorWidget(
          message: message,
          details: details,
          onRetry: onRetry,
        ),
      ),
    );
  }
}
