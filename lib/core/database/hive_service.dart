import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../utils/custom_exceptions.dart';

class HiveService {
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> initLocalDatabase() async {
    if (_isInitialized) return;
    try {
      await Hive.initFlutter();
      _isInitialized = true;
    } on HiveError catch (error) {
      throw DatabaseException(
        message: 'Hive engine failed to initialize',
        cause: error,
      );
    } catch (error) {
      throw DatabaseException(
        message: 'Local database initialization failed',
        cause: error,
      );
    }
  }

  Future<Box<T>> openBox<T>(String boxName) async {
    _ensureReady(boxName);
    try {
      if (Hive.isBoxOpen(boxName)) {
        return Hive.box<T>(boxName);
      }
      return await Hive.openBox<T>(boxName);
    } on HiveError catch (error) {
      throw DatabaseException(
        message: 'Failed to open storage box',
        boxName: boxName,
        cause: error,
      );
    } catch (error) {
      throw DatabaseException(
        message: 'Unexpected error while opening storage box',
        boxName: boxName,
        cause: error,
      );
    }
  }

  Future<void> put<T>({
    required String boxName,
    required dynamic key,
    required T value,
  }) async {
    try {
      final box = await openBox<dynamic>(boxName);
      await box.put(key, value);
    } on DatabaseException {
      rethrow;
    } on HiveError catch (error) {
      throw DatabaseException(
        message: 'Failed to save value',
        boxName: boxName,
        key: key.toString(),
        cause: error,
      );
    } catch (error) {
      throw DatabaseException(
        message: 'Unexpected error while saving value',
        boxName: boxName,
        key: key.toString(),
        cause: error,
      );
    }
  }

  Future<T?> get<T>({required String boxName, required dynamic key}) async {
    try {
      final box = await openBox<dynamic>(boxName);
      final raw = box.get(key);
      if (raw == null) return null;
      return raw as T;
    } on DatabaseException {
      rethrow;
    } on HiveError catch (error) {
      throw DatabaseException(
        message: 'Failed to read value',
        boxName: boxName,
        key: key.toString(),
        cause: error,
      );
    } catch (error) {
      throw DatabaseException(
        message: 'Unexpected error while reading value',
        boxName: boxName,
        key: key.toString(),
        cause: error,
      );
    }
  }

  Future<void> delete({required String boxName, required dynamic key}) async {
    try {
      final box = await openBox<dynamic>(boxName);
      await box.delete(key);
    } on DatabaseException {
      rethrow;
    } on HiveError catch (error) {
      throw DatabaseException(
        message: 'Failed to delete value',
        boxName: boxName,
        key: key.toString(),
        cause: error,
      );
    } catch (error) {
      throw DatabaseException(
        message: 'Unexpected error while deleting value',
        boxName: boxName,
        key: key.toString(),
        cause: error,
      );
    }
  }

  Future<void> clear({required String boxName}) async {
    try {
      final box = await openBox<dynamic>(boxName);
      await box.clear();
    } on DatabaseException {
      rethrow;
    } on HiveError catch (error) {
      throw DatabaseException(
        message: 'Failed to clear storage box',
        boxName: boxName,
        cause: error,
      );
    } catch (error) {
      throw DatabaseException(
        message: 'Unexpected error while clearing storage box',
        boxName: boxName,
        cause: error,
      );
    }
  }

  Future<void> closeBox(String boxName) async {
    _ensureReady(boxName);
    try {
      if (Hive.isBoxOpen(boxName)) {
        await Hive.box<dynamic>(boxName).close();
      }
    } on HiveError catch (error) {
      throw DatabaseException(
        message: 'Failed to close storage box',
        boxName: boxName,
        cause: error,
      );
    } catch (error) {
      throw DatabaseException(
        message: 'Unexpected error while closing storage box',
        boxName: boxName,
        cause: error,
      );
    }
  }

  void _ensureReady(String boxName) {
    if (!_isInitialized) {
      throw DatabaseException(
        message: 'Local database is not initialized. Call initLocalDatabase first',
        boxName: boxName,
      );
    }
  }
}
