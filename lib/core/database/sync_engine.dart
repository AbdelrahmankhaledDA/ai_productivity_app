import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_strings.dart';
import '../utils/connectivity_service.dart';
import 'sync_queue.dart';

class SyncEngine {
  SyncEngine({
    required ConnectivityService connectivityService,
    required SyncQueue syncQueue,
    required SupabaseClient supabaseClient,
  })  : _connectivityService = connectivityService,
        _syncQueue = syncQueue,
        _supabaseClient = supabaseClient;

  final ConnectivityService _connectivityService;
  final SyncQueue _syncQueue;
  final SupabaseClient _supabaseClient;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isFlushing = false;

  void start() {
    _subscription = _connectivityService.onStatusChanged.listen(
      (results) async {
        final isOnline = results.isNotEmpty &&
            !results.every((r) => r == ConnectivityResult.none);
        if (isOnline) await _flush();
      },
    );
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
  }

  Future<void> flushNow() async {
    await _flush();
  }

  Future<void> _flush() async {
    if (_isFlushing) return;
    _isFlushing = true;

    try {
      final pending = await _syncQueue.pendingItems();
      if (pending.isEmpty) return;

      final upsertsByTable = <String, List<Map<String, dynamic>>>{};
      final deletesByTable = <String, List<String>>{};

      for (final item in pending) {
        final operation = item['operation'] as String?;
        final table =
            item['table'] as String? ?? AppStrings.tasksSupabaseTable;
        final payload = item['payload'];

        if (payload is! Map) continue;
        final data = Map<String, dynamic>.from(payload);

        if (operation == 'upsert') {
          upsertsByTable.putIfAbsent(table, () => []).add(data);
        } else if (operation == 'delete') {
          final id = data['id'];
          if (id is String) {
            deletesByTable.putIfAbsent(table, () => []).add(id);
          }
        }
      }

      for (final entry in upsertsByTable.entries) {
        if (entry.value.isNotEmpty) {
          await _supabaseClient.from(entry.key).upsert(entry.value);
        }
      }

      for (final entry in deletesByTable.entries) {
        for (final id in entry.value) {
          await _supabaseClient.from(entry.key).delete().eq('id', id);
        }
      }

      await _syncQueue.clear();
    } catch (_) {
    } finally {
      _isFlushing = false;
    }
  }
}
