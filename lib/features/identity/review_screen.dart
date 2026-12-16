import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';
import '../../core/security/document_vault.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.documentType, required this.fileName, this.encryptedFilePath});
  final String documentType;
  final String fileName;
  final String? encryptedFilePath;
  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool _confirmed = false;
  bool _submitted = false;
  final DocumentVault _vault = DocumentVault();

  Future<void> _submit() async {
    await _vault.deleteTemporaryFile(widget.encryptedFilePath);
    if (mounted) setState(() => _submitted = true);
  }
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Review and submit')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          const Text('Step 3 of 3 · Review'), const SizedBox(height: 12), const LinearProgressIndicator(value: 1), const SizedBox(height: 24),
          if (_submitted) ...[
            const SizedBox(height: 70), const Icon(Icons.task_alt, size: 72, color: WmTokens.success), const SizedBox(height: 18),
            Text('Verification submitted', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8), const Text('Your documents have been submitted for review. We will update your verification status.', textAlign: TextAlign.center),
            const SizedBox(height: 24), WmPrimaryButton(label: 'Back to dashboard', onPressed: () => Navigator.popUntil(context, (route) => route.isFirst)),
          ] else ...[
            WmCard(child: Column(children: [const Icon(Icons.description_outlined, size: 34), const SizedBox(height: 8), Text(widget.documentType, style: const TextStyle(fontWeight: FontWeight.bold)), Text(widget.fileName, style: Theme.of(context).textTheme.bodySmall)])),
            const SizedBox(height: 14), const WmCard(child: Row(children: [Icon(Icons.face_outlined, size: 34), SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Selfie check', style: TextStyle(fontWeight: FontWeight.bold)), Text('Liveness checks completed')])) , WmStatusChip('Passed', kind: WmStatusKind.success)])),
            const SizedBox(height: 20), CheckboxListTile(contentPadding: EdgeInsets.zero, value: _confirmed, onChanged: (value) => setState(() => _confirmed = value ?? false), title: const Text('I confirm these details are mine and agree to submit them for identity verification.')),
            const SizedBox(height: 20), WmPrimaryButton(label: 'Submit for review', onPressed: _confirmed ? _submit : null),
          ],
        ]),
      );
}
