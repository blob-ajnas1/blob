import 'dart:io';

import 'package:blob/core/i18n/strings.dart';
import 'package:blob/core/theme/app_colors.dart';
import 'package:blob/core/theme/app_theme.dart';
import 'package:blob/data/local_db.dart';
import 'package:blob/data/models/app_user.dart';
import 'package:blob/data/models/enums.dart';
import 'package:blob/data/models/learning.dart';
import 'package:blob/data/models/listing.dart';
import 'package:blob/state/learning_controller.dart';
import 'package:blob/state/marketplace_controller.dart';
import 'package:blob/state/session_controller.dart';
import 'package:blob/ui/auth/category_screen.dart';
import 'package:blob/ui/auth/role_selection_screen.dart';
import 'package:blob/ui/shell/track_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';

Future<void> _loadRealFonts() async {
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot == null || flutterRoot.isEmpty) return;

  final roboto = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
  );
  final robotoMedium = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-Medium.ttf',
  );
  final robotoBold = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-Bold.ttf',
  );
  final robotoBlack = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-Black.ttf',
  );
  final icons = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );

  if (roboto.existsSync()) {
    final loader = FontLoader('Roboto');
    for (final file in [roboto, robotoMedium, robotoBold, robotoBlack]) {
      if (file.existsSync()) {
        final bytes = await file.readAsBytes();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
    }
    await loader.load();
  }

  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons');
    final bytes = await icons.readAsBytes();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }
}

Future<SessionController> _seedFixture(
  WidgetTester tester, {
  required bool student,
}) async {
  final now = DateTime.now();
  final buyer = AppUser(
    id: 'buyer-shot',
    phone: '+919000000001',
    countryCode: '+91',
    name: 'Ajnas',
    role: UserRole.buyer,
    roles: [UserRole.buyer, UserRole.landowner, UserRole.transport],
    district: 'Madikeri',
    city: 'Madikeri',
    category: UserCategory.jobSeeker,
    createdAt: now,
  );
  final learner = AppUser(
    id: 'student-shot',
    phone: '+919000000002',
    countryCode: '+91',
    name: 'Ajnas',
    role: UserRole.student,
    district: 'Madikeri',
    category: UserCategory.student,
    createdAt: now,
  );
  final coffee = Listing(
    id: 'coffee-shot',
    ownerId: 'farmer-shot',
    ownerName: 'Ramesh',
    ownerRole: UserRole.landowner,
    cropName: 'Arabica Coffee Parchment',
    description: 'Freshly harvested parchment coffee',
    quantityQuintal: 45,
    pricePerQuintalPaise: 1850000,
    district: 'Hassan',
    channel: ListingChannel.toBuyers,
    imageAsset: 'assets/crops/coffee.jpg',
    createdAt: now,
  );
  final paddy = Listing(
    id: 'paddy-shot',
    ownerId: 'farmer-shot',
    ownerName: 'Ramesh',
    ownerRole: UserRole.landowner,
    cropName: 'Paddy (Sona Masuri)',
    description: 'Premium Sona Masuri paddy',
    quantityQuintal: 120,
    pricePerQuintalPaise: 230000,
    district: 'Mandya',
    channel: ListingChannel.toBuyers,
    imageAsset: 'assets/crops/paddy.jpg',
    createdAt: now,
  );
  final profile = StudentProfile(
    userId: learner.id,
    tenthMarksCardNumber: '',
    currentClass: 'ITI / Diploma',
    collegeName: 'Govt ITI Madikeri',
    goals: '',
    updatedAt: now,
  );
  final progress = DailyProgress(
    userId: learner.id,
    dayKey: DailyProgress.dayKeyOf(now),
  );

  final dir = await tester.runAsync(() async {
    final temp = await Directory.systemTemp.createTemp('blob_shots_');
    final db = LocalDb.instance;
    await db.initAt(temp.path);
    await db.put(LocalDb.users, buyer.id, buyer.toMap());
    await db.put(LocalDb.users, learner.id, learner.toMap());
    await db.put(LocalDb.listings, coffee.id, coffee.toMap());
    await db.put(LocalDb.listings, paddy.id, paddy.toMap());
    await db.put(LocalDb.studentProfiles, learner.id, profile.toMap());
    await db.put(
      LocalDb.dailyProgress,
      '${progress.userId}_${progress.dayKey}',
      progress.toMap(),
    );
    await db.setSetting('session_user_id', student ? learner.id : buyer.id);
    await db.setSetting('language_code', AppLanguage.english.code);
    return temp;
  });
  addTearDown(() async {
    await tester.runAsync(() async {
      await Hive.close();
      await dir?.delete(recursive: true);
    });
  });

  return SessionController()..load();
}

Future<void> _capture(
  WidgetTester tester,
  SessionController session,
  Widget home,
  String outFile, {
  bool education = false,
}) async {
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = const Size(390 * 2, 844 * 2);
  addTearDown(tester.view.reset);
  AppColors.applyPalette(education ? const EduPalette() : const AgriPalette());

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SessionController>.value(value: session),
        ChangeNotifierProvider(create: (_) => MarketplaceController()),
        ChangeNotifierProvider(create: (_) => LearningController()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: education ? AppTheme.edu : AppTheme.agri,
        home: RepaintBoundary(key: const Key('shot-root'), child: home),
      ),
    ),
  );

  // Precache all bundled images so JPGs render completely in the golden capture.
  final ctx = tester.element(find.byKey(const Key('shot-root')));
  await tester.runAsync(() async {
    for (final asset in [
      'assets/images/buyer_hero_bg.jpg',
      'assets/images/agri_hills_top.jpg',
      'assets/images/agri_hills_bottom.jpg',
      'assets/images/student_hero_bg.jpg',
      'assets/images/agri_badge.jpg',
      'assets/images/student_badge.jpg',
      'assets/crops/coffee.jpg',
      'assets/crops/paddy.jpg',
    ]) {
      await precacheImage(AssetImage(asset), ctx);
    }
  });
  await tester.pumpAndSettle();

  await expectLater(
    find.byKey(const Key('shot-root')),
    matchesGoldenFile('screenshots/$outFile'),
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadRealFonts();
  });

  testWidgets('capture about_you', (tester) async {
    final session = await _seedFixture(tester, student: false);
    await _capture(tester, session, const CategoryScreen(), 'about_you.png');
  });

  testWidgets('capture account_type', (tester) async {
    final session = await _seedFixture(tester, student: false);
    await _capture(
      tester,
      session,
      const RoleSelectionScreen(category: UserCategory.jobSeeker),
      'account_type.png',
    );
  });

  testWidgets('capture buyer_home', (tester) async {
    final session = await _seedFixture(tester, student: false);
    await _capture(tester, session, const TrackRouter(), 'buyer_home.png');
  });

  testWidgets('capture student_home', (tester) async {
    final session = await _seedFixture(tester, student: true);
    await _capture(
      tester,
      session,
      const TrackRouter(),
      'student_home.png',
      education: true,
    );
  });
}
