import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'route_point.dart';
import 'offline_navigation_service.dart';
import 'offline_nav_screen.dart';

class OfflineRouteDownloadScreen extends StatefulWidget {
  const OfflineRouteDownloadScreen({super.key});

  @override
  State<OfflineRouteDownloadScreen> createState() =>
      _OfflineRouteDownloadScreenState();
}

class _OfflineRouteDownloadScreenState
    extends State<OfflineRouteDownloadScreen> {
  final _service = OfflineNavigationService();

  RoutePoint? _selectedStart;
  RoutePoint? _selectedEnd;

  bool _isDownloading = false;
  RouteDownloadProgress? _progress;
  List<CachedRoute> _savedRoutes = [];

  @override
  void initState() {
    super.initState();
    // Pre-fill with the recommended demo route
    _selectedStart = kDemoStart;
    _selectedEnd = kDemoEnd;
    _loadSavedRoutes();
  }

  Future<void> _loadSavedRoutes() async {
    final routes = await _service.getAllCachedRoutes();
    setState(() => _savedRoutes = routes);
  }

  Future<void> _startDownload() async {
    if (_selectedStart == null || _selectedEnd == null) return;
    if (_selectedStart!.id == _selectedEnd!.id) {
      _showError('Start and destination cannot be the same place');
      return;
    }

    setState(() {
      _isDownloading = true;
      _progress = null;
    });

    final stream = _service.downloadRouteForOffline(
      _selectedStart!,
      _selectedEnd!,
    );

    stream.listen(
          (progress) {
        setState(() => _progress = progress);
        if (progress.stage == 'complete') {
          setState(() => _isDownloading = false);
          _loadSavedRoutes();
        } else if (progress.stage == 'error') {
          setState(() => _isDownloading = false);
          _showError(progress.message);
        }
      },
      onError: (e) {
        setState(() => _isDownloading = false);
        _showError('Download failed: $e');
      },
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF12121F),
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFFF3B30)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message,
                  style: GoogleFonts.inter(color: Colors.white, fontSize: 13)),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _openNavigation(CachedRoute route) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OfflineNavigationScreen(cachedRoute: route),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildRouteSelector(),
              const SizedBox(height: 20),
              if (_isDownloading || _progress != null) _buildProgressCard(),
              if (!_isDownloading) _buildDownloadButton(),
              const SizedBox(height: 28),
              if (_savedRoutes.isNotEmpty) _buildSavedRoutesList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: const Color(0xFF00E5CC).withOpacity(0.1),
            border: Border.all(color: const Color(0xFF00E5CC).withOpacity(0.3)),
          ),
          child: const Icon(Icons.terrain_rounded,
              color: Color(0xFF00E5CC), size: 28),
        ),
        const SizedBox(height: 14),
        Text(
          'Offline Mountain Navigation',
          style: GoogleFonts.inter(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Download routes for zero-network zones — hairpin bends, forests, hill stations',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: const Color(0xFF6B7494),
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildRouteSelector() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF12121F),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF1E1E35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SELECT ROUTE',
              style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF3A3A55),
                  letterSpacing: 1.2)),
          const SizedBox(height: 14),

          _buildDropdown(
            label: 'Starting Point',
            icon: Icons.my_location_rounded,
            iconColor: const Color(0xFF00E5CC),
            value: _selectedStart,
            onChanged: (v) => setState(() => _selectedStart = v),
          ),
          const SizedBox(height: 12),

          Center(
            child: Icon(Icons.arrow_downward_rounded,
                color: const Color(0xFF2A2A45), size: 20),
          ),
          const SizedBox(height: 12),

          _buildDropdown(
            label: 'Destination',
            icon: Icons.location_on_rounded,
            iconColor: const Color(0xFFFF3B30),
            value: _selectedEnd,
            onChanged: (v) => setState(() => _selectedEnd = v),
          ),

          if (_selectedStart != null && _selectedEnd != null) ...[
            const SizedBox(height: 16),
            _buildTerrainBadge(),
          ],
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required Color iconColor,
    required RoutePoint? value,
    required ValueChanged<RoutePoint?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6B7494))),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0F),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF1E1E35)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<RoutePoint>(
              value: value,
              isExpanded: true,
              dropdownColor: const Color(0xFF12121F),
              icon: Icon(Icons.expand_more_rounded,
                  color: const Color(0xFF4A5070)),
              items: kPresetLocations.map((point) {
                return DropdownMenuItem(
                  value: point,
                  child: Row(
                    children: [
                      Icon(icon, color: iconColor, size: 16),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(point.name,
                                style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
        if (value != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(value.subtitle,
                style: GoogleFonts.inter(
                    fontSize: 11, color: const Color(0xFF4A5070))),
          ),
      ],
    );
  }

  Widget _buildTerrainBadge() {
    final terrain = _selectedEnd?.terrain ?? 'mountain';
    final isRecommended =
        _selectedStart?.id == kDemoStart.id && _selectedEnd?.id == kDemoEnd.id;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isRecommended
            ? const Color(0xFF30D158).withOpacity(0.1)
            : const Color(0xFFFF9F0A).withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isRecommended
              ? const Color(0xFF30D158).withOpacity(0.3)
              : const Color(0xFFFF9F0A).withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isRecommended ? Icons.star_rounded : Icons.terrain_rounded,
            color: isRecommended
                ? const Color(0xFF30D158)
                : const Color(0xFFFF9F0A),
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isRecommended
                  ? 'Recommended demo route — 36 hairpin bends, ~36km, ~150-300MB'
                  : 'Terrain: ${terrain[0].toUpperCase()}${terrain.substring(1)} — estimate shown after route fetch',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: isRecommended
                    ? const Color(0xFF30D158)
                    : const Color(0xFFFF9F0A),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard() {
    final p = _progress;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF12121F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF00E5CC).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (p?.stage != 'complete' && p?.stage != 'error')
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Color(0xFF00E5CC)),
                )
              else
                Icon(
                  p?.stage == 'complete'
                      ? Icons.check_circle_rounded
                      : Icons.error_rounded,
                  color: p?.stage == 'complete'
                      ? const Color(0xFF30D158)
                      : const Color(0xFFFF3B30),
                  size: 18,
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  p?.message ?? 'Starting...',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: p?.percent ?? 0,
              minHeight: 6,
              backgroundColor: const Color(0xFF1E1E35),
              color: const Color(0xFF00E5CC),
            ),
          ),
          if (p?.estimatedSizeMb != null) ...[
            const SizedBox(height: 8),
            Text(
              'Estimated size: ${p!.estimatedSizeMb!.toStringAsFixed(0)} MB',
              style: GoogleFonts.inter(
                  fontSize: 11, color: const Color(0xFF4A5070)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDownloadButton() {
    final canDownload = _selectedStart != null && _selectedEnd != null;
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: canDownload ? _startDownload : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00E5CC),
          disabledBackgroundColor: const Color(0xFF1E1E35),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.download_rounded,
                color: canDownload ? Colors.black : const Color(0xFF4A5070),
                size: 20),
            const SizedBox(width: 8),
            Text(
              'Download for Offline Use',
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: canDownload ? Colors.black : const Color(0xFF4A5070),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedRoutesList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('DOWNLOADED ROUTES',
            style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF3A3A55),
                letterSpacing: 1.2)),
        const SizedBox(height: 12),
        ..._savedRoutes.map((route) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          child: GestureDetector(
            onTap: () => _openNavigation(route),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF12121F),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF1E1E35)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF30D158).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.map_rounded,
                        color: Color(0xFF30D158), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${route.startName} → ${route.endName}',
                          style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white),
                        ),
                        Text(
                          '${route.distanceKm.toStringAsFixed(1)} km · Ready offline',
                          style: GoogleFonts.inter(
                              fontSize: 11,
                              color: const Color(0xFF4A5070)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: Color(0xFF4A5070)),
                ],
              ),
            ),
          ),
        )),
      ],
    );
  }
}