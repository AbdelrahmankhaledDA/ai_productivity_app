import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/hive_service.dart';
import '../../../../core/utils/injection.dart';
import '../../domain/repositories/task_repository.dart';
import '../repositories/task_repository_impl.dart';

part 'task_repository_provider.g.dart';

@Riverpod(keepAlive: true)
TaskRepository taskRepository(Ref ref) {
  return TaskRepositoryImpl(sl<HiveService>());
}
