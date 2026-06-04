import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/hive_service.dart';
import '../../../../core/utils/injection.dart';
import '../../domain/repositories/note_repository.dart';
import '../repositories/note_repository_impl.dart';

part 'note_repository_provider.g.dart';

@Riverpod(keepAlive: true)
NoteRepository noteRepository(Ref ref) {
  return NoteRepositoryImpl(sl<HiveService>());
}
