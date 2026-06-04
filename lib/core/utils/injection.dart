import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_config.dart';
import '../constants/app_strings.dart';
import '../database/hive_adapters.dart';
import '../database/hive_service.dart';
import '../database/sync_engine.dart';
import '../database/sync_queue.dart';
import '../network/api_client.dart';
import 'connectivity_service.dart';
import 'notification_service.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  if (sl.isRegistered<HiveService>()) return;

  final hiveService = HiveService();
  await hiveService.initLocalDatabase();

  registerHiveAdapters();

  await hiveService.openBox<dynamic>(AppStrings.hiveBoxName);
  await hiveService.openBox<Map>(AppStrings.syncQueueBoxName);

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );

  await NotificationService.instance.initialize();

  final apiClient = ApiClient(baseUrl: AppConfig.apiBaseUrl);
  final connectivityService = ConnectivityService(Connectivity());
  final syncQueue = SyncQueue(hiveService);

  sl
    ..registerSingleton<HiveService>(hiveService)
    ..registerLazySingleton<ApiClient>(() => apiClient)
    ..registerLazySingleton<Dio>(() => sl<ApiClient>().dio)
    ..registerLazySingleton<SupabaseClient>(() => Supabase.instance.client)
    ..registerLazySingleton<SyncQueue>(() => syncQueue)
    ..registerLazySingleton<ConnectivityService>(() => connectivityService)
    ..registerLazySingleton<SyncEngine>(
      () => SyncEngine(
        connectivityService: sl<ConnectivityService>(),
        syncQueue: sl<SyncQueue>(),
        supabaseClient: sl<SupabaseClient>(),
      ),
    );
}

Future<void> disposeDependencies() async {
  sl<SyncEngine>().stop();

  if (sl.isRegistered<HiveService>()) {
    final hiveService = sl<HiveService>();
    await hiveService.closeBox(AppStrings.hiveBoxName);
    await hiveService.closeBox(AppStrings.syncQueueBoxName);
    await hiveService.closeBox(AppStrings.tasksBoxName);
    await hiveService.closeBox(AppStrings.notesBoxName);
  }

  await sl.reset();
}
