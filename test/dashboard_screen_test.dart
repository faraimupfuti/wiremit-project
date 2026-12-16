import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wiremit_flutter_practical/core/settings/app_settings.dart';
import 'package:wiremit_flutter_practical/data/models/activity.dart';
import 'package:wiremit_flutter_practical/data/models/dashboard_data.dart';
import 'package:wiremit_flutter_practical/data/repositories/dashboard_repository.dart';
import 'package:wiremit_flutter_practical/features/dashboard/dashboard_screen.dart';

class _FakeDashboardRepository implements DashboardRepository {
  _FakeDashboardRepository({this.shouldFail = false});
  final bool shouldFail;

  @override
  Future<DashboardData> loadDashboard({bool shouldFail = false}) async {
    if (this.shouldFail || shouldFail) throw Exception('Sample failure');
    return const DashboardData(
      customerName: 'Farai Mupfuti',
      balance: 1240.50,
      cardName: 'Wiremit Visa',
      lastFour: '4417',
      expiry: '08/29',
      identityStatus: 'Not started',
    );
  }

  @override
  Future<List<Activity>> loadActivity() async => const [];
}

Widget _buildApp({required bool shouldFail}) {
  return MultiProvider(
    providers: [
      Provider<DashboardRepository>(create: (_) => _FakeDashboardRepository(shouldFail: shouldFail)),
      ChangeNotifierProvider<AppSettings>(create: (_) => AppSettings()),
    ],
    child: MaterialApp(home: const DashboardScreen()),
  );
}

void main() {
  testWidgets('dashboard shows customer and balance', (tester) async {
    await tester.pumpWidget(_buildApp(shouldFail: false));
    await tester.pumpAndSettle();
    expect(find.text('Farai Mupfuti'), findsOneWidget);
    expect(find.text('USD 1,240.50'), findsOneWidget);
  });

  testWidgets('dashboard displays a retry state when repository fails', (tester) async {
    await tester.pumpWidget(_buildApp(shouldFail: true));
    await tester.pumpAndSettle();
    expect(find.text('We couldn’t load your dashboard'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
