import 'package:latlong2/latlong.dart';

// ════════════════════════════════════════════════════════════════════════
// 🏔️ ROUTE POINT MODEL
// ════════════════════════════════════════════════════════════════════════
class RoutePoint {
  final String id;
  final String name;
  final String subtitle;
  final LatLng location;
  final String terrain; // 'mountain' | 'forest' | 'city'

  const RoutePoint({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.location,
    required this.terrain,
  });
}

// ════════════════════════════════════════════════════════════════════════
// 📍 PRESET LOCATIONS — Mountain / Forest / Zero-Network Zones
// Coordinates verified against real-world data
// ════════════════════════════════════════════════════════════════════════
const List<RoutePoint> kPresetLocations = [
  RoutePoint(
    id: 'mettupalayam',
    name: 'Mettupalayam',
    subtitle: 'Foothills — Nilgiri District, Tamil Nadu',
    location: LatLng(11.2992, 76.9376),
    terrain: 'mountain',
  ),
  RoutePoint(
    id: 'ooty',
    name: 'Ooty (Udhagamandalam)',
    subtitle: 'Hill Station — 36 hairpin bends via Ghat Road',
    location: LatLng(11.4064, 76.6950),
    terrain: 'mountain',
  ),
  RoutePoint(
    id: 'coonoor',
    name: 'Coonoor',
    subtitle: 'Hill Station — Nilgiri Ghat Road',
    location: LatLng(11.3530, 76.7950),
    terrain: 'mountain',
  ),
  RoutePoint(
    id: 'kotagiri',
    name: 'Kotagiri',
    subtitle: 'Hill Station — Nilgiri Range',
    location: LatLng(11.4236, 76.8658),
    terrain: 'mountain',
  ),
  RoutePoint(
    id: 'anamalai',
    name: 'Anamalai Tiger Reserve',
    subtitle: 'Forest Reserve — Pollachi, Tamil Nadu',
    location: LatLng(10.3833, 76.9333),
    terrain: 'forest',
  ),
  RoutePoint(
    id: 'topslip',
    name: 'Top Slip',
    subtitle: 'Forest Range — Anamalai Reserve Entry',
    location: LatLng(10.5167, 76.8500),
    terrain: 'forest',
  ),
  RoutePoint(
    id: 'valparai',
    name: 'Valparai',
    subtitle: 'Hill Station — 40 hairpin bends via Aliyar Ghat',
    location: LatLng(10.3267, 76.9558),
    terrain: 'mountain',
  ),
  RoutePoint(
    id: 'munnar',
    name: 'Munnar',
    subtitle: 'Hill Station — Western Ghats, Kerala border',
    location: LatLng(10.0889, 77.0595),
    terrain: 'mountain',
  ),
  RoutePoint(
    id: 'kodaikanal',
    name: 'Kodaikanal',
    subtitle: 'Hill Station — Ghat Road via Vattakanal',
    location: LatLng(10.2381, 77.4892),
    terrain: 'mountain',
  ),
  RoutePoint(
    id: 'cit_chennai',
    name: 'CIT Chennai',
    subtitle: 'Chennai Institute of Technology',
    location: LatLng(12.8496, 80.1534),
    terrain: 'city',
  ),
];

// ════════════════════════════════════════════════════════════════════════
// 🥇 DEMO-RECOMMENDED ROUTE — Best for hackathon presentation
// Mettupalayam → Ooty: 36 hairpin bends, ~36km, dense forest, real
// "zero network" zones. Small enough to fully cache (~150-300MB).
// ════════════════════════════════════════════════════════════════════════
const RoutePoint kDemoStart = RoutePoint(
  id: 'mettupalayam',
  name: 'Mettupalayam',
  subtitle: 'Foothills — Nilgiri District, Tamil Nadu',
  location: LatLng(11.2992, 76.9376),
  terrain: 'mountain',
);

const RoutePoint kDemoEnd = RoutePoint(
  id: 'ooty',
  name: 'Ooty (Udhagamandalam)',
  subtitle: 'Hill Station — 36 hairpin bends via Ghat Road',
  location: LatLng(11.4064, 76.6950),
  terrain: 'mountain',
);