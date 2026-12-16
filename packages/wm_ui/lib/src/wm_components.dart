import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'wm_tokens.dart';

/// Primary action used consistently across the app.
class WmPrimaryButton extends StatelessWidget {
  const WmPrimaryButton({super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: WmTokens.buttonHeight,
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: icon == null ? const SizedBox.shrink() : Icon(icon),
          label: Text(label),
          style: FilledButton.styleFrom(
            backgroundColor: WmTokens.brand,
            foregroundColor: Colors.white,
            shape: const StadiumBorder(),
            textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      );
}

/// Small semantic status label. The colour communicates state, not decoration.
class WmStatusChip extends StatelessWidget {
  const WmStatusChip(this.label, {super.key, this.kind = WmStatusKind.neutral});
  final String label;
  final WmStatusKind kind;

  @override
  Widget build(BuildContext context) {
    final color = switch (kind) {
      WmStatusKind.success => WmTokens.success,
      WmStatusKind.warning => WmTokens.warning,
      WmStatusKind.error => WmTokens.error,
      WmStatusKind.neutral => Theme.of(context).colorScheme.onSurfaceVariant,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

enum WmStatusKind { neutral, success, warning, error }

/// Reusable surface with the practical's 12-point card radius.
class WmCard extends StatelessWidget {
  const WmCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(WmTokens.radius)),
        child: Padding(padding: padding, child: child),
      );
}

/// Label/value row for account and card metadata.
class WmInfoRow extends StatelessWidget {
  const WmInfoRow({super.key, required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant))),
          Flexible(child: Text(value, textAlign: TextAlign.end, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
        ]),
      );
}

/// Platform-neutral wallet action. The feature screen supplies the platform label.
class WmWalletButton extends StatelessWidget {
  const WmWalletButton({super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: WmTokens.buttonHeight,
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon ?? Icons.account_balance_wallet_outlined),
          label: Text(label),
          style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
        ),
      );
}

/// Keeps monetary values aligned and easy to scan.
class WmAmount extends StatelessWidget {
  const WmAmount({super.key, required this.amount, this.label});
  final String amount;
  final String? label;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) Text(label!, style: Theme.of(context).textTheme.bodySmall),
          Text(amount, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
        ],
      );
}

/// Simple progress indicator for multi-step journeys.
class WmStepIndicator extends StatelessWidget {
  const WmStepIndicator({super.key, required this.currentStep, this.totalSteps = 3});
  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Step $currentStep of $totalSteps', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: totalSteps == 0 ? 0 : currentStep / totalSteps),
        ],
      );
}

/// Camera placeholder used when a simulator has no physical camera.
class WmCameraFrame extends StatelessWidget {
  const WmCameraFrame({super.key, this.label = 'Camera preview'});
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$label placeholder',
        child: Container(
          width: double.infinity,
          height: 210,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            border: Border.all(color: Theme.of(context).colorScheme.outline),
            borderRadius: BorderRadius.circular(WmTokens.radius),
          ),
          child: const Center(child: Icon(Icons.camera_alt_outlined, size: 44)),
        ),
      );
}

/// Compact numeric code field used by the wallet verification flow.
class WmCodeInput extends StatelessWidget {
  const WmCodeInput({super.key, required this.controller, this.onChanged, this.errorText});
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        maxLength: 6,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: 'Verification code',
          hintText: '123456',
          errorText: errorText,
          counterText: '',
          border: const OutlineInputBorder(),
        ),
      );
}

/// Reusable single-choice control for a short list of options.
class WmSegmentedControl extends StatelessWidget {
  const WmSegmentedControl({super.key, required this.options, required this.selected, required this.onSelectionChanged});
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelectionChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<String>(
        segments: options.map((option) => ButtonSegment<String>(value: option, label: Text(option))).toList(),
        selected: {selected},
        onSelectionChanged: (values) => onSelectionChanged(values.first),
      );
}
