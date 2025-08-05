import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_hygiene_app/data/repositories/oil_tracking_repository.dart';
import 'package:food_hygiene_app/data/repositories/reception_repository.dart';
import 'package:food_hygiene_app/data/repositories/traceability_repository.dart';
import 'package:food_hygiene_app/data/repositories/cooling_repository.dart';
import 'package:food_hygiene_app/views/auth/login_screen.dart';
import 'package:food_hygiene_app/views/splash/splash_screen.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:food_hygiene_app/data/models/user_model.dart';
import 'package:food_hygiene_app/data/models/temperature_model.dart';
import 'package:food_hygiene_app/data/models/oil_model.dart';
import 'package:food_hygiene_app/data/models/reception_model.dart';
import 'package:food_hygiene_app/data/models/traceability_model.dart';
import 'package:food_hygiene_app/data/models/cooling_model.dart';
import 'package:food_hygiene_app/data/repositories/auth_repository.dart';
import 'package:food_hygiene_app/data/repositories/temperature_repository.dart';
import 'package:food_hygiene_app/main.dart';
import 'package:provider/provider.dart';
import 'package:food_hygiene_app/data/repositories/archive_repository.dart';
import 'package:food_hygiene_app/data/models/archive_model.dart';

void main() {
  late AuthRepository authRepo;
  late TemperatureRepository tempRepo;
  late OilRepository oilRepo;
  late ReceptionRepository receptionRepo;
  late TraceabilityRepository traceabilityRepo;
  late CoolingRepository coolingRepo;
  late ArchiveRepository archiveRepo;

  setUpAll(() async {
    // Initialize Hive for tests
    final directory = await getTemporaryDirectory();
    Hive.init(directory.path);
    
    // Register adapters
    Hive.registerAdapter(UserModelAdapter());
    Hive.registerAdapter(TemperatureRecordAdapter());
    Hive.registerAdapter(OilRecordAdapter());
    Hive.registerAdapter(ReceptionRecordAdapter());
    Hive.registerAdapter(TraceabilityRecordAdapter());
    Hive.registerAdapter(CoolingRecordAdapter());
    Hive.registerAdapter(ArchiveRecordAdapter());
    Hive.registerAdapter(ArchiveRecordTypeAdapter());
  });

  setUp(() async {
    // Open global boxes (not user-specific)
    await Hive.openBox<String>('devices');
    await Hive.openBox<UserModel>('users');
    await Hive.openBox('auth');

    // Initialize repositories
    authRepo = AuthRepository();
    await authRepo.init();

    tempRepo = TemperatureRepository(
      authRepo,
    );
    
    oilRepo = OilRepository(authRepo);
    receptionRepo = ReceptionRepository(authRepo);
    traceabilityRepo = TraceabilityRepository(authRepo);
    coolingRepo = CoolingRepository(authRepo);
    archiveRepo = ArchiveRepository(
      tempRepo,
      oilRepo,
      receptionRepo,
      traceabilityRepo,
      coolingRepo,
    );
  });

  tearDown(() async {
    // Clear all boxes after each test
    await Hive.box('users').clear();
    await Hive.box('auth').clear();
    await Hive.box('devices').clear();
    await Hive.box<TemperatureRecord>('temperature_records').clear();
    
    // Close all boxes
    await Hive.close();
  });

  testWidgets('App startup test', (WidgetTester tester) async {
    // Build our app with all required dependencies
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthRepository>.value(value: authRepo),
          Provider<TemperatureRepository>.value(value: tempRepo),
          Provider<OilRepository>.value(value: oilRepo),
          Provider<ReceptionRepository>.value(value: receptionRepo),
          Provider<TraceabilityRepository>.value(value: traceabilityRepo),
          Provider<CoolingRepository>.value(value: coolingRepo),
          Provider<ArchiveRepository>.value(value: archiveRepo),
        ],
        child: MaterialApp(
          home: SplashScreen(),
        ),
      ),
    );

    // Verify the initial route (SplashScreen) is loaded
    expect(find.byType(SplashScreen), findsOneWidget);
  });

  testWidgets('Full app navigation test', (WidgetTester tester) async {
    // Build our complete app
    await tester.pumpWidget(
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

    // Verify splash screen loads first
    expect(find.byType(SplashScreen), findsOneWidget);
    
    // Let the splash screen complete
    await tester.pumpAndSettle();

    // Verify navigation to login screen (assuming no user is logged in)
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Hive box initialization test', (WidgetTester tester) async {
    // Test global boxes
    expect(Hive.box('users').isOpen, isTrue);
    expect(Hive.box('auth').isOpen, isTrue);
    expect(Hive.box('devices').isOpen, isTrue);
    expect(Hive.box<TemperatureRecord>('temperature_records').isOpen, isTrue);

    // Test user-specific boxes (will be created when needed)
    final testUser = UserModel(
      fullName: 'Test User',
      email: 'test@example.com',
      username: 'testuser',
      password: 'password',
      createdAt: DateTime.now(),
    );
    await authRepo.register(testUser);
    await authRepo.login('test@example.com', 'password');

    // Verify user-specific boxes can be opened
    final userPrefix = 'user_test_example_com_';
    expect(await Hive.boxExists('${userPrefix}oil_records'), isFalse);
    expect(await Hive.boxExists('${userPrefix}reception_records'), isFalse);
    expect(await Hive.boxExists('${userPrefix}traceability_records'), isFalse);
    expect(await Hive.boxExists('${userPrefix}cooling_records'), isFalse);

    // Initialize user boxes by using repositories
    await oilRepo.getOilRecords();
    await receptionRepo.getRecords();
    await traceabilityRepo.getRecords();
    await coolingRepo.getRecords();

    expect(await Hive.boxExists('${userPrefix}oil_records'), isTrue);
    expect(await Hive.boxExists('${userPrefix}reception_records'), isTrue);
    expect(await Hive.boxExists('${userPrefix}traceability_records'), isTrue);
    expect(await Hive.boxExists('${userPrefix}cooling_records'), isTrue);
  });

  testWidgets('Repository initialization test', (WidgetTester tester) async {
    expect(authRepo, isNotNull);
    expect(tempRepo, isNotNull);
    expect(oilRepo, isNotNull);
    expect(receptionRepo, isNotNull);
    expect(traceabilityRepo, isNotNull);
    expect(coolingRepo, isNotNull);
    expect(archiveRepo, isNotNull);

    // Test user isolation
    final testUser1 = UserModel(
      fullName: 'User 1',
      email: 'user1@example.com',
      username: 'user1',
      password: 'password',
      createdAt: DateTime.now(),
    );
    await authRepo.register(testUser1);
    await authRepo.login('user1@example.com', 'password');

    // Add some data as user1
    await oilRepo.addOilRecord(OilRecord(
      id: '1',
      fryerName: 'Fryer 1',
      recordDate: DateTime.now(),
      usageCount: 0,
      maxUsage: 50,
      recordedBy: 'user1',
    ));

    // Switch to user2
    final testUser2 = UserModel(
      fullName: 'User 2',
      email: 'user2@example.com',
      username: 'user2',
      password: 'password',
      createdAt: DateTime.now(),
    );
    await authRepo.register(testUser2);
    await authRepo.login('user2@example.com', 'password');

    // Verify user2 doesn't see user1's data
    final records = await oilRepo.getOilRecords();
    expect(records.length, 0);
  });

  testWidgets('User data isolation test', (WidgetTester tester) async {
    // Create and login first user
    final user1 = UserModel(
      fullName: 'User One',
      email: 'user1@test.com',
      username: 'user1',
      password: 'pass1',
      createdAt: DateTime.now(),
    );
    await authRepo.register(user1);
    await authRepo.login('user1@test.com', 'pass1');

    // Add data as user1
    await oilRepo.addOilRecord(OilRecord(
      id: 'oil1',
      fryerName: 'User1 Fryer',
      recordDate: DateTime.now(),
      usageCount: 5,
      maxUsage: 50,
      recordedBy: 'user1',
    ));
    await receptionRepo.addRecord(ReceptionRecord(
      id: 'rec1',
      recordDate: DateTime.now(),
      supplierName: 'User1 Supplier',
      productName: 'User1 Product',
      isCompliant: true,
      recordedBy: 'user1',
    ));

    // Verify user1 can see their data
    var oilRecords = await oilRepo.getOilRecords();
    var receptionRecords = await receptionRepo.getRecords();
    expect(oilRecords.length, 1);
    expect(receptionRecords.length, 1);

    // Create and login second user
    final user2 = UserModel(
      fullName: 'User Two',
      email: 'user2@test.com',
      username: 'user2',
      password: 'pass2',
      createdAt: DateTime.now(),
    );
    await authRepo.register(user2);
    await authRepo.login('user2@test.com', 'pass2');

    // Verify user2 doesn't see user1's data
    oilRecords = await oilRepo.getOilRecords();
    receptionRecords = await receptionRepo.getRecords();
    expect(oilRecords.length, 0);
    expect(receptionRecords.length, 0);

    // Add data as user2
    await oilRepo.addOilRecord(OilRecord(
      id: 'oil2',
      fryerName: 'User2 Fryer',
      recordDate: DateTime.now(),
      usageCount: 10,
      maxUsage: 50,
      recordedBy: 'user2',
    ));

    // Verify user2 only sees their own data
    oilRecords = await oilRepo.getOilRecords();
    expect(oilRecords.length, 1);
    expect(oilRecords[0].fryerName, 'User2 Fryer');
  });
}