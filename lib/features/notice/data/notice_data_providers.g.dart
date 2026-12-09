// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(noticeMockServer)
final noticeMockServerProvider = NoticeMockServerProvider._();

final class NoticeMockServerProvider
    extends
        $FunctionalProvider<
          NoticeMockServer,
          NoticeMockServer,
          NoticeMockServer
        >
    with $Provider<NoticeMockServer> {
  NoticeMockServerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeMockServerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeMockServerHash();

  @$internal
  @override
  $ProviderElement<NoticeMockServer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticeMockServer create(Ref ref) {
    return noticeMockServer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeMockServer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeMockServer>(value),
    );
  }
}

String _$noticeMockServerHash() => r'081c29124e08e061655df7cfe5a26a5f9710b094';

@ProviderFor(noticeDio)
final noticeDioProvider = NoticeDioProvider._();

final class NoticeDioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  NoticeDioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeDioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeDioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return noticeDio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$noticeDioHash() => r'a580c552b19f75fbeb52677513b30fa8eb9c3674';

/// The real [NoticeRepository]. `main.dart` binds the domain provider to this.

@ProviderFor(noticeRepositoryImpl)
final noticeRepositoryImplProvider = NoticeRepositoryImplProvider._();

/// The real [NoticeRepository]. `main.dart` binds the domain provider to this.

final class NoticeRepositoryImplProvider
    extends
        $FunctionalProvider<
          NoticeRepository,
          NoticeRepository,
          NoticeRepository
        >
    with $Provider<NoticeRepository> {
  /// The real [NoticeRepository]. `main.dart` binds the domain provider to this.
  NoticeRepositoryImplProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryImplProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryImplHash();

  @$internal
  @override
  $ProviderElement<NoticeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticeRepository create(Ref ref) {
    return noticeRepositoryImpl(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeRepository>(value),
    );
  }
}

String _$noticeRepositoryImplHash() =>
    r'28fcf196f9cfd673ade11030bee1905bdd8d6f0e';
