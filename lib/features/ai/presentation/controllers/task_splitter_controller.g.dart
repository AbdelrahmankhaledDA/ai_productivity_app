// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_splitter_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TaskSplitterNotifier)
final taskSplitterProvider = TaskSplitterNotifierProvider._();

final class TaskSplitterNotifierProvider
    extends
        $NotifierProvider<
          TaskSplitterNotifier,
          AsyncValue<List<SubTaskEntity>>
        > {
  TaskSplitterNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taskSplitterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taskSplitterNotifierHash();

  @$internal
  @override
  TaskSplitterNotifier create() => TaskSplitterNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<SubTaskEntity>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<SubTaskEntity>>>(
        value,
      ),
    );
  }
}

String _$taskSplitterNotifierHash() =>
    r'04bab770124b96213cc3097c823dd88fc1a9748f';

abstract class _$TaskSplitterNotifier
    extends $Notifier<AsyncValue<List<SubTaskEntity>>> {
  AsyncValue<List<SubTaskEntity>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<List<SubTaskEntity>>,
              AsyncValue<List<SubTaskEntity>>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<SubTaskEntity>>,
                AsyncValue<List<SubTaskEntity>>
              >,
              AsyncValue<List<SubTaskEntity>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
