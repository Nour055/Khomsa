import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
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
        Expanded(
          child: _HomeShortcutCard(
            title: 'Boutique',
            subtitle: 'Tous les produits',
            description: 'Parcourez nos créations artisanales.',
            onTap: onShop,
            decoration: _ShopArtwork(
              imageUrl:
                  '${apiBaseUrl.replaceAll(RegExp(r'/+$'), '')}/images/products/nabeul/vaisselle-en-ceramique-coloree.jpeg',
            ),
          ),
        ),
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

class _ShopArtwork extends StatelessWidget {
  const _ShopArtwork({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 128,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          alignment: Alignment.center,
          errorBuilder: (context, error, stackTrace) => const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFDF0E0), Color(0xFFF1E3D1)],
              ),
            ),
            child: Center(
              child: Icon(
                Icons.soup_kitchen_outlined,
                color: AppColors.terracotta,
                size: 42,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TunisiaSilhouette extends StatelessWidget {
  const _TunisiaSilhouette();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 93,
      height: 166,
      child: CustomPaint(painter: _TunisiaSilhouettePainter()),
    );
  }
}

class _TunisiaSilhouettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100;
    canvas.save();
    canvas.scale(scale, size.height / 180);

    final country = Path()
      ..moveTo(45, 5)
      ..lineTo(60, 10)
      ..lineTo(71, 22)
      ..lineTo(85, 27)
      ..lineTo(79, 43)
      ..lineTo(87, 53)
      ..lineTo(79, 66)
      ..lineTo(76, 83)
      ..lineTo(68, 96)
      ..lineTo(71, 112)
      ..lineTo(63, 127)
      ..lineTo(60, 143)
      ..lineTo(51, 159)
      ..lineTo(43, 175)
      ..lineTo(34, 161)
      ..lineTo(31, 145)
      ..lineTo(23, 131)
      ..lineTo(21, 114)
      ..lineTo(14, 101)
      ..lineTo(20, 86)
      ..lineTo(17, 71)
      ..lineTo(24, 59)
      ..lineTo(18, 48)
      ..lineTo(28, 36)
      ..lineTo(30, 23)
      ..lineTo(39, 16)
      ..close();

    canvas.drawPath(country, Paint()..color = const Color(0xFFE9272E));

    const emblemCenter = Offset(49, 89);
    const red = Color(0xFFE9272E);
    canvas.drawCircle(emblemCenter, 17, Paint()..color = Colors.white);
    canvas.drawCircle(const Offset(46, 89), 10, Paint()..color = red);
    canvas.drawCircle(const Offset(52, 89), 8, Paint()..color = Colors.white);
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * math.pi / 5;
      final radius = i.isEven ? 5.0 : 2.3;
      final point = Offset(
        58 + math.cos(angle) * radius,
        89 + math.sin(angle) * radius,
      );
      if (i == 0) {
        star.moveTo(point.dx, point.dy);
      } else {
        star.lineTo(point.dx, point.dy);
      }
    }
    star.close();
    canvas.drawPath(star, Paint()..color = red);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TunisiaSilhouettePainter oldDelegate) => false;
}
