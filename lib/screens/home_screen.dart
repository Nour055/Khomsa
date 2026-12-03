import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../providers/khomsa_store_scope.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onExplore;
  final VoidCallback onShop;
  final VoidCallback onOpenCart;

  const HomeScreen({
    super.key,
    required this.onExplore,
    required this.onShop,
    required this.onOpenCart,
  });

  @override
  Widget build(BuildContext context) {
    final store = KhomsaStoreScope.of(context);
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
                sliver: SliverList.list(
                  children: [
                    _buildHeader(context, store.articleCount),
                    const SizedBox(height: 22),
                    _buildHero(context),
                    const SizedBox(height: 18),
                    _buildShortcuts(context),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int articleCount) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset(
            'logo application.jpeg',
            width: 62,
            height: 62,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'KHOMSA',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'Carnet de patrimoine vivant',
                style: TextStyle(color: AppColors.mutedInk, fontSize: 12),
              ),
            ],
          ),
        ),
        Badge(
          isLabelVisible: articleCount > 0,
          label: Text(articleCount > 99 ? '99+' : '$articleCount'),
          child: IconButton.filledTonal(
            tooltip: 'Ouvrir mon panier',
            onPressed: onOpenCart,
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildHero(BuildContext context) {
    final height = MediaQuery.sizeOf(context).width < 390 ? 330.0 : 350.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/governorates/tunis.jpeg',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: [0, 0.43, 0.72, 1],
                  colors: [
                    Color(0xFFF8EFE4),
                    Color(0xFFF8EFE4),
                    Color(0xDDF8EFE4),
                    Color(0x22F8EFE4),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 18, 20),
              child: SizedBox(
                width: MediaQuery.sizeOf(context).width * 0.63,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.asset(
                        'logo application.jpeg',
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'L’artisanat\ntunisien chez vous',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontSize: 27,
                            height: 1.06,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                          ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Des créations authentiques de toutes les régions de Tunisie.',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 14,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShortcuts(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _HomeShortcutCard(
            title: 'Explorer',
            subtitle: 'Par région',
            description: 'Découvrez les produits artisanaux des 24 régions.',
            onTap: onExplore,
            decoration: const _TunisiaSilhouette(),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(child: _ReferenceBoutiqueCard(onTap: onShop)),
      ],
    );
  }
}

class _HomeShortcutCard extends StatelessWidget {
  const _HomeShortcutCard({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.onTap,
    required this.decoration,
  });

  final String title;
  final String subtitle;
  final String description;
  final VoidCallback onTap;
  final Widget decoration;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFDF0E0),
      borderRadius: BorderRadius.circular(25),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(25),
        child: Container(
          height: 218,
          padding: const EdgeInsets.fromLTRB(15, 17, 13, 14),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: AppColors.line),
            boxShadow: const [
              BoxShadow(
                color: Color(0x120E3542),
                blurRadius: 14,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(right: -8, bottom: -8, child: decoration),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: 116,
                    child: Text(
                      description,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Material(
                    color: const Color(0xFF07545B),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onTap,
                      child: const SizedBox(
                        width: 42,
                        height: 42,
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 23,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReferenceBoutiqueCard extends StatefulWidget {
  const _ReferenceBoutiqueCard({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_ReferenceBoutiqueCard> createState() => _ReferenceBoutiqueCardState();
}

class _ReferenceBoutiqueCardState extends State<_ReferenceBoutiqueCard> {
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;
  ui.Image? _referenceImage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_imageStream != null) return;
    _imageStream = AssetImage(
      'assets/images/home/reference_home.jpeg',
    ).resolve(createLocalImageConfiguration(context));
    _imageListener = ImageStreamListener((frame, _) {
      if (mounted) setState(() => _referenceImage = frame.image);
    });
    _imageStream!.addListener(_imageListener!);
  }

  @override
  void dispose() {
    final stream = _imageStream;
    final listener = _imageListener;
    if (stream != null && listener != null) stream.removeListener(listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 218,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Semantics(
          button: true,
          label: 'Boutique. Tous les produits. Ouvrir la boutique.',
          child: Material(
            color: const Color(0xFFFDF0E0),
            child: InkWell(
              onTap: widget.onTap,
              child: CustomPaint(
                painter: _ReferenceBoutiquePainter(_referenceImage),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReferenceBoutiquePainter extends CustomPainter {
  const _ReferenceBoutiquePainter(this.image);

  final ui.Image? image;
  static const _sourceCard = Rect.fromLTWH(462, 1004, 392, 490);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFDF0E0),
    );
    final referenceImage = image;
    if (referenceImage == null) return;
    canvas.drawImageRect(
      referenceImage,
      _sourceCard,
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.high,
    );
  }

  @override
  bool shouldRepaint(covariant _ReferenceBoutiquePainter oldDelegate) =>
      oldDelegate.image != image;
}

class _TunisiaSilhouette extends StatefulWidget {
  const _TunisiaSilhouette();

  @override
  State<_TunisiaSilhouette> createState() => _TunisiaSilhouetteState();
}

class _TunisiaSilhouetteState extends State<_TunisiaSilhouette> {
  late final Future<_CountryOutline> _outline = _loadOutline();

  Future<_CountryOutline> _loadOutline() async {
    final source = await rootBundle.loadString(
      'assets/maps/tunisia-governorates-medium.geojson',
    );
    final geoJson = jsonDecode(source) as Map<String, dynamic>;
    final polygons = <List<Offset>>[];
    for (final rawFeature in geoJson['features'] as List<dynamic>) {
      final feature = Map<String, dynamic>.from(rawFeature as Map);
      final geometry = Map<String, dynamic>.from(feature['geometry'] as Map);
      final coordinates = geometry['coordinates'] as List<dynamic>;
      final regionPolygons = geometry['type'] == 'Polygon'
          ? [coordinates]
          : coordinates;
      for (final rawPolygon in regionPolygons) {
        final rings = rawPolygon as List<dynamic>;
        if (rings.isEmpty) continue;
        final exterior = rings.first as List<dynamic>;
        polygons.add(
          exterior.map((rawPoint) {
            final point = rawPoint as List<dynamic>;
            return Offset(
              (point[0] as num).toDouble(),
              (point[1] as num).toDouble(),
            );
          }).toList(),
        );
      }
    }
    final points = polygons.expand((polygon) => polygon);
    final allPoints = points.toList();
    return _CountryOutline(
      polygons: polygons,
      minLongitude: allPoints.map((point) => point.dx).reduce(math.min),
      maxLongitude: allPoints.map((point) => point.dx).reduce(math.max),
      minLatitude: allPoints.map((point) => point.dy).reduce(math.min),
      maxLatitude: allPoints.map((point) => point.dy).reduce(math.max),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 93,
      height: 166,
      child: FutureBuilder<_CountryOutline>(
        future: _outline,
        builder: (context, snapshot) {
          final outline = snapshot.data;
          if (outline == null) return const SizedBox.expand();
          return CustomPaint(painter: _TunisiaFlagPainter(outline));
        },
      ),
    );
  }
}

class _CountryOutline {
  const _CountryOutline({
    required this.polygons,
    required this.minLongitude,
    required this.maxLongitude,
    required this.minLatitude,
    required this.maxLatitude,
  });

  final List<List<Offset>> polygons;
  final double minLongitude;
  final double maxLongitude;
  final double minLatitude;
  final double maxLatitude;
}

class _TunisiaFlagPainter extends CustomPainter {
  const _TunisiaFlagPainter(this.outline);

  final _CountryOutline outline;

  @override
  void paint(Canvas canvas, Size size) {
    final country = Path()..fillType = PathFillType.nonZero;
    for (final polygon in outline.polygons) {
      final points = polygon.map((point) => _project(point, size)).toList();
      country.addPolygon(points, true);
    }
    const red = Color(0xFFE9272E);
    canvas.drawPath(country, Paint()..color = red);

    final emblemCenter = _project(const Offset(9.5, 34.1), size);
    final radius = math.min(size.width * 0.145, size.height * 0.078);
    canvas.drawCircle(emblemCenter, radius, Paint()..color = Colors.white);
    canvas.drawCircle(
      emblemCenter.translate(-radius * 0.16, 0),
      radius * 0.66,
      Paint()..color = red,
    );
    canvas.drawCircle(
      emblemCenter.translate(radius * 0.22, -radius * 0.05),
      radius * 0.56,
      Paint()..color = Colors.white,
    );
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * math.pi / 5;
      final starRadius = i.isEven ? radius * 0.31 : radius * 0.15;
      final point = Offset(
        emblemCenter.dx + radius * 0.48 + math.cos(angle) * starRadius,
        emblemCenter.dy + math.sin(angle) * starRadius,
      );
      if (i == 0) {
        star.moveTo(point.dx, point.dy);
      } else {
        star.lineTo(point.dx, point.dy);
      }
    }
    star.close();
    canvas.drawPath(star, Paint()..color = red);
  }

  Offset _project(Offset coordinate, Size size) {
    const latitudeScale = 0.83;
    final xRange =
        (outline.maxLongitude - outline.minLongitude) * latitudeScale;
    final yRange = outline.maxLatitude - outline.minLatitude;
    final scale = math.min(
      (size.width - 12) / xRange,
      (size.height - 12) / yRange,
    );
    final mapWidth = xRange * scale;
    final mapHeight = yRange * scale;
    final left = (size.width - mapWidth) / 2;
    final top = (size.height - mapHeight) / 2;
    return Offset(
      left + (coordinate.dx - outline.minLongitude) * latitudeScale * scale,
      top + (outline.maxLatitude - coordinate.dy) * scale,
    );
  }

  @override
  bool shouldRepaint(covariant _TunisiaFlagPainter oldDelegate) =>
      oldDelegate.outline != outline;
}
