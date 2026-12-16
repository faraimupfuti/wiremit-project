import 'dart:math';

/// Tracks the prompts used by the simulated liveness screen.
/// It never analyses a real face or gesture.
class LivenessSequence {
  LivenessSequence({Random? random}) : _random = random ?? Random() {
    reset();
  }

  final Random _random;
  static const prompts = ['Look straight', 'Blink', 'Turn left', 'Turn right', 'Smile'];
  late List<String> _orderedPrompts;
  int _completedChecks = 0;
  bool _hasFailed = false;
  bool _hasTimedOut = false;

  String get currentPrompt => _orderedPrompts[_completedChecks.clamp(0, totalChecks - 1).toInt()];
  int get completedChecks => _completedChecks;
  int get totalChecks => _orderedPrompts.length;
  bool get isComplete => _completedChecks == totalChecks && !_hasFailed && !_hasTimedOut;
  bool get hasFailed => _hasFailed;
  bool get hasTimedOut => _hasTimedOut;

  void reset() {
    _orderedPrompts = List<String>.of(prompts)..shuffle(_random);
    _completedChecks = 0;
    _hasFailed = false;
    _hasTimedOut = false;
  }

  void completeCurrentCheck({bool shouldFail = false}) {
    if (isComplete || _hasFailed || _hasTimedOut) return;
    if (shouldFail) {
      _hasFailed = true;
      return;
    }
    _completedChecks++;
  }

  void timeOut() => _hasTimedOut = true;
}
