import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/activity.dart';
import '../../data/repositories/dashboard_repository.dart';
import 'package:wm_ui/wm_ui.dart';

/// Shows the full seeded activity history using a lazy list for smooth scrolling.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All activity')),
      body: FutureBuilder<List<Activity>>(
        future: context.read<DashboardRepository>().loadActivity(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Could not load activity: ${snapshot.error}'));
          }
          final items = snapshot.data ?? const <Activity>[];
          if (items.isEmpty) return const Center(child: Text('No activity yet.'));
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
            itemBuilder: (context, index) {
              final item = items[index];
              final kind = item.status == 'Failed'
                  ? WmStatusKind.error
                  : item.status == 'Pending'
                      ? WmStatusKind.warning
                      : WmStatusKind.success;
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.storefront_outlined)),
                title: Text(item.merchant),
                subtitle: Text('${item.date.day.toString().padLeft(2, '0')}/${item.date.month.toString().padLeft(2, '0')}/${item.date.year}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('-USD ${item.amount.toStringAsFixed(2)}'),
                    WmStatusChip(item.status, kind: kind),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
