// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tasks_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(watchTasksUseCase)
final watchTasksUseCaseProvider = WatchTasksUseCaseProvider._();

final class WatchTasksUseCaseProvider
    extends
        $FunctionalProvider<
          WatchTasksUseCase,
          WatchTasksUseCase,
          WatchTasksUseCase
        >
    with $Provider<WatchTasksUseCase> {
  WatchTasksUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchTasksUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchTasksUseCaseHash();

  @$internal
  @override
  $ProviderElement<WatchTasksUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WatchTasksUseCase create(Ref ref) {
    return watchTasksUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchTasksUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchTasksUseCase>(value),
    );
  }
}

String _$watchTasksUseCaseHash() => r'd1afe71f10a957632f72572664508cff657ce5f9';

@ProviderFor(tasksStream)
final tasksStreamProvider = TasksStreamProvider._();

final class TasksStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskEntity>>,
          List<TaskEntity>,
          Stream<List<TaskEntity>>
        >
    with $FutureModifier<List<TaskEntity>>, $StreamProvider<List<TaskEntity>> {
  TasksStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tasksStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tasksStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<TaskEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskEntity>> create(Ref ref) {
    return tasksStream(ref);
  }
}

String _$tasksStreamHash() => r'c81a79ebd663eb09be84b10ca819c24f24114b00';
