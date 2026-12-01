import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../providers/khomsa_store_scope.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onExplore;
  final VoidCallback onOpenCart;

  const HomeScreen({
    super.key,
    required this.onExplore,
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
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                sliver: SliverList.list(
                  children: [
                    _buildHeader(context, store.articleCount),
                    const SizedBox(height: 20),
                    _buildCover(context),
                    const SizedBox(height: 32),
                    _buildManifesto(context),
                    const SizedBox(height: 30),
                    _buildChapters(context),
                    const SizedBox(height: 28),
                    _buildInvitation(context),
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
            width: 48,
            height: 48,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 11),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'KHOMSA',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 18,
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

  Widget _buildCover(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: SizedBox(
        height: 430,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF123B4A), Color(0xFF28616A)],
                ),
              ),
            ),
            const Positioned.fill(child: CustomPaint(painter: _TilePattern())),
            Positioned(
              right: -10,
              top: 56,
              child: Icon(
                Icons.front_hand_rounded,
                size: 190,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(25, 27, 25, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: const Text(
                      'TUNISIE · GESTES · MÉMOIRE',
                      style: TextStyle(
                        color: Color(0xFFF0D5B2),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'Un héritage\nqui se touche.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      height: 1.07,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 13),
                  const Text(
                    'Des gestes patients, des matières vivantes, des histoires transmises de main en main.',
                    style: TextStyle(
                      color: Color(0xFFE8EFEC),
                      height: 1.45,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.tonalIcon(
                    onPressed: onExplore,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: const Text('Ouvrir le carnet'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFF4E9D8),
                      foregroundColor: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManifesto(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'L’ESPRIT KHOMSA',
          style: TextStyle(
            color: AppColors.terracotta,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.6,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Chaque création\ngarde une empreinte.',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.ink,
            fontWeight: FontWeight.w800,
            height: 1.12,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Khomsa met en lumière celles et ceux qui font vivre les savoir-faire, et les histoires que leurs mains continuent d’écrire.',
          style: TextStyle(color: AppColors.mutedInk, height: 1.55),
        ),
      ],
    );
  }

  Widget _buildChapters(BuildContext context) {
    const chapters = [
      _Chapter(
        number: '01',
        title: 'Le geste',
        detail: 'Le temps et la précision d’une main qui connaît son métier.',
        icon: Icons.back_hand_outlined,
        color: Color(0xFFE8D7C2),
      ),
      _Chapter(
        number: '02',
        title: 'La matière',
        detail:
            'La terre, le fil et les couleurs deviennent une œuvre singulière.',
        icon: Icons.grain_rounded,
        color: Color(0xFFDCE4D3),
      ),
      _Chapter(
        number: '03',
        title: 'La mémoire',
        detail: 'Un savoir-faire transmis, réinventé et prêt à voyager.',
        icon: Icons.auto_stories_outlined,
        color: Color(0xFFD7E6E8),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Un voyage en trois temps',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 14),
        for (final chapter in chapters) ...[
          _ChapterCard(chapter: chapter),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildInvitation(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE9E5D8),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Icon(Icons.explore_outlined, color: AppColors.olive, size: 28),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Prêt à commencer votre voyage ?',
              style: TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton.filledTonal(
            tooltip: 'Découvrir',
            onPressed: onExplore,
            icon: const Icon(Icons.arrow_forward_rounded),
          ),
        ],
      ),
    );
  }
}

class _Chapter {
  final String number;
  final String title;
  final String detail;
  final IconData icon;
  final Color color;

  const _Chapter({
    required this.number,
    required this.title,
    required this.detail,
    required this.icon,
    required this.color,
  });
}

class _ChapterCard extends StatelessWidget {
  final _Chapter chapter;

  const _ChapterCard({required this.chapter});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: chapter.color,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(chapter.icon, color: AppColors.ink),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${chapter.number} · ${chapter.title}',
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  chapter.detail,
                  style: const TextStyle(
                    color: AppColors.mutedInk,
                    height: 1.35,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TilePattern extends CustomPainter {
  const _TilePattern();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const gap = 42.0;
    for (double x = 16; x < size.width + gap; x += gap) {
      for (double y = 16; y < size.height + gap; y += gap) {
        final diamond = Path()
          ..moveTo(x, y - 8)
          ..lineTo(x + 8, y)
          ..lineTo(x, y + 8)
          ..lineTo(x - 8, y)
          ..close();
        canvas.drawPath(diamond, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TilePattern oldDelegate) => false;
}
