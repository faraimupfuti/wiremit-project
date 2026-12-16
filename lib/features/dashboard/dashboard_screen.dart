import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wm_ui/wm_ui.dart';
import '../../core/formatters/money_formatter.dart';
import '../../core/settings/app_settings.dart';
import '../../data/models/activity.dart';
import '../../data/models/dashboard_data.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../cards/card_screen.dart';
import '../gallery/gallery_screen.dart';
import '../identity/document_screen.dart';
import '../wallet/wallet_screen.dart';
import 'activity_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<DashboardData> _dashboardFuture;
  late Future<List<Activity>> _activityFuture;
  bool _debugFailure = false;
  bool _walletAdded = false;

  @override
  void initState() {
    super.initState();
    _load();
    _loadWalletStatus();
  }

  Future<void> _loadWalletStatus() async {
    final preferences = await SharedPreferences.getInstance();
    if (mounted) setState(() => _walletAdded = preferences.getBool('wallet_added') ?? false);
  }

  Future<void> _openWallet(String customerName) async {
    final added = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => WalletScreen(customerName: customerName)));
    if (added == true) {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool('wallet_added', true);
      if (mounted) setState(() => _walletAdded = true);
    }
  }

  void _load() {
    final repository = context.read<DashboardRepository>();
    setState(() {
      _dashboardFuture = repository.loadDashboard(shouldFail: _debugFailure);
      _activityFuture = repository.loadActivity();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const _WiremitWordmark(),
          actions: [
            IconButton(tooltip: 'Component gallery', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GalleryScreen())), icon: const Icon(Icons.widgets_outlined)),
            IconButton(tooltip: 'Debug settings', onPressed: _showDebugOptions, icon: const Icon(Icons.tune)),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async { _load(); try { await _dashboardFuture; } catch (_) { /* The screen renders the retry state. */ } },
          child: FutureBuilder<DashboardData>(
            future: _dashboardFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) return _loadingView();
              if (snapshot.hasError) return _errorView(snapshot.error.toString());
              final data = snapshot.data!;
              final settings = context.watch<AppSettings>();
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  Text('Good morning,', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  Text(data.customerName, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 20),
                  WmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [const Expanded(child: Text('Available balance')), IconButton(tooltip: settings.hideBalance ? 'Show balance' : 'Hide balance', onPressed: () => settings.setHideBalance(!settings.hideBalance), icon: Icon(settings.hideBalance ? Icons.visibility_outlined : Icons.visibility_off_outlined))]),
                    const SizedBox(height: 4),
                    Text(settings.hideBalance ? 'USD ••••••' : formatUsd(data.balance), style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1, fontFeatures: const [])),
                    const SizedBox(height: 8),
                    Text('Updated just now', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  ])),
                  const SizedBox(height: 16),
                  WmCard(child: Row(children: [const CircleAvatar(child: Icon(Icons.verified_user_outlined)), const SizedBox(width: 12), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Verify your identity', style: TextStyle(fontWeight: FontWeight.w600)), Text('Complete verification to unlock your card', style: TextStyle(fontSize: 12))])), TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DocumentScreen())), child: const Text('Start'))])),
                  const SizedBox(height: 22),
                  Row(children: [Expanded(child: Text('Your card', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700))), TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CardScreen(data: null))), child: const Text('Manage'))]),
                  WmCard(child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CardScreen(data: data))),
                    child: Row(children: [Container(width: 48, height: 34, decoration: BoxDecoration(color: Theme.of(context).colorScheme.onSurface, borderRadius: BorderRadius.circular(6))), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(data.cardName, style: const TextStyle(fontWeight: FontWeight.w600)), Text('•••• ${data.lastFour}', style: Theme.of(context).textTheme.bodySmall)])), WmStatusChip(_walletAdded ? 'In wallet' : 'Active', kind: WmStatusKind.success), const Icon(Icons.chevron_right)]),
                  )),
                  const SizedBox(height: 22),
                  Row(children: [Expanded(child: Text('Recent activity', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700))), TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ActivityScreen())), child: const Text('See all 1,000'))]),
                  const SizedBox(height: 8),
                  FutureBuilder<List<Activity>>(
                    future: _activityFuture,
                    builder: (context, activitySnapshot) {
                      if (!activitySnapshot.hasData) return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator()));
                      if (activitySnapshot.data!.isEmpty) {
                        return const WmCard(child: Text('No activity to show yet.'));
                      }
                      return WmCard(padding: EdgeInsets.zero, child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: activitySnapshot.data!.length < 12 ? activitySnapshot.data!.length : 12,
                        separatorBuilder: (_, __) => const Divider(height: 1, indent: 60),
                        itemBuilder: (context, index) => _activityRow(activitySnapshot.data![index]),
                      ));
                    },
                  ),
                  const SizedBox(height: 18),
                  if (!_walletAdded) OutlinedButton.icon(onPressed: () => _openWallet(data.customerName), icon: const Icon(Icons.account_balance_wallet_outlined), label: const Text('Add card to digital wallet')),
                ],
              );
            },
          ),
        ),
      );

  Widget _activityRow(Activity activity) => ListTile(
        leading: CircleAvatar(backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest, child: const Icon(Icons.storefront_outlined, size: 20)),
        title: Text(activity.merchant, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${activity.date.day.toString().padLeft(2, '0')}/${activity.date.month.toString().padLeft(2, '0')}/2026'),
        trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [Text('-USD ${activity.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600)), Text(activity.status, style: TextStyle(fontSize: 11, color: activity.status == 'Failed' ? WmTokens.error : WmTokens.success))]),
      );

  Widget _loadingView() => ListView(padding: const EdgeInsets.all(20), children: [const SizedBox(height: 20), Container(height: 22, width: 130, decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(8))), const SizedBox(height: 12), Container(height: 150, decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12))), const SizedBox(height: 16), Container(height: 90, decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12))), const SizedBox(height: 16), const Center(child: Text('Loading your account…'))]);

  Widget _errorView(String message) => ListView(padding: const EdgeInsets.all(24), children: [const SizedBox(height: 100), const Icon(Icons.cloud_off_outlined, size: 48), const SizedBox(height: 16), Text('We couldn’t load your dashboard', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 8), Text(message, textAlign: TextAlign.center), const SizedBox(height: 20), WmPrimaryButton(label: 'Try again', onPressed: _load)]);

  void _showDebugOptions() => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) => Consumer<AppSettings>(
          builder: (context, settings, _) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Preferences and demo tools', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  const Text('Appearance'),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.phone_android)),
                      ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
                      ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (values) => settings.setThemeMode(values.first),
                  ),
                  const Divider(height: 28),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Force dashboard error'),
                    subtitle: const Text('Use this to preview the retry state.'),
                    value: _debugFailure,
                    onChanged: (value) {
                      setState(() => _debugFailure = value);
                      Navigator.pop(sheetContext);
                      _load();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}


/// A simple text-and-mark treatment for the Wiremit app bar.
class _WiremitWordmark extends StatelessWidget {
  const _WiremitWordmark();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            color: WmTokens.brand,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Text(
            'w',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        ),
        const SizedBox(width: 9),
        const Text(
          'wiremit',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
      ],
    );
  }
}
