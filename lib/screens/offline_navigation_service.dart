import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../screens/route_point.dart';

// ════════════════════════════════════════════════════════════════════════
// 📦 CACHED ROUTE MODEL — what gets saved locally for offline use
// ════════════════════════════════════════════════════════════════════════
class CachedRoute {
  final String startId;
  final String endId;
  final String startName;
  final String endName;
  final List<LatLng> polyline;
  final double distanceKm;
  final DateTime cachedAt;

  CachedRoute({
    required this.startId,
    required this.endId,
    required this.startName,
    required this.endName,
    required this.polyline,
    required this.distanceKm,
    required this.cachedAt,
  });

  String get storageKey => 'route_${startId}_to_$endId';

  Map<String, dynamic> toJson() => {
    'startId': startId,
    'endId': endId,
    'startName': startName,
    'endName': endName,
    'polyline': polyline.map((p) => [p.latitude, p.longitude]).toList(),
    'distanceKm': distanceKm,
    'cachedAt': cachedAt.toIso8601String(),
  };

  factory CachedRoute.fromJson(Map<String, dynamic> j) => CachedRoute(
    startId: j['startId'],
    endId: j['endId'],
    startName: j['startName'],
    endName: j['endName'],
    polyline: (j['polyline'] as List)
        .map((p) => LatLng(p[0] as double, p[1] as double))
        .toList(),
    distanceKm: j['distanceKm'],
    cachedAt: DateTime.parse(j['cachedAt']),
  );
}

// ════════════════════════════════════════════════════════════════════════
// 📊 DOWNLOAD PROGRESS MODEL
// ════════════════════════════════════════════════════════════════════════
class RouteDownloadProgress {
  final double percent;
  final String stage;
  final String message;
  final int? tilesComplete;
  final int? tilesTotal;
  final double? estimatedSizeMb;

  RouteDownloadProgress({
    required this.percent,
    required this.stage,
    required this.message,
    this.tilesComplete,
    this.tilesTotal,
    this.estimatedSizeMb,
  });
}

// ════════════════════════════════════════════════════════════════════════
// 🛰️ OFFLINE NAVIGATION SERVICE  ← SINGLETON
//
// FIX: Previously each screen created `new OfflineNavigationService()`,
// resetting `_backendInitialised` to false every time and causing a blank
// map after navigating away and back (FMTC was re-initialised on a store
// that was already open, leading to an error or silent failure).
//
// Solution: use a private constructor + static instance so the backend is
// initialised exactly once per app session.
// ════════════════════════════════════════════════════════════════════════
class OfflineNavigationService {
  // ── Singleton boilerplate ────────────────────────────────────────────
  static final OfflineNavigationService _instance =
  OfflineNavigationService._internal();

  factory OfflineNavigationService() => _instance;

  OfflineNavigationService._internal();
  // ─────────────────────────────────────────────────────────────────────

  static const String _tileStoreName = 'arizoOfflineRoutes';

  // ── FIX: switched from OSM raster to Esri World Imagery (satellite).
  // Esri's tile service is free for moderate use and requires no API key.
  // Both the download corridor and the live map use this same URL so
  // cached tiles render correctly offline.
  static const String _tileUrlTemplate =
      'https://server.arcgisonline.com/ArcGIS/rest/services/'
      'World_Imagery/MapServer/tile/{z}/{y}/{x}';

  static const String _osrmBaseUrl =
      'https://router.project-osrm.org/route/v1/driving';

  final _tileStore = FMTCStore(_tileStoreName);
  bool _backendInitialised = false;

  // ── Initialise the tile caching backend (idempotent — safe to call
  // multiple times; only does real work on the very first call) ─────────
  Future<void> initialise() async {
    if (_backendInitialised) return;
    if (kIsWeb) {
      throw UnsupportedError(
        'Offline map downloads aren\'t available when running on web. '
            'Run this app on an Android/iOS device or emulator, or as a '
            'desktop build, to use offline navigation.',
      );
    }
    await FMTCObjectBoxBackend().initialise();
    if (!(await _tileStore.manage.ready)) {
      await _tileStore.manage.create();
    }
    _backendInitialised = true;
  }

  // ── Check if a route is already cached locally ───────────────────────
  Future<CachedRoute?> getCachedRoute(String startId, String endId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'route_${startId}_to_$endId';
    final raw = prefs.getString(key);
    if (raw == null) return null;
    try {
      return CachedRoute.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  Future<List<CachedRoute>> getAllCachedRoutes() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith('route_'));
    final routes = <CachedRoute>[];
    for (final key in keys) {
      final raw = prefs.getString(key);
      if (raw != null) {
        try {
          routes.add(CachedRoute.fromJson(jsonDecode(raw)));
        } catch (_) {}
      }
    }
    return routes;
  }

  Future<void> deleteCachedRoute(String startId, String endId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('route_${startId}_to_$endId');
  }

  // ════════════════════════════════════════════════════════════════════════
  // 🌐 STEP 1 — Fetch the route polyline from OSRM
  // ════════════════════════════════════════════════════════════════════════
  Future<List<LatLng>> _fetchRoutePolyline(
      LatLng start, LatLng end) async {
    final url = '$_osrmBaseUrl/'
        '${start.longitude},${start.latitude};'
        '${end.longitude},${end.latitude}'
        '?overview=full&geometries=geojson';

    final response =
    await http.get(Uri.parse(url)).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Route fetch failed: HTTP ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    if (data['code'] != 'Ok' || (data['routes'] as List).isEmpty) {
      throw Exception('No route found between these points');
    }

    final coords = data['routes'][0]['geometry']['coordinates'] as List;
    return coords
        .map<LatLng>((c) => LatLng(c[1] as double, c[0] as double))
        .toList();
  }

  // ════════════════════════════════════════════════════════════════════════
  // 🗺️ STEP 2 — Download satellite tiles for the route corridor
  // ════════════════════════════════════════════════════════════════════════
  Stream<RouteDownloadProgress> downloadRouteForOffline(
      RoutePoint start,
      RoutePoint end, {
        int minZoom = 11,
        int maxZoom = 16,
      }) async* {
    await initialise();

    yield RouteDownloadProgress(
      percent: 0.0,
      stage: 'fetching_route',
      message: 'Fetching route from ${start.name} to ${end.name}...',
    );

    List<LatLng> polyline;
    try {
      polyline = await _fetchRoutePolyline(start.location, end.location);
    } catch (e) {
      yield RouteDownloadProgress(
        percent: 0,
        stage: 'error',
        message: 'Could not fetch route — check internet connection. ($e)',
      );
      return;
    }

    yield RouteDownloadProgress(
      percent: 0.1,
      stage: 'fetching_route',
      message:
      'Route found — ${polyline.length} points. Calculating distance...',
    );

    final distanceKm = _calculateDistanceKm(polyline);

    final cachedRoute = CachedRoute(
      startId: start.id,
      endId: end.id,
      startName: start.name,
      endName: end.name,
      polyline: polyline,
      distanceKm: distanceKm,
      cachedAt: DateTime.now(),
    );
    await _saveRouteLocally(cachedRoute);

    yield RouteDownloadProgress(
      percent: 0.15,
      stage: 'downloading_tiles',
      message: 'Route saved. Preparing offline satellite tiles...',
    );

    final bounds = _boundsFromPolyline(polyline, bufferDegrees: 0.02);
    final region = RectangleRegion(bounds);

    final downloadable = region.toDownloadable(
      minZoom: minZoom,
      maxZoom: maxZoom,
      options: TileLayer(urlTemplate: _tileUrlTemplate),
    );

    final tileCount = await _tileStore.download.check(downloadable);
    final estimatedMb = (tileCount * 25) / 1024; // satellite tiles ~25KB avg

    yield RouteDownloadProgress(
      percent: 0.2,
      stage: 'downloading_tiles',
      message:
      'Downloading ~$tileCount satellite tiles (~${estimatedMb.toStringAsFixed(0)} MB)...',
      tilesTotal: tileCount,
      estimatedSizeMb: estimatedMb,
    );

    final downloadStream =
    _tileStore.download.startForeground(region: downloadable);

    final completer = Completer<void>();
    late StreamSubscription sub;
    final progressController = StreamController<RouteDownloadProgress>();

    sub = downloadStream.listen(
          (progress) {
        final pct = 0.2 + (progress.percentageProgress / 100) * 0.8;
        progressController.add(RouteDownloadProgress(
          percent: pct.clamp(0.0, 1.0),
          stage: 'downloading_tiles',
          message:
          'Downloading tiles: ${progress.attemptedTiles}/${progress.maxTiles}',
          tilesComplete: progress.attemptedTiles,
          tilesTotal: progress.maxTiles,
        ));
      },
      onDone: () {
        progressController.add(RouteDownloadProgress(
          percent: 1.0,
          stage: 'complete',
          message:
          '✅ ${start.name} → ${end.name} ready for offline navigation!',
          estimatedSizeMb: estimatedMb,
        ));
        progressController.close();
        completer.complete();
      },
      onError: (e) {
        progressController.add(RouteDownloadProgress(
          percent: 0,
          stage: 'error',
          message: 'Tile download failed: $e',
        ));
        progressController.close();
        completer.complete();
      },
    );

    yield* progressController.stream;
    await completer.future;
    await sub.cancel();
  }

  Future<void> _saveRouteLocally(CachedRoute route) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(route.storageKey, jsonEncode(route.toJson()));
  }

  // ── Geometry helpers ───────────────────────────────────────────────────
  LatLngBounds _boundsFromPolyline(List<LatLng> points,
      {double bufferDegrees = 0.02}) {
    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final p in points) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    return LatLngBounds(
      LatLng(minLat - bufferDegrees, minLng - bufferDegrees),
      LatLng(maxLat + bufferDegrees, maxLng + bufferDegrees),
    );
  }

  double _calculateDistanceKm(List<LatLng> points) {
    const Distance distance = Distance();
    double total = 0;
    for (int i = 0; i < points.length - 1; i++) {
      total += distance.as(LengthUnit.Kilometer, points[i], points[i + 1]);
    }
    return total;
  }

  // ── Tile provider for FlutterMap — satellite, works online + offline ──
  TileProvider getTileProvider() {
    return _tileStore.getTileProvider();
  }

  // ── Storage management ────────────────────────────────────────────────
  Future<double> getTotalCacheSizeMb() async {
    final stats = await _tileStore.stats.all;
    return stats.size / 1024;
  }

  Future<void> clearAllCache() async {
    await _tileStore.manage.reset();
    final prefs = await SharedPreferences.getInstance();
    final keys =
    prefs.getKeys().where((k) => k.startsWith('route_')).toList();
    for (final k in keys) {
      await prefs.remove(k);
    }
  }
}