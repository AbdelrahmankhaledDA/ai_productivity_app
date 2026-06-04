import 'dart:async';

import 'package:hive_ce/hive_ce.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/hive_service.dart';
import '../../../../core/utils/custom_exceptions.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/repositories/note_repository.dart';
import '../models/note_model.dart';

class NoteRepositoryImpl implements NoteRepository {
  NoteRepositoryImpl(this._hiveService);

  final HiveService _hiveService;
  final _uuid = const Uuid();
  final _changes = StreamController<List<NoteEntity>>.broadcast();

  @override
  Future<List<NoteEntity>> getNotes() async {
    final models = await _readAllModels();
    return _sortedEntities(models);
  }

  @override
  Stream<List<NoteEntity>> watchNotes() async* {
    yield await getNotes();
    yield* _changes.stream;
  }

  @override
  Future<NoteEntity> saveNote(NoteEntity note) async {
    try {
      final box = await _notesBox();
      final now = DateTime.now();
      final model = NoteModel.fromEntity(
        note.copyWith(updatedAt: now, isSynced: false),
      );
      await box.put(model.id, model);
      await _emitChanges();
      return model.toEntity();
    } on DatabaseException {
      rethrow;
    } catch (error) {
      throw DatabaseException(
        message: 'Failed to save note',
        boxName: AppStrings.notesBoxName,
        key: note.id,
        cause: error,
      );
    }
  }

  @override
  Future<void> deleteNote(String id) async {
    try {
      final box = await _notesBox();
      await box.delete(id);
      await _emitChanges();
    } on DatabaseException {
      rethrow;
    } catch (error) {
      throw DatabaseException(
        message: 'Failed to delete note',
        boxName: AppStrings.notesBoxName,
        key: id,
        cause: error,
      );
    }
  }

  @override
  Future<List<NoteEntity>> getUnsyncedNotes() async {
    final models = await _readAllModels();
    return models
        .where((note) => !note.isSynced)
        .map((note) => note.toEntity())
        .toList();
  }

  Future<Box<NoteModel>> _notesBox() {
    return _hiveService.openBox<NoteModel>(AppStrings.notesBoxName);
  }

  Future<List<NoteModel>> _readAllModels() async {
    final box = await _notesBox();
    return box.values.toList();
  }

  List<NoteEntity> _sortedEntities(List<NoteModel> models) {
    final entities = models.map((model) => model.toEntity()).toList();
    entities.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return entities;
  }

  Future<void> _emitChanges() async {
    final entities = await getNotes();
    if (!_changes.isClosed) {
      _changes.add(entities);
    }
  }

  NoteEntity createDraft({required String title, String content = ''}) {
    return NoteEntity(
      id: _uuid.v4(),
      title: title.trim(),
      content: content.trim(),
      isSynced: false,
      updatedAt: DateTime.now(),
    );
  }
}
