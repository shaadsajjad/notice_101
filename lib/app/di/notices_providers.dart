import 'package:notice_101/core/network/dio_provider.dart';
import 'package:notice_101/features/notices/data/notices_api.dart';
import 'package:notice_101/features/notices/data/notices_repository_impl.dart';
import 'package:notice_101/features/notices/data/read_flags_store.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'notices_providers.g.dart';

/// The one place that connects the data layer to the app. It returns the
/// domain interface, so presentation code never imports the data layer.
@Riverpod(keepAlive: true)
NoticesRepository noticesRepository(Ref ref) => NoticesRepositoryImpl(
  NoticesApi(ref.watch(dioProvider)),
  ReadFlagsStore(SharedPreferencesAsync()),
);
