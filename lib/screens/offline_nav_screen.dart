import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'offline_navigation_service.dart';

class OfflineNavigationScreen extends StatefulWidget {
  final CachedRoute cachedRoute;
  const OfflineNavigationScreen({super.key, required this.cachedRoute});

  @override
  State<OfflineNavigationScreen> createState() =>
      _OfflineNavigationScreenState();
}

class _OfflineNavigationScreenState extends State<OfflineNavigationScreen> {
  // FIX: calling the factory constructor returns the singleton — no new
  // instance is created, so _backendInitialised is never reset.
  final _service = OfflineNavigationService();
  final _mapController = MapController();

  StreamSubscription<Position>? _positionSub;
  LatLng? _currentPosition;
  double _currentHeading = 0;
  double _distanceRemainingKm = 0;
  double _distanceTraveledKm = 0;

  bool _isOffRoute = false;
  static const double _routeToleranceMeters = 50;

  bool _isFollowingUser = true;

  bool _mapReady = false;
  String? _initError;

  @override
  void initState() {
    super.initState();
    _distanceRemainingKm = widget.cachedRoute.distanceKm;
    _initService();
  }

  Future<void> _initService() async {
    try {
      await _service.initialise();
      if (!mounted) return;
      setState(() => _mapReady = true);
      _startLocationTracking();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initError = e.toString();
        _mapReady = false;
      });
    }
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    super.dispose();
  }

  void _startLocationTracking() {
    _positionSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen((position) {
      final newPos = LatLng(position.latitude, position.longitude);

      setState(() {
        _currentPosition = newPos;
        _currentHeading = position.heading;
        _isOffRoute = _checkOffRoute(newPos);
        _updateProgress(newPos);
      });

      if (_isFollowingUser) {
        _mapController.move(newPos, _mapController.camera.zoom);
      }
    });
  }

  bool _checkOffRoute(LatLng position) {
    final Distance distance = Distance();
    double minDist = double.infinity;

    for (final point in widget.cachedRoute.polyline) {
      final d = distance.as(LengthUnit.Meter, position, point);
      if (d < minDist) minDist = d;
    }

    return minDist > _routeToleranceMeters;
  }

  void _updateProgress(LatLng position) {
    final Distance distance = Distance();
    final polyline = widget.cachedRoute.polyline;

    int nearestIndex = 0;
    double minDist = double.infinity;
    for (int i = 0; i < polyline.length; i++) {
      final d = distance.as(LengthUnit.Meter, position, polyline[i]);
      if (d < minDist) {
        minDist = d;
        nearestIndex = i;
      }
    }

    double traveled = 0;
    for (int i = 0; i < nearestIndex; i++) {
      traveled +=
          distance.as(LengthUnit.Kilometer, polyline[i], polyline[i + 1]);
    }

    _distanceTraveledKm = traveled;
    _distanceRemainingKm =
        (widget.cachedRoute.distanceKm - traveled).clamp(0, double.infinity);
  }

  void _recenterMap() {
    setState(() => _isFollowingUser = true);
    if (_currentPosition != null) {
      _mapController.move(_currentPosition!, 16);
    }
  }

  Widget _buildLoadingState() {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Color(0xFF00E5CC)),
            ),
            const SizedBox(height: 16),
            Text(
              'Preparing offline satellite map…',
              style: GoogleFonts.inter(
                  fontSize: 14, color: const Color(0xFF6B7494)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: Color(0xFFFF3B30), size: 48),
              const SizedBox(height: 16),
              Text(
                'Could not load offline map',
                style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                _initError ?? 'Unknown error',
                style: GoogleFonts.inter(
                    fontSize: 12, color: const Color(0xFF6B7494)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF12121F),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF1E1E35)),
                  ),
                  child: Text('Go back',
                      style: GoogleFonts.inter(
                          fontSize: 14, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_initError != null) return _buildErrorState();
    if (!_mapReady) return _buildLoadingState();

    final route = widget.cachedRoute;
    final startPoint = route.polyline.first;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: Stack(
        children: [
          // ── Satellite Map ─────────────────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentPosition ?? startPoint,
              initialZoom: 14,
              onPositionChanged: (pos, hasGesture) {
                if (hasGesture) setState(() => _isFollowingUser = false);
              },
            ),
            children: [
              // FIX: Esri World Imagery satellite tiles.
              // The FMTC store serves the cached satellite tiles offline;
              // when online it fetches and caches them automatically.
              TileLayer(
                urlTemplate:
                'https://server.arcgisonline.com/ArcGIS/rest/services/'
                    'World_Imagery/MapServer/tile/{z}/{y}/{x}',
                userAgentPackageName: 'com.example.arizo',
                tileProvider: _service.getTileProvider(),
              ),

              // Route polyline — use a brighter colour so it shows over
              // dark satellite imagery
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: route.polyline,
                    strokeWidth: 5,
                    color: _isOffRoute
                        ? const Color(0xFFFF9F0A)
                        : const Color(0xFF00E5CC),
                    borderColor: Colors.black26,
                    borderStrokeWidth: 2,
                  ),
                ],
              ),

              // Start / End markers + live position
              MarkerLayer(
                markers: [
                  Marker(
                    point: route.polyline.first,
                    width: 32,
                    height: 32,
                    child: const Icon(Icons.trip_origin_rounded,
                        color: Color(0xFF30D158), size: 28),
                  ),
                  Marker(
                    point: route.polyline.last,
                    width: 36,
                    height: 36,
                    child: const Icon(Icons.location_on_rounded,
                        color: Color(0xFFFF3B30), size: 32),
                  ),
                  if (_currentPosition != null)
                    Marker(
                      point: _currentPosition!,
                      width: 36,
                      height: 36,
                      child: Transform.rotate(
                        angle: (_currentHeading * 3.14159) / 180,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF0A84FF),
                            border:
                            Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0A84FF)
                                    .withOpacity(0.5),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.navigation_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),

          // ── Top info bar ──────────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFF12121F),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                                color: const Color(0xFF1E1E35)),
                          ),
                          child: const Icon(Icons.arrow_back_ios_rounded,
                              color: Colors.white70, size: 18),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF12121F),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: const Color(0xFF1E1E35)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.satellite_alt_rounded,
                                  color: Color(0xFF00E5CC), size: 16),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${route.startName} → ${route.endName}',
                                  style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_isOffRoute) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF9F0A).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color:
                            const Color(0xFFFF9F0A).withOpacity(0.4)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded,
                              color: Color(0xFFFF9F0A), size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'GPS drift detected — common on mountain roads',
                              style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: const Color(0xFFFF9F0A)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // ── Recenter button ───────────────────────────────────────────
          Positioned(
            right: 16,
            bottom: 180,
            child: GestureDetector(
              onTap: _recenterMap,
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFF12121F),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF1E1E35)),
                ),
                child: Icon(
                  Icons.my_location_rounded,
                  color: _isFollowingUser
                      ? const Color(0xFF0A84FF)
                      : const Color(0xFF4A5070),
                  size: 20,
                ),
              ),
            ),
          ),

          // ── Bottom progress panel ─────────────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF12121F),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF1E1E35)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _ProgressStat(
                            label: 'REMAINING',
                            value:
                            '${_distanceRemainingKm.toStringAsFixed(1)} km',
                            color: const Color(0xFF00E5CC),
                          ),
                        ),
                        Container(
                            width: 1,
                            height: 32,
                            color: const Color(0xFF1E1E35)),
                        Expanded(
                          child: _ProgressStat(
                            label: 'TRAVELED',
                            value:
                            '${_distanceTraveledKm.toStringAsFixed(1)} km',
                            color: const Color(0xFF30D158),
                          ),
                        ),
                        Container(
                            width: 1,
                            height: 32,
                            color: const Color(0xFF1E1E35)),
                        Expanded(
                          child: _ProgressStat(
                            label: 'TOTAL',
                            value:
                            '${widget.cachedRoute.distanceKm.toStringAsFixed(1)} km',
                            color: const Color(0xFF6B7494),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: widget.cachedRoute.distanceKm > 0
                            ? (_distanceTraveledKm /
                            widget.cachedRoute.distanceKm)
                            .clamp(0.0, 1.0)
                            : 0,
                        minHeight: 6,
                        backgroundColor: const Color(0xFF1E1E35),
                        color: const Color(0xFF00E5CC),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.satellite_alt_rounded,
                            color: Color(0xFF4A5070), size: 12),
                        const SizedBox(width: 6),
                        Text(
                          'Satellite view — fully offline',
                          style: GoogleFonts.inter(
                              fontSize: 10,
                              color: const Color(0xFF4A5070)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ProgressStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: color)),
        const SizedBox(height: 2),
        Text(label,
            style: GoogleFonts.inter(
                fontSize: 9,
                color: const Color(0xFF4A5070),
                letterSpacing: 0.8)),
      ],
    );
  }
}