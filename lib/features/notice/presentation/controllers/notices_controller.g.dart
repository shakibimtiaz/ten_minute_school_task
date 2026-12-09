// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the notice list. Read changes are optimistic: the UI updates at once,
/// then rolls back if the save fails.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Owns the notice list. Read changes are optimistic: the UI updates at once,
/// then rolls back if the save fails.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticeFeed> {
  /// Owns the notice list. Read changes are optimistic: the UI updates at once,
  /// then rolls back if the save fails.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'a36a375f756fff904c802063d819e7b9a6f45628';

/// Owns the notice list. Read changes are optimistic: the UI updates at once,
/// then rolls back if the save fails.

abstract class _$NoticesController extends $AsyncNotifier<NoticeFeed> {
  FutureOr<NoticeFeed> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticeFeed>, NoticeFeed>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticeFeed>, NoticeFeed>,
              AsyncValue<NoticeFeed>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
