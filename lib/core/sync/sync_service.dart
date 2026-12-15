import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/home/data/home_repository.dart';

final pendingReportsCountProvider = FutureProvider<int>((ref) {
  return ref.watch(homeRepositoryProvider).pendingReportsCount();
});

/// Flushes queued crowd reports when connectivity returns or the app resumes.
class SyncService with WidgetsBindingObserver {
  SyncService(this._ref);
  final Ref _ref;
  bool _attached = false;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  bool attach() {
    if (_attached) return _attached;
    _attached = true;
    WidgetsBinding.instance.addObserver(this);
    _sub = Connectivity().onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (online) unawaited(flushPendingReports());
    }, onError: (_) {});
    return _attached;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(flushPendingReports());
    }
  }

  Future<void> flushPendingReports() async {
    try {
      final sent = await _ref.read(homeRepositoryProvider).syncPendingReports();
      _ref.invalidate(pendingReportsCountProvider);
      if (sent > 0) _ref.invalidate(homeSchedulesProvider);
    } catch (e) {
      debugPrint('[sync] flush skipped: $e');
    }
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_sub?.cancel() ?? Future.value());
  }
}

final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService(ref)..attach();
  ref.onDispose(service.dispose);
  return service;
});
