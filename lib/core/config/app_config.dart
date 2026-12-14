import 'package:flutter/foundation.dart';

/// Resolves the API base URL: runtime override > --dart-define > debug default.
abstract final class AppConfig {
  static const String _define = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static String get defineValue => _define;

  static String debugDefaultForPlatform(TargetPlatform platform) {
    return switch (platform) {
      TargetPlatform.android => 'http://10.0.2.2:8000',
      _ => 'http://127.0.0.1:8000',
    };
  }

  static String resolve({
    String? define,
    String? override,
    TargetPlatform? platform,
  }) {
    final o = (override ?? '').trim();
    if (o.isNotEmpty) return _strip(o);
    final d = (define ?? _define).trim();
    if (d.isNotEmpty) return _strip(d);
    return debugDefaultForPlatform(platform ?? defaultTargetPlatform);
  }

  static String _strip(String url) =>
      url.endsWith('/') ? url.substring(0, url.length - 1) : url;
}
