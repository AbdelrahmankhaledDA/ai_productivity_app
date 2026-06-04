// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ActiveAiProviderNotifier)
final activeAiProviderProvider = ActiveAiProviderNotifierProvider._();

final class ActiveAiProviderNotifierProvider
    extends $NotifierProvider<ActiveAiProviderNotifier, AiProvider> {
  ActiveAiProviderNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeAiProviderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeAiProviderNotifierHash();

  @$internal
  @override
  ActiveAiProviderNotifier create() => ActiveAiProviderNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiProvider value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AiProvider>(value),
    );
  }
}

String _$activeAiProviderNotifierHash() =>
    r'2a4966cc8e2789846581d3f0c5aed93941dbbbe0';

abstract class _$ActiveAiProviderNotifier extends $Notifier<AiProvider> {
  AiProvider build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AiProvider, AiProvider>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AiProvider, AiProvider>,
              AiProvider,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

@ProviderFor(aiRepository)
final aiRepositoryProvider = AiRepositoryProvider._();

final class AiRepositoryProvider
    extends $FunctionalProvider<AiRepository, AiRepository, AiRepository>
    with $Provider<AiRepository> {
  AiRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiRepositoryHash();

  @$internal
  @override
  $ProviderElement<AiRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AiRepository create(Ref ref) {
    return aiRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AiRepository>(value),
    );
  }
}

String _$aiRepositoryHash() => r'c9d51da3140c47bbeae06f55fdef54f7827e78e5';

@ProviderFor(sendChatMessageUseCase)
final sendChatMessageUseCaseProvider = SendChatMessageUseCaseProvider._();

final class SendChatMessageUseCaseProvider
    extends
        $FunctionalProvider<
          SendChatMessageUseCase,
          SendChatMessageUseCase,
          SendChatMessageUseCase
        >
    with $Provider<SendChatMessageUseCase> {
  SendChatMessageUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sendChatMessageUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sendChatMessageUseCaseHash();

  @$internal
  @override
  $ProviderElement<SendChatMessageUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SendChatMessageUseCase create(Ref ref) {
    return sendChatMessageUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SendChatMessageUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SendChatMessageUseCase>(value),
    );
  }
}

String _$sendChatMessageUseCaseHash() =>
    r'957d2a17cd96260ba8242d3e985ce6cb0b51f707';

@ProviderFor(splitTaskUseCase)
final splitTaskUseCaseProvider = SplitTaskUseCaseProvider._();

final class SplitTaskUseCaseProvider
    extends
        $FunctionalProvider<
          SplitTaskUseCase,
          SplitTaskUseCase,
          SplitTaskUseCase
        >
    with $Provider<SplitTaskUseCase> {
  SplitTaskUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'splitTaskUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$splitTaskUseCaseHash();

  @$internal
  @override
  $ProviderElement<SplitTaskUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SplitTaskUseCase create(Ref ref) {
    return splitTaskUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SplitTaskUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SplitTaskUseCase>(value),
    );
  }
}

String _$splitTaskUseCaseHash() => r'688c09e372927fcff1b73d06e8e62292cd1f6bd0';
