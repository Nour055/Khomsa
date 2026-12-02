import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../models/governorate.dart';

class TunisiaGovernorateMap extends StatefulWidget {
  const TunisiaGovernorateMap({
    super.key,
    required this.governorates,
    required this.onTap,
  });

  final List<Governorate> governorates;
  final ValueChanged<Governorate> onTap;

  @override
  State<TunisiaGovernorateMap> createState() => _TunisiaGovernorateMapState();
}

class _TunisiaGovernorateMapState extends State<TunisiaGovernorateMap> {
  final TransformationController _transformationController =
      TransformationController();
  late Future<List<_MapRegion>> _regions;

  @override
  void initState() {
    super.initState();
    _regions = _loadRegions();
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _zoom(double factor, Size viewport) {
    final current = _transformationController.value;
    final scale = current.getMaxScaleOnAxis();
    final nextScale = (scale * factor).clamp(1.0, 4.0);
    final ratio = nextScale / scale;
    final translation = current.getTranslation();
    final x = viewport.width / 2 * (1 - ratio) + translation.x * ratio;
    final y = viewport.height / 2 * (1 - ratio) + translation.y * ratio;
    _transformationController.value = Matrix4.identity()
      ..translateByDouble(x, y, 0, 1)
      ..scaleByDouble(nextScale, nextScale, 1, 1);
  }

  void _resetZoom() {
    _transformationController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<_MapRegion>>(
      future: _regions,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 240,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError || snapshot.data == null) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text('La carte ne peut pas être chargée pour le moment.'),
          );
        }
        final regions = snapshot.data!;
        final width = math.min(350.0, MediaQuery.sizeOf(context).width - 48);
        return Center(
          child: Column(
            children: [
              Container(
                width: width,
                height: width * 1.85,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F0EF),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFD7E3DF)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    InteractiveViewer(
                      transformationController: _transformationController,
                      minScale: 1,
                      maxScale: 4,
                      boundaryMargin: const EdgeInsets.all(40),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapUp: (details) {
                          final region = _regionAt(
                            regions,
                            details.localPosition,
                            Size(width, width * 1.85),
                          );
                          if (region != null) widget.onTap(region.governorate);
                        },
                        child: CustomPaint(
                          painter: _TunisiaMapPainter(regions),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 10,
                      bottom: 10,
                      child: Column(
                        children: [
                          IconButton.filledTonal(
                            tooltip: 'Zoom avant',
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                _zoom(1.3, Size(width, width * 1.85)),
                            icon: const Icon(Icons.add_rounded),
                          ),
                          IconButton.filledTonal(
                            tooltip: 'Zoom arrière',
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                _zoom(1 / 1.3, Size(width, width * 1.85)),
                            icon: const Icon(Icons.remove_rounded),
                          ),
                          IconButton.filledTonal(
                            tooltip: 'Réinitialiser le zoom',
                            visualDensity: VisualDensity.compact,
                            onPressed: _resetZoom,
                            icon: const Icon(Icons.fit_screen_rounded),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pince avec deux doigts ou utilise les boutons pour zoomer.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.mutedInk, fontSize: 10),
              ),
              const SizedBox(height: 3),
              const Text(
                'Données cartographiques : OpenStreetMap · Map Tunisia (ODbL)',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.mutedInk, fontSize: 10),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<List<_MapRegion>> _loadRegions() async {
    final source = await rootBundle.loadString(
      'assets/maps/tunisia-governorates-medium.geojson',
    );
    final geoJson = jsonDecode(source) as Map<String, dynamic>;
    final governoratesBySlug = {
      for (final governorate in widget.governorates)
        governorate.slug: governorate,
    };
    final features = geoJson['features'] as List<dynamic>;
    return features.map((featureValue) {
      final feature = Map<String, dynamic>.from(featureValue as Map);
      final properties = Map<String, dynamic>.from(
        feature['properties'] as Map,
      );
      final geometry = Map<String, dynamic>.from(feature['geometry'] as Map);
      final name = properties['name_fr'] as String;
      final slug = _slug(name);
      final governorate = governoratesBySlug[slug];
      if (governorate == null) {
        throw FormatException('Gouvernorat absent du catalogue : $name');
      }
      final rawPolygons = geometry['type'] == 'Polygon'
          ? [geometry['coordinates']]
          : geometry['coordinates'] as List<dynamic>;
      final polygons = rawPolygons.map((polygonValue) {
        final rings = polygonValue as List<dynamic>;
        return rings.map((ringValue) {
          return (ringValue as List<dynamic>).map((pointValue) {
            final point = pointValue as List<dynamic>;
            return Offset(
              (point[0] as num).toDouble(),
              (point[1] as num).toDouble(),
            );
          }).toList();
        }).toList();
      }).toList();
      return _MapRegion(governorate: governorate, polygons: polygons);
    }).toList();
  }

  String _slug(String name) {
    final normalized = name
        .toLowerCase()
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('ë', 'e')
        .replaceAll('î', 'i')
        .replaceAll('ï', 'i')
        .replaceAll('ô', 'o')
        .replaceAll('û', 'u')
        .replaceAll('à', 'a')
        .replaceAll('â', 'a');
    final trimmed = normalized.startsWith('la ')
        ? normalized.substring(3)
        : normalized;
    return trimmed.replaceAll(' ', '-');
  }

  _MapRegion? _regionAt(List<_MapRegion> regions, Offset point, Size size) {
    final painter = _TunisiaMapPainter(regions);
    for (final region in regions.reversed) {
      if (painter.pathFor(region, size).contains(point)) return region;
    }
    return null;
  }
}

class _MapRegion {
  const _MapRegion({required this.governorate, required this.polygons});

  final Governorate governorate;
  final List<List<List<Offset>>> polygons;
}

class _TunisiaMapPainter extends CustomPainter {
  _TunisiaMapPainter(this.regions);

  final List<_MapRegion> regions;
  static const _latitudeScale = 0.83;
  static const _colors = [
    Color(0xFFE8D7BC),
    Color(0xFFDCE4D0),
    Color(0xFFE6C6B6),
    Color(0xFFD7E5E4),
    Color(0xFFE9E2D0),
  ];

  Path pathFor(_MapRegion region, Size size) {
    final path = Path()..fillType = PathFillType.evenOdd;
    for (final polygon in region.polygons) {
      for (final ring in polygon) {
        if (ring.isEmpty) continue;
        final first = _project(ring.first, size);
        path.moveTo(first.dx, first.dy);
        for (final coordinate in ring.skip(1)) {
          final point = _project(coordinate, size);
          path.lineTo(point.dx, point.dy);
        }
        path.close();
      }
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..strokeJoin = StrokeJoin.round;
    for (var index = 0; index < regions.length; index++) {
      final region = regions[index];
      final path = pathFor(region, size);
      canvas.drawPath(path, Paint()..color = _colors[index % _colors.length]);
      canvas.drawPath(path, borderPaint);
      _drawLabel(canvas, region, path, size);
    }
  }

  void _drawLabel(Canvas canvas, _MapRegion region, Path path, Size size) {
    final anchor = _labelPoint(region, path, size);
    if (anchor == null) return;
    final metroOffset = _capitalAreaOffset(region.governorate.name);
    final point = anchor + metroOffset;
    final isCapitalArea = metroOffset != Offset.zero;
    final painter = TextPainter(
      text: TextSpan(
        text: region.governorate.name,
        style: TextStyle(
          color: AppColors.ink,
          fontSize: isCapitalArea ? 7.5 : 8.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: size.width * (isCapitalArea ? 0.29 : 0.36));
    final rect = Rect.fromCenter(
      center: point,
      width: painter.width + 5,
      height: painter.height + 3,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()..color = const Color(0xE6FFFDF8),
    );
    painter.paint(canvas, rect.topLeft + const Offset(2.5, 1.5));
  }

  Offset _capitalAreaOffset(String name) => switch (name.toLowerCase()) {
    'tunis' => const Offset(-15, -14),
    'ariana' => const Offset(18, -14),
    'manouba' || 'la manouba' => const Offset(-22, 13),
    'ben arous' => const Offset(22, 13),
    _ => Offset.zero,
  };

  Offset? _labelPoint(_MapRegion region, Path path, Size size) {
    final exterior = region.polygons
        .where((polygon) => polygon.isNotEmpty)
        .map((polygon) => polygon.first)
        .fold<List<Offset>>(
          const [],
          (largest, ring) => ring.length > largest.length ? ring : largest,
        );
    if (exterior.isEmpty) return null;
    final projected = exterior.map((point) => _project(point, size)).toList();
    final minX = projected.map((point) => point.dx).reduce(math.min);
    final maxX = projected.map((point) => point.dx).reduce(math.max);
    final minY = projected.map((point) => point.dy).reduce(math.min);
    final maxY = projected.map((point) => point.dy).reduce(math.max);
    final bounds = Rect.fromLTRB(minX, minY, maxX, maxY);
    final center = bounds.center;
    if (path.contains(center)) return center;
    for (var row = 1; row < 8; row++) {
      for (var column = 1; column < 8; column++) {
        final candidate = Offset(
          bounds.left + bounds.width * column / 8,
          bounds.top + bounds.height * row / 8,
        );
        if (path.contains(candidate)) return candidate;
      }
    }
    return projected.first;
  }

  Offset _project(Offset coordinate, Size size) {
    const minLongitude = 7.5;
    const maxLongitude = 11.7;
    const minLatitude = 30.1;
    const maxLatitude = 37.6;
    final xRange = (maxLongitude - minLongitude) * _latitudeScale;
    final yRange = maxLatitude - minLatitude;
    final availableWidth = size.width - 28;
    final availableHeight = size.height - 28;
    final scale = math.min(availableWidth / xRange, availableHeight / yRange);
    final mapWidth = xRange * scale;
    final mapHeight = yRange * scale;
    final left = (size.width - mapWidth) / 2;
    final top = (size.height - mapHeight) / 2;
    return Offset(
      left + (coordinate.dx - minLongitude) * _latitudeScale * scale,
      top + (maxLatitude - coordinate.dy) * scale,
    );
  }

  @override
  bool shouldRepaint(covariant _TunisiaMapPainter oldDelegate) =>
      oldDelegate.regions != regions;
}
