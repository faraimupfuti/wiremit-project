import 'dart:async';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wm_ui/wm_ui.dart';
import '../../data/models/dashboard_data.dart';
import '../wallet/wallet_screen.dart';

class CardScreen extends StatefulWidget {
  const CardScreen({super.key, required this.data});
  final DashboardData? data;

  @override
  State<CardScreen> createState() => _CardScreenState();
}

class _CardScreenState extends State<CardScreen> with WidgetsBindingObserver {
  final LocalAuthentication _authentication = LocalAuthentication();
  Timer? _hideTimer;
  bool _detailsVisible = false;
  bool _walletAdded = false;
  bool _checkingIdentity = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadWalletStatus();
  }

  Future<void> _loadWalletStatus() async {
    final preferences = await SharedPreferences.getInstance();
    if (mounted) setState(() => _walletAdded = preferences.getBool('wallet_added') ?? false);
  }

  Future<void> _showDetails() async {
    if (_checkingIdentity) return;
    setState(() => _checkingIdentity = true);
    try {
      final supported = await _authentication.isDeviceSupported();
      final authenticated = await _authentication.authenticate(
        localizedReason: 'Verify it is you before viewing your card details.',
        options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
      );
      if (!mounted) return;
      if (supported && authenticated) {
        setState(() => _detailsVisible = true);
        _hideTimer?.cancel();
        _hideTimer = Timer(const Duration(seconds: 30), _hideDetails);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Card details were not revealed. Complete device authentication to continue.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Device authentication is unavailable on this device.')),
        );
      }
    } finally {
      if (mounted) setState(() => _checkingIdentity = false);
    }
  }

  void _hideDetails() {
    _hideTimer?.cancel();
    if (mounted) setState(() => _detailsVisible = false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Never leave card information visible in the app switcher.
    if (state != AppLifecycleState.resumed) _hideDetails();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final lastFour = data?.lastFour ?? '4417';
    final expiry = data?.expiry ?? '08/29';
    final customerName = data?.customerName ?? 'Farai Mupfuti';
    return Scaffold(
      appBar: AppBar(title: const Text('Your card')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 205,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(color: const Color(0xFF18231D), borderRadius: BorderRadius.circular(18)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('wiremit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text('VISA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))]),
                Text('••••  ••••  ••••  $lastFour', style: const TextStyle(color: Colors.white, fontSize: 20, letterSpacing: 2)),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(customerName.toUpperCase(), style: const TextStyle(color: Colors.white)), Text(expiry, style: const TextStyle(color: Colors.white))]),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const WmInfoRow(label: 'Card type', value: 'Wiremit Visa'),
          WmInfoRow(label: 'Card number', value: '•••• •••• •••• $lastFour'),
          WmInfoRow(label: 'Expiry', value: _detailsVisible ? expiry : '••/••'),
          WmInfoRow(label: 'Security code', value: _detailsVisible ? 'Not supplied in demo data' : '•••'),
          WmInfoRow(label: 'Status', value: 'Active'),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _checkingIdentity ? null : (_detailsVisible ? _hideDetails : _showDetails),
            icon: Icon(_detailsVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined),
            label: Text(_checkingIdentity ? 'Checking…' : (_detailsVisible ? 'Hide details' : 'Show details securely')),
          ),
          const SizedBox(height: 16),
          if (_walletAdded)
            const WmCard(child: Row(children: [Icon(Icons.account_balance_wallet_outlined), SizedBox(width: 10), Expanded(child: Text('This card is already in your digital wallet.')), WmStatusChip('Added', kind: WmStatusKind.success)]))
          else
            WmPrimaryButton(
              label: 'Add to digital wallet',
              onPressed: () async {
                final added = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => WalletScreen(customerName: customerName)));
                if (added == true && mounted) {
                  final preferences = await SharedPreferences.getInstance();
                  await preferences.setBool('wallet_added', true);
                  setState(() => _walletAdded = true);
                }
              },
            ),
          const SizedBox(height: 12),
          const Text('This is a simulated card. The brief provides only the last four digits, so no full card number or CVV is invented.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
