import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/dependency_injection/service_locator.dart';
import 'config/routes/app_router.dart';
import 'core/constants/app_colors.dart';
import 'core/services/deep_link_service.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/splash/splash.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://mjczuwmmxplotjuwbhzp.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1qY3p1d21teHBsb3RqdXdiaHpwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzkzODYwMDUsImV4cCI6MjA5NDk2MjAwNX0.OpyR1KVLkz6uOqGwHLNVyMgdYM9qiXXVPuN3wNcA-Bg',
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
  );
  configureDependencies();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late DeepLinkService deepLinkService;

  @override
  void initState() {
    super.initState();
    deepLinkService = DeepLinkService(navigatorKey);
    deepLinkService.init();
  }

  @override
  void dispose() {
    deepLinkService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 780),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return BlocProvider(
          create: (_) => getIt<AuthCubit>()..listenToAuthChanges(),
          child: BlocListener<AuthCubit, AppAuthState>(
            listener: (context, state) {
              print("🌍 GLOBAL AUTH STATE: $state");

              if (state is AuthLoggedOut) {
                navigatorKey.currentState?.pushNamedAndRemoveUntil(
                  '/login',
                  (route) => false,
                );
              }

              if (state is AuthLoggedInUser ||
                  state is AuthLoggedInAdmin ||
                  state is AuthLoggedInDriver) {
                navigatorKey.currentState?.pushNamedAndRemoveUntil(
                  '/home',
                  (route) => false,
                );
              }
            },
            child: MaterialApp(
              navigatorKey: navigatorKey,
              debugShowCheckedModeBanner: false,
              onGenerateRoute: AppRouter.onGenerate,
              title: 'OBEER',
              theme: ThemeData(
                scaffoldBackgroundColor: AppColors.background,
                textTheme: GoogleFonts.poppinsTextTheme(),
              ),
              home: SplashScreen(),
            ),
          ),
        );
      },
    );
  }
}
