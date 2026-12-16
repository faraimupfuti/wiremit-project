import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

/// A small showcase of the shared components used by feature screens.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  late final TextEditingController _codeController;
  String _documentType = 'Passport';

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: '123456');
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Component gallery')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Buttons', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            WmPrimaryButton(label: 'Primary action', onPressed: () {}),
            const SizedBox(height: 8),
            const WmWalletButton(label: 'Wallet action', onPressed: null),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: () {}, child: const Text('Secondary action')),
            const SizedBox(height: 24),
            Text('Status chips', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            const Wrap(spacing: 8, runSpacing: 8, children: [
              WmStatusChip('Active', kind: WmStatusKind.success),
              WmStatusChip('Pending', kind: WmStatusKind.warning),
              WmStatusChip('Failed', kind: WmStatusKind.error),
              WmStatusChip('Cancelled'),
            ]),
            const SizedBox(height: 24),
            Text('Card and information patterns', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            const WmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Reusable card', style: TextStyle(fontWeight: FontWeight.bold)), SizedBox(height: 6), Text('Shared surfaces use the same radius and spacing tokens.')])),
            const WmInfoRow(label: 'Card number', value: '•••• 4417'),
            const WmAmount(amount: 'USD 1,240.50', label: 'Amount display'),
            const SizedBox(height: 24),
            Text('Form patterns', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            WmSegmentedControl(options: const ['Passport', 'National ID', 'Licence'], selected: _documentType, onSelectionChanged: (value) => setState(() => _documentType = value)),
            const SizedBox(height: 14),
            WmCodeInput(controller: _codeController),
            const SizedBox(height: 24),
            Text('Progress and camera placeholder', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            const WmStepIndicator(currentStep: 2),
            const SizedBox(height: 14),
            const WmCameraFrame(),
            const SizedBox(height: 24),
            Text('Theme preview', style: Theme.of(context).textTheme.titleLarge),
            const Text('Use the dashboard settings to preview system, light and dark appearances.'),
          ],
        ),
      );
}
