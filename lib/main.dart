import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:food_hygiene_app/data/models/user_model.dart';
import 'package:food_hygiene_app/data/models/temperature_model.dart';
import 'package:food_hygiene_app/data/models/oil_model.dart';
import 'package:food_hygiene_app/data/models/reception_model.dart';
import 'package:food_hygiene_app/data/models/traceability_model.dart';
import 'package:food_hygiene_app/data/models/cooling_model.dart';
import 'package:food_hygiene_app/data/models/archive_model.dart';
import 'package:food_hygiene_app/data/repositories/auth_repository.dart';
import 'package:food_hygiene_app/data/repositories/temperature_repository.dart';
import 'package:food_hygiene_app/data/repositories/oil_tracking_repository.dart';
import 'package:food_hygiene_app/data/repositories/reception_repository.dart';
import 'package:food_hygiene_app/data/repositories/traceability_repository.dart';
import 'package:food_hygiene_app/data/repositories/cooling_repository.dart';
import 'package:food_hygiene_app/data/repositories/archive_repository.dart';
import 'package:food_hygiene_app/view_models/auth_view_model.dart';
import 'package:food_hygiene_app/view_models/profile_view_model.dart';
import 'package:food_hygiene_app/view_models/temperature_view_model.dart';
import 'package:food_hygiene_app/view_models/oil_tracking_view_model.dart';
import 'package:food_hygiene_app/view_models/reception_view_model.dart';
import 'package:food_hygiene_app/view_models/traceability_view_model.dart';
import 'package:food_hygiene_app/view_models/cooling_view_model.dart';
import 'package:food_hygiene_app/view_models/archive_view_model.dart';
import 'package:food_hygiene_app/views/archived/archive_screen.dart';
import 'package:food_hygiene_app/views/auth/login_screen.dart';
import 'package:food_hygiene_app/views/auth/register_screen.dart';
import 'package:food_hygiene_app/views/dashboard/main_layout.dart';
import 'package:food_hygiene_app/views/profile/profile_screen.dart';
import 'package:food_hygiene_app/views/settings/settings_screen.dart';
import 'package:food_hygiene_app/views/temperature/temperature_screen.dart';
import 'package:food_hygiene_app/views/oil_tracking/oil_tracking_screen.dart';
import 'package:food_hygiene_app/views/reception/reception_screen.dart';
import 'package:food_hygiene_app/views/traceability/traceability_screen.dart';
import 'package:food_hygiene_app/views/cooling/cooling_screen.dart';
import 'package:food_hygiene_app/core/theme/app_theme.dart';
import 'package:food_hygiene_app/views/splash/splash_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize Hive with path
    await Hive.initFlutter();

    // Register all adapters
    Hive.registerAdapter(UserModelAdapter());
    Hive.registerAdapter(TemperatureRecordAdapter());
    Hive.registerAdapter(OilRecordAdapter());
    Hive.registerAdapter(ReceptionRecordAdapter());
    Hive.registerAdapter(TraceabilityRecordAdapter());
    Hive.registerAdapter(CoolingRecordAdapter());
    Hive.registerAdapter(ArchiveRecordAdapter());
    Hive.registerAdapter(ArchiveRecordTypeAdapter());

    // Open all required boxes
    await Future.wait([
      Hive.openBox<String>('devices'),
      Hive.openBox<TemperatureRecord>('temperature_records'),
      Hive.openBox<UserModel>('users'),
      Hive.openBox('auth'),
    ]);

    // Initialize repositories
    final authRepo = AuthRepository();
    await authRepo.init();

    final tempRepo = TemperatureRepository(authRepo);
    final oilRepo = OilRepository(authRepo);
    final receptionRepo = ReceptionRepository(authRepo);
    final traceabilityRepo = TraceabilityRepository(authRepo);
    final coolingRepo = CoolingRepository(authRepo);
    final archiveRepo = ArchiveRepository(
      tempRepo,
      oilRepo,
      receptionRepo,
      traceabilityRepo,
      coolingRepo,
    );

    // Stripe uses dart:io Platform APIs; skip on web
    if (!kIsWeb) {
      Stripe.publishableKey = "YOUR_STRIPE_PUBLISHABLE_KEY";
    }

    runApp(
      MyApp(
        authRepo: authRepo,
        tempRepo: tempRepo,
        oilRepo: oilRepo,
        receptionRepo: receptionRepo,
        traceabilityRepo: traceabilityRepo,
        coolingRepo: coolingRepo,
        archiveRepo: archiveRepo,
      ),
    );
  } catch (e) {
    // Handle initialization errors
    print('Failed to initialize app: $e');
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Failed to initialize app: $e')),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  final AuthRepository authRepo;
  final TemperatureRepository tempRepo;
  final OilRepository oilRepo;
  final ReceptionRepository receptionRepo;
  final TraceabilityRepository traceabilityRepo;
  final CoolingRepository coolingRepo;
  final ArchiveRepository archiveRepo;

  const MyApp({
    super.key,
    required this.authRepo,
    required this.tempRepo,
    required this.oilRepo,
    required this.receptionRepo,
    required this.traceabilityRepo,
    required this.coolingRepo,
    required this.archiveRepo,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: authRepo),
        Provider<TemperatureRepository>.value(value: tempRepo),
        Provider<OilRepository>.value(value: oilRepo),
        Provider<ReceptionRepository>.value(value: receptionRepo),
        Provider<TraceabilityRepository>.value(value: traceabilityRepo),
        Provider<CoolingRepository>.value(value: coolingRepo),
        Provider<ArchiveRepository>.value(value: archiveRepo),
        ChangeNotifierProvider<AuthViewModel>(
          create: (_) => AuthViewModel(authRepo),
        ),
        ChangeNotifierProvider<TemperatureViewModel>(
          create: (_) => TemperatureViewModel(tempRepo),
        ),
        ChangeNotifierProvider<OilViewModel>(
          create: (_) => OilViewModel(oilRepo),
        ),
        ChangeNotifierProvider<ReceptionViewModel>(
          create: (_) => ReceptionViewModel(receptionRepo),
        ),
        ChangeNotifierProvider<TraceabilityViewModel>(
          create: (_) => TraceabilityViewModel(traceabilityRepo),
        ),
        ChangeNotifierProvider<CoolingViewModel>(
          create: (_) => CoolingViewModel(coolingRepo),
        ),
        ChangeNotifierProvider<ArchiveViewModel>(
          create: (_) => ArchiveViewModel(archiveRepo),
        ),
        ChangeNotifierProvider<ProfileViewModel>(
          create: (_) => ProfileViewModel(authRepo),
        ),
      ],
      child: MaterialApp(
        title: 'Traq Food',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/mainLayout': (context) => const MainLayout(),
          '/temperature': (context) => const TemperatureScreen(),
          '/oil': (context) => const OilScreen(),
          '/reception': (context) => const ReceptionScreen(),
          '/traceability': (context) => const TraceabilityScreen(),
          '/cooling': (context) => const CoolingScreen(),
          '/archive': (context) => const ArchiveScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/configure': (context) => const SettingsScreen(),
        },
      ),
    );
  }
}
