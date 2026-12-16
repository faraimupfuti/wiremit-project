import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';

void main() {
  testWidgets('primary button displays its label and handles a tap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: WmPrimaryButton(label: 'Continue', onPressed: () => tapped = true))));
    expect(find.text('Continue'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    expect(tapped, isTrue);
  });

  testWidgets('status chip displays the supplied state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: WmStatusChip('Pending', kind: WmStatusKind.warning))));
    expect(find.text('Pending'), findsOneWidget);
  });
}
