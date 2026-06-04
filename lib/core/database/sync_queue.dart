import '../constants/app_strings.dart';
import '../utils/custom_exceptions.dart';
import 'hive_service.dart';

class SyncQueue {
  SyncQueue(this._hiveService);

  final HiveService _hiveService;

  static const String _keyField = 'key';
  static const String _payloadField = 'payload';
  static const String _operationField = 'operation';
  static const String _tableField = 'table';
  static const String _createdAtField = 'createdAt';

  Future<void> enqueue({
    required String key,
    required String operation,
    required String table,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final box = await _hiveService.openBox<Map>(AppStrings.syncQueueBoxName);
      await box.add({
        _keyField: key,
        _operationField: operation,
        _tableField: table,
        _payloadField: payload,
        _createdAtField: DateTime.now().toIso8601String(),
      });
    } on DatabaseException {
      rethrow;
    } catch (error) {
      throw DatabaseException(
        message: 'Failed to enqueue sync operation',
        boxName: AppStrings.syncQueueBoxName,
        key: key,
        cause: error,
      );
    }
  }

  Future<List<Map<dynamic, dynamic>>> pendingItems() async {
    try {
      final box = await _hiveService.openBox<Map>(AppStrings.syncQueueBoxName);
      return box.values
          .map((item) => Map<dynamic, dynamic>.from(item))
          .toList();
    } on DatabaseException {
      rethrow;
    } catch (error) {
      throw DatabaseException(
        message: 'Failed to read pending sync operations',
        boxName: AppStrings.syncQueueBoxName,
        cause: error,
      );
    }
  }

  Future<void> clear() async {
    await _hiveService.clear(boxName: AppStrings.syncQueueBoxName);
  }
}
