// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notes_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(watchNotesUseCase)
final watchNotesUseCaseProvider = WatchNotesUseCaseProvider._();

final class WatchNotesUseCaseProvider
    extends
        $FunctionalProvider<
          WatchNotesUseCase,
          WatchNotesUseCase,
          WatchNotesUseCase
        >
    with $Provider<WatchNotesUseCase> {
  WatchNotesUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchNotesUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchNotesUseCaseHash();

  @$internal
  @override
  $ProviderElement<WatchNotesUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WatchNotesUseCase create(Ref ref) {
    return watchNotesUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchNotesUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchNotesUseCase>(value),
    );
  }
}

String _$watchNotesUseCaseHash() => r'313672720e8bac9bff65bc81f5dd5af3dfa724c0';

@ProviderFor(notesStream)
final notesStreamProvider = NotesStreamProvider._();

final class NotesStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<NoteEntity>>,
          List<NoteEntity>,
          Stream<List<NoteEntity>>
        >
    with $FutureModifier<List<NoteEntity>>, $StreamProvider<List<NoteEntity>> {
  NotesStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notesStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notesStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<NoteEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<NoteEntity>> create(Ref ref) {
    return notesStream(ref);
  }
}

String _$notesStreamHash() => r'c8be1faa4e2240947330e913c1ff45ac57c65857';
