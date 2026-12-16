import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wm_ui/wm_ui.dart';
import 'review_screen.dart';

class LivenessScreen extends StatefulWidget {
  const LivenessScreen({super.key, required this.documentType, required this.fileName, this.encryptedFilePath});
  final String documentType;
  final String fileName;
  final String? encryptedFilePath;

  @override
  State<LivenessScreen> createState() => _LivenessScreenState();
}

class _LivenessScreenState extends State<LivenessScreen> {
  late final List<String> _checks;
  Timer? _timeout;
  int _step = 0;
  bool _debugFail = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    // Random order is chosen once for this attempt, not on every rebuild.
    _checks = ['Look straight', 'Blink', 'Turn left', 'Turn right', 'Smile']
      ..shuffle(Random());
    _startTimeout();
  }

  void _startTimeout() {
    _timeout?.cancel();
    _timeout = Timer(const Duration(minutes: 2), () {
      if (mounted) setState(() => _failed = true);
    });
  }

  Future<void> _completeCheck() async {
    if (_debugFail) {
      _timeout?.cancel();
      setState(() => _failed = true);
      return;
    }

    await HapticFeedback.selectionClick();
    if (_step == _checks.length - 1) {
      _timeout?.cancel();
      await HapticFeedback.successNotification();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ReviewScreen(documentType: widget.documentType, fileName: widget.fileName, encryptedFilePath: widget.encryptedFilePath),
        ),
      );
      return;
    }

    setState(() => _step++);
    // Announce the new instruction to screen-reader users.
    SemanticsService.announce(_checks[_step], Directionality.of(context));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Check complete.')),
    );
  }

  void _retry() {
    setState(() {
      _failed = false;
      _debugFail = false;
      _step = 0;
      _checks.shuffle(Random());
    });
    _startTimeout();
    SemanticsService.announce(_checks.first, Directionality.of(context));
  }

  @override
  void dispose() {
    _timeout?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Selfie check')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Step 2 of 3 · Liveness'),
          const SizedBox(height: 12),
          const LinearProgressIndicator(value: 2 / 3),
          const SizedBox(height: 26),
          if (_failed) ...[
            const Icon(Icons.error_outline, color: WmTokens.error, size: 64),
            const SizedBox(height: 12),
            Text('Liveness check failed', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text('We could not complete the check in time. Move to a well-lit area, keep your face in the frame and try again.', textAlign: TextAlign.center),
            const SizedBox(height: 24),
            WmPrimaryButton(label: 'Try again', onPressed: _retry),
          ] else ...[
            Semantics(
              label: 'Camera preview placeholder. This practical uses a simulated liveness check.',
              child: Center(
                child: Container(
                  width: 220,
                  height: 250,
                  decoration: BoxDecoration(
                    border: Border.all(color: WmTokens.brand, width: 3),
                    borderRadius: BorderRadius.circular(110),
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
                  child: const Center(child: Icon(Icons.face_outlined, size: 100)),
                ),
              ),
            ),
            const SizedBox(height: 26),
            Semantics(liveRegion: true, child: Text(_checks[_step], textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold))),
            const SizedBox(height: 8),
            const Text('Follow the instruction shown above. Hold the pose until the check completes.', textAlign: TextAlign.center),
            const SizedBox(height: 22),
            WmPrimaryButton(label: 'I have completed this check', onPressed: _completeCheck),
            const SizedBox(height: 16),
            Text('Check ${_step + 1} of ${_checks.length}', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            SwitchListTile(title: const Text('Debug: fail next check'), value: _debugFail, onChanged: (value) => setState(() => _debugFail = value)),
            const SizedBox(height: 8),
            const Text('This is a mock liveness flow. No face detection or biometric processing is performed.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
          ],
        ],
      ),
    );
  }
}
