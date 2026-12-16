import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/activity.dart';
import '../models/dashboard_data.dart';

/// Contract keeps the UI independent from where dashboard data comes from.
abstract class DashboardRepository {
  Future<DashboardData> loadDashboard({bool shouldFail = false});
  Future<List<Activity>> loadActivity();
}

/// Local implementation: JSON is bundled in the app and no network is used.
class MockDashboardRepository implements DashboardRepository {
  @override
  Future<DashboardData> loadDashboard({bool shouldFail = false}) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (shouldFail) throw Exception('The demo dashboard request failed.');
    final source = await rootBundle.loadString('assets/data/mock_data.json');
    return DashboardData.fromJson(jsonDecode(source) as Map<String, dynamic>);
  }

  @override
  Future<List<Activity>> loadActivity() async {
    // A fixed seed makes the same 1,000 transactions appear on every launch.
    const merchants = ['Takashinga Market', 'City Pharmacy', 'ZESA Tokens', 'Fresh Foods', 'Fuel Station', 'Internet Payment'];
    return List<Activity>.generate(1000, (index) {
      final randomLike = (index * 37 + 11) % 997;
      return Activity(
        id: index + 1,
        merchant: merchants[index % merchants.length],
        date: DateTime(2026, 12, 16).subtract(Duration(days: index % 180)),
        amount: 5 + (randomLike % 450) / 10,
        status: index % 13 == 0 ? 'Pending' : (index % 29 == 0 ? 'Failed' : 'Paid'),
      );
    });
  }
}
