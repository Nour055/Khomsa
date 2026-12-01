import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/governorate.dart';
import '../services/api_service.dart';
import '../widgets/api_state_message.dart';
import '../widgets/tunisia_governorate_map.dart';

class ExploreScreen extends StatefulWidget {
  final ValueChanged<Governorate> onGovernorateTap;

  const ExploreScreen({super.key, required this.onGovernorateTap});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _api = ApiService();
  final _searchController = TextEditingController();
  late Future<List<Governorate>> _governorates;

  @override
  void initState() {
    super.initState();
    _loadGovernorates();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadGovernorates() {
    _governorates = _api.getGovernorates();
  }

  void _retry() {
    setState(_loadGovernorates);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const Text(
                      'EXPLORE TUNISIA',
                      style: TextStyle(
                        color: AppColors.terracotta,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Les régions de Tunisie',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Parcours les gouvernorats et découvre les savoir-faire qui leur sont associés.',
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Rechercher un gouvernorat…',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildGovernorates(),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGovernorates() {
    return FutureBuilder<List<Governorate>>(
      future: _governorates,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ApiStateMessage(
            message: snapshot.error.toString(),
            onRetry: _retry,
          );
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final query = _searchController.text.trim().toLowerCase();
        final results = snapshot.data!
            .where((item) => item.name.toLowerCase().contains(query))
            .toList();
        if (results.isEmpty) {
          return Column(
            children: [
              TunisiaGovernorateMap(
                governorates: snapshot.data!,
                onTap: widget.onGovernorateTap,
              ),
              const SizedBox(height: 18),
              const ApiStateMessage(
                message: 'Aucun gouvernorat ne correspond à ta recherche.',
              ),
            ],
          );
        }
        return Column(
          children: [
            TunisiaGovernorateMap(
              governorates: snapshot.data!,
              onTap: widget.onGovernorateTap,
            ),
            const SizedBox(height: 20),
            ...results.map(_governorateCard),
          ],
        );
      },
    );
  }

  Widget _governorateCard(Governorate governorate) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => widget.onGovernorateTap(governorate),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9E5D8),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.location_city_outlined,
                    color: AppColors.olive,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        governorate.name,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (governorate.isDemo) ...[
                        const SizedBox(height: 4),
                        const Text(
                          'Fiche de démonstration à compléter',
                          style: TextStyle(
                            color: AppColors.mutedInk,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
