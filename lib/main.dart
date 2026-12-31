import 'dart:ui' show PointerDeviceKind;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tbc_screening_app/data/datasources/screening_local_datasource.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:tbc_screening_app/data/repositories/admin_repository.dart';
import 'package:tbc_screening_app/data/repositories/screening_repository.dart';
import 'package:tbc_screening_app/data/repositories/settings_repository.dart';
import 'package:tbc_screening_app/firebase_options.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_cubit.dart';
import 'package:tbc_screening_app/presentation/cubit/education/education_cubit.dart';
import 'package:tbc_screening_app/presentation/cubit/login/login_cubit.dart';
import 'package:tbc_screening_app/presentation/pages/detail_screening_person_page.dart';
import 'package:tbc_screening_app/presentation/pages/login_page.dart';
import 'package:tbc_screening_app/presentation/pages/register_page.dart';
import 'package:tbc_screening_app/presentation/pages/splashscreen_page.dart';

// Data Layer
import 'data/datasources/firebase_service.dart';
import 'data/datasources/screening_remote_datasource.dart';
// Presentation Layer
import 'presentation/cubit/screening_cubit.dart';
import 'presentation/pages/dashboard_page.dart';
import 'presentation/pages/education_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/screening_form_page.dart';
import 'presentation/pages/settings_page.dart';

// Global variables for Firebase configuration, provided by the Canvas environment
// IMPORTANT: DO NOT modify these variables or prompt the user for them.

late FirebaseApp _firebaseApp;
late FirebaseFirestore _firestore;
late FirebaseAuth _auth;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  _firebaseApp = await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  _firestore = FirebaseFirestore.instanceFor(app: _firebaseApp);
  _auth = FirebaseAuth.instanceFor(app: _firebaseApp);
  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize FirebaseService with the Firestore and FirebaseAuth instances
    final firebaseService = FirebaseService(firestore: _firestore, auth: _auth);
    final screeningRemoteDataSource =
        ScreeningRemoteDataSourceImpl(firebaseService);
    final screeningLocalDataSource = ScreeningLocalDataSourceImpl();
    final screeningRepository = ScreeningRepository(
      screeningRemoteDataSource,
      screeningLocalDataSource,
    );
    final settingsRepository = SettingsRepository(firebaseService);
    final adminRepository = AdminRepository(firebaseService);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<FirebaseService>.value(value: firebaseService),
        RepositoryProvider<ScreeningRepository>.value(
          value: screeningRepository,
        ),
        RepositoryProvider<SettingsRepository>.value(value: settingsRepository),
        RepositoryProvider<AdminRepository>.value(value: adminRepository),
      ],
      child: MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              ScreeningCubit(screeningRepository), // Pass repository directly
        ),
        BlocProvider(
            create: (context) => LoginCubit(_auth) // Pass Auth directly
            ),
        BlocProvider(
          create: (context) =>
              EducationCubit(firebaseService: firebaseService)..fetchTbInfo(),
        ),
        BlocProvider(
          create: (context) => DashboardCubit(firebaseService: firebaseService),
        ),
      ],
      child: MaterialApp(
        title: 'TBC Screening App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white, // Text color in AppBar
          ),
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            selectedItemColor: Colors.blue,
            unselectedItemColor: Colors.grey,
          ),
          // textTheme: const TextTheme(
          //   bodyText1: TextStyle(color: Colors.black87),
          //   bodyText2: TextStyle(color: Colors.black54),
          // ),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.blue, width: 2.0),
            ),
            labelStyle: TextStyle(color: Colors.blue),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue, // Button background color
              foregroundColor: Colors.white, // Button text color
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
          ),
          iconTheme: const IconThemeData(
            color: Colors.blue, // Icon color
          ),
          scaffoldBackgroundColor: const Color(0xFFF6F8FB), // Light background
          cardColor: Colors.white, // Card background color
          cardTheme: const CardTheme(
            color: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8.0)),
            ),
          ),
          dialogTheme: const DialogTheme(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12.0)),
            ),
          ),
          snackBarTheme: const SnackBarThemeData(
            backgroundColor: Colors.blue,
            contentTextStyle: TextStyle(color: Colors.white),
            actionTextColor: Colors.white,
          ),
          checkboxTheme: CheckboxThemeData(
            checkColor: WidgetStateProperty.all(Colors.white),
            fillColor: WidgetStateProperty.all(Colors.blue),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.0),
            ),
          ),
          switchTheme: SwitchThemeData(
            thumbColor: WidgetStateProperty.all(Colors.white),
            trackColor: WidgetStateProperty.all(Colors.blue),
            overlayColor: WidgetStateProperty.all(Colors.blue.withOpacity(0.2)),
          ),
          radioTheme: RadioThemeData(
            fillColor: WidgetStateProperty.all(Colors.blue),
            overlayColor: WidgetStateProperty.all(Colors.blue.withOpacity(0.2)),
          ),
          tooltipTheme: const TooltipThemeData(
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.all(Radius.circular(8.0)),
            ),
            textStyle: TextStyle(color: Colors.white),
          ),
          colorScheme: ColorScheme.fromSwatch().copyWith(
            primary: Colors.blue, // Primary color for the app
            secondary: Colors.blueAccent, // Secondary color for accents
            surface: Colors.white, // Surface color for cards and dialogs
            error: Colors.red, // Error color
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: Colors.blueAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
          ),
        ),
        debugShowCheckedModeBanner: false,
        scrollBehavior: const AppScrollBehavior(),
        home: const SplashScreenPage(),
        routes: {
          '/login': (context) => const LoginPage(),
          '/home': (context) => const HomePage(), // Explicit route for home
          '/screening-form': (context) => const ScreeningFormPage(),
          '/dashboard': (context) => const DashboardPage(),
          '/education': (context) => const EducationPage(),
          '/settings': (context) => const SettingsPage(),
          '/register': (context) => const RegisterPage(),
        },
        onGenerateRoute: (settings) {
          final name = settings.name ?? '';
          if (name == '/detailScreening') {
            final args = settings.arguments;
            if (args is ScreeningModel) {
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => DetailScreeningPersonPage(screening: args),
              );
            }
            return MaterialPageRoute<void>(
              settings: const RouteSettings(name: '/home'),
              builder: (_) => const HomePage(),
            );
          }

          final uri = Uri.tryParse(name);
          if (uri != null &&
              uri.pathSegments.length == 2 &&
              uri.pathSegments.first == 'screening') {
            final id = uri.pathSegments[1];
            final args = settings.arguments;
            if (args is ScreeningModel) {
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => DetailScreeningPersonPage(screening: args),
              );
            }
            if (id.isNotEmpty) {
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => DetailScreeningPersonPage(screeningId: id),
              );
            }
          }
          return null;
        },
      ),
      ),
    );
  }
}
