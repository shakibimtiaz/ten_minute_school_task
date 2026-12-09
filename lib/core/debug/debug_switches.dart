import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debug_switches.g.dart';

/// The mock API never fails at random. These one-shot switches make the next
/// load or the next save fail exactly once, so the error state and the
/// rollback can be shown on demand.
class DebugSwitches {
  bool _failNextLoad = false;
  bool _failNextSave = false;

  void failNextLoad() => _failNextLoad = true;

  void failNextSave() => _failNextSave = true;

  /// Returns true once after [failNextLoad], then resets.
  bool consumeLoadFailure() {
    final fail = _failNextLoad;
    _failNextLoad = false;
    return fail;
  }

  /// Returns true once after [failNextSave], then resets.
  bool consumeSaveFailure() {
    final fail = _failNextSave;
    _failNextSave = false;
    return fail;
  }
}

@Riverpod(keepAlive: true)
DebugSwitches debugSwitches(Ref ref) => DebugSwitches();
