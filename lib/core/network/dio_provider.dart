import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:notice_101/core/network/mock_api_adapter.dart';
import 'package:notice_101/core/network/mock_api_settings.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dio_provider.g.dart';

/// Shared by the mock API and the debug switch that makes it fail.
@Riverpod(keepAlive: true)
MockApiSettings mockApiSettings(Ref ref) => MockApiSettings();

/// Kept alive because the mock adapter holds the read flags in memory.
@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final dio = Dio()
    ..httpClientAdapter = MockApiAdapter(
      settings: ref.watch(mockApiSettingsProvider),
      loadJson: () => rootBundle.loadString('assets/mock/notices.json'),
      isOnline: _isOnline,
    );
  ref.onDispose(dio.close);
  return dio;
}

Future<bool> _isOnline() async {
  final connections = await Connectivity().checkConnectivity();
  return !connections.contains(ConnectivityResult.none);
}
