import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/presentation/async_refresh.dart';
import '../data/home_repository_provider.dart';
import '../domain/home_summary.dart';

part 'home_controller.g.dart';

@Riverpod(retry: noAutoRetry)
class HomeController extends _$HomeController with AsyncRefresh<HomeSummary> {
  @override
  Future<HomeSummary> build() {
    reloadOnReconnect();
    return initialFetch();
  }

  @override
  Future<HomeSummary> fetch() => ref.read(homeRepositoryProvider).load();
}
