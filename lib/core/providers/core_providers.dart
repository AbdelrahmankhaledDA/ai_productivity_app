import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../utils/connectivity_service.dart';

part 'core_providers.g.dart';

@Riverpod(keepAlive: true)
ConnectivityService connectivityService(Ref ref) {
  return ConnectivityService(Connectivity());
}

@riverpod
Stream<List<ConnectivityResult>> connectivityStatus(Ref ref) {
  return ref.watch(connectivityServiceProvider).onStatusChanged;
}
