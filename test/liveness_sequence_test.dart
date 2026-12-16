import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_flutter_practical/core/liveness/liveness_sequence.dart';

void main() {
  group('LivenessSequence', () {
    test('moves through all five prompts and completes', () {
      final sequence = LivenessSequence(random: Random(4));
      for (var step = 0; step < 5; step++) {
        sequence.completeCurrentCheck();
      }
      expect(sequence.isComplete, isTrue);
      expect(sequence.completedChecks, 5);
    });

    test('stops when a check fails', () {
      final sequence = LivenessSequence(random: Random(2));
      sequence.completeCurrentCheck(shouldFail: true);
      expect(sequence.hasFailed, isTrue);
      sequence.completeCurrentCheck();
      expect(sequence.completedChecks, 0);
    });

    test('records a timeout', () {
      final sequence = LivenessSequence(random: Random(3));
      sequence.timeOut();
      expect(sequence.hasTimedOut, isTrue);
      sequence.completeCurrentCheck();
      expect(sequence.completedChecks, 0);
    });
  });
}
