import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers/note_repository_provider.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/usecases/watch_notes_usecase.dart';

part 'notes_providers.g.dart';

@riverpod
WatchNotesUseCase watchNotesUseCase(Ref ref) {
  return WatchNotesUseCase(ref.watch(noteRepositoryProvider));
}

@riverpod
Stream<List<NoteEntity>> notesStream(Ref ref) {
  return ref.watch(watchNotesUseCaseProvider).call();
}
