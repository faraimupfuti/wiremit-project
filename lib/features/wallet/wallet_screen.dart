import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';
import '../../core/validators/code_validator.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key, required this.customerName});

  final String customerName;
  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final _codeController = TextEditingController();
  bool _acceptedTerms = false;
  bool _isAdding = false;
  bool _added = false;
  int _attempts = 0;
  String? _error;
  Timer? _resendTimer;
  int _resendSeconds = 30;
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer(notify: false);
  }

  void _startResendTimer({bool notify = true}) {
    _resendTimer?.cancel();
    if (notify) {
      setState(() => _resendSeconds = 30);
    } else {
      _resendSeconds = 30;
    }
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  @override
  void dispose() { _resendTimer?.cancel(); _codeController.dispose(); super.dispose(); }

  Future<void> _verifyCode() async {
    final code = _codeController.text.trim();
    if (!isWalletCodeValid(code)) {
      setState(() { _attempts++; _locked = _attempts >= 3; _error = _locked ? 'Too many attempts. This demo attempt is locked.' : 'Enter a valid six-digit code. 000000 is not accepted.'; });
      return;
    }
    setState(() { _isAdding = true; _error = null; });
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    setState(() { _isAdding = false; _added = true; });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Add to wallet')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          if (_added) ...[
            const SizedBox(height: 70), const Icon(Icons.check_circle, color: WmTokens.success, size: 76), const SizedBox(height: 20),
            Text('Your card is ready', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8), const Text('Your Wiremit Visa ending 4417 has been added to your digital wallet.', textAlign: TextAlign.center),
            const SizedBox(height: 28), WmPrimaryButton(label: 'Done', onPressed: () => Navigator.pop(context, true)),
          ] else ...[
            Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)), child: Row(children: [const Icon(Icons.credit_card, size: 34), SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Wiremit Visa •••• 4417', style: TextStyle(fontWeight: FontWeight.w700)), Text('${widget.customerName}  ·  Expires 08/29')]))])),
            const SizedBox(height: 28),
            Text(Platform.isIOS ? 'Add to Apple Wallet' : 'Add to Google Wallet', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Confirm it’s you', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8), const Text('Enter the six-digit verification code sent to your registered mobile number.'),
            const SizedBox(height: 20),
            WmCodeInput(controller: _codeController, errorText: _error, onChanged: (_) => setState(() => _error = null)),
            if (_error != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(_error!, style: const TextStyle(color: WmTokens.error))),
            TextButton(
              onPressed: _resendSeconds == 0 && !_locked ? () {
                _startResendTimer();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('A new demo code is ready.')));
              } : null,
              child: Text(_resendSeconds == 0 ? 'Resend code' : 'Resend code in ${_resendSeconds}s'),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(contentPadding: EdgeInsets.zero, value: _acceptedTerms, onChanged: (value) => setState(() => _acceptedTerms = value ?? false), title: const Text('I agree to the card terms for digital wallets.', style: TextStyle(fontSize: 13))),
            const SizedBox(height: 20),
            if (_isAdding) const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator())),
            WmWalletButton(label: _isAdding ? 'Adding card…' : (Platform.isIOS ? 'Add to Apple Wallet' : 'Add to Google Wallet'), onPressed: _acceptedTerms && !_isAdding && !_locked ? _verifyCode : null),
            const SizedBox(height: 12), const Text('Demo: any six-digit code works except 000000.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
          ],
        ]),
      );
}
