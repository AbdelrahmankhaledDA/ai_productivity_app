import 'package:hive_ce/hive_ce.dart';
import 'package:aiproductivityapp/features/tasks/data/models/task_model.dart';
import 'package:aiproductivityapp/features/notes/data/models/note_model.dart';

void registerHiveAdapters() {
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(TaskPriorityHiveAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(TaskModelAdapter());
  }
  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(NoteModelAdapter());
  }
}
