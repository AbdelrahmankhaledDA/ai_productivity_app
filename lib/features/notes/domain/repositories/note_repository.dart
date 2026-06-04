import '../entities/note_entity.dart';

abstract class NoteRepository {
  Future<List<NoteEntity>> getNotes();

  Stream<List<NoteEntity>> watchNotes();

  Future<NoteEntity> saveNote(NoteEntity note);

  Future<void> deleteNote(String id);

  Future<List<NoteEntity>> getUnsyncedNotes();
}
