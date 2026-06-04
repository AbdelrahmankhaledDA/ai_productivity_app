import '../entities/note_entity.dart';
import '../repositories/note_repository.dart';

class WatchNotesUseCase {
  const WatchNotesUseCase(this._repository);

  final NoteRepository _repository;

  Stream<List<NoteEntity>> call() => _repository.watchNotes();
}
