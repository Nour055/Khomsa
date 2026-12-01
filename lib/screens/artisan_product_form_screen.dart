import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/governorate.dart';
import '../providers/khomsa_store_scope.dart';
import '../services/api_service.dart';

class ArtisanProductFormScreen extends StatefulWidget {
  const ArtisanProductFormScreen({super.key});

  @override
  State<ArtisanProductFormScreen> createState() =>
      _ArtisanProductFormScreenState();
}

class _ArtisanProductFormScreenState extends State<ArtisanProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _api = ApiService();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _stock = TextEditingController(text: '1');
  final _imageUrl = TextEditingController();
  final _imageCredit = TextEditingController();
  final _story = TextEditingController();
  final _storySource = TextEditingController();
  late Future<List<Category>> _categories;
  late Future<List<Governorate>> _governorates;
  int? _categoryId;
  int? _governorateId;
  bool _available = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _categories = _api.getCategories();
    _governorates = _api.getGovernorates();
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    _stock.dispose();
    _imageUrl.dispose();
    _imageCredit.dispose();
    _story.dispose();
    _storySource.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final token = KhomsaStoreScope.of(context).accessToken;
    if (token == null || _categoryId == null || _governorateId == null) return;
    setState(() => _saving = true);
    try {
      await _api.addArtisanProduct(token, {
        'name': _name.text.trim(),
        'description': _description.text.trim(),
        'price': double.parse(_price.text.trim().replaceAll(',', '.')),
        'stock': int.parse(_stock.text.trim()),
        'imageUrl': _imageUrl.text.trim().isEmpty
            ? null
            : _imageUrl.text.trim(),
        'imageCredit': _imageCredit.text.trim().isEmpty
            ? null
            : _imageCredit.text.trim(),
        'culturalStory': _story.text.trim().isEmpty ? null : _story.text.trim(),
        'culturalSourceUrl': _storySource.text.trim().isEmpty
            ? null
            : _storySource.text.trim(),
        'available': _available,
        'governorateId': _governorateId,
        'categoryId': _categoryId,
      });
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un article')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: FutureBuilder<List<Category>>(
            future: _categories,
            builder: (context, categoriesSnapshot) =>
                FutureBuilder<List<Governorate>>(
                  future: _governorates,
                  builder: (context, governoratesSnapshot) {
                    if (categoriesSnapshot.connectionState ==
                            ConnectionState.waiting ||
                        governoratesSnapshot.connectionState ==
                            ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (categoriesSnapshot.hasError ||
                        governoratesSnapshot.hasError) {
                      return const Center(
                        child: Text(
                          'Impossible de charger les catégories et régions.',
                        ),
                      );
                    }
                    final categories = categoriesSnapshot.data ?? [];
                    final governorates = governoratesSnapshot.data ?? [];
                    return Form(
                      key: _formKey,
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          TextFormField(
                            controller: _name,
                            decoration: const InputDecoration(
                              labelText: 'Nom de l’article',
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Indique le nom de l’article.'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _description,
                            minLines: 2,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              labelText: 'Description',
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Ajoute une courte description.'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _price,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: const InputDecoration(
                                    labelText: 'Prix (TND)',
                                  ),
                                  validator: (value) {
                                    final price = double.tryParse(
                                      (value ?? '').replaceAll(',', '.'),
                                    );
                                    return price == null || price <= 0
                                        ? 'Prix invalide.'
                                        : null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _stock,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Stock',
                                  ),
                                  validator: (value) {
                                    final stock = int.tryParse(value ?? '');
                                    return stock == null || stock < 0
                                        ? 'Stock invalide.'
                                        : null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int>(
                            initialValue: _categoryId,
                            decoration: const InputDecoration(
                              labelText: 'Catégorie',
                            ),
                            items: categories
                                .map(
                                  (category) => DropdownMenuItem(
                                    value: category.id,
                                    child: Text(category.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _categoryId = value),
                            validator: (value) =>
                                value == null ? 'Choisis une catégorie.' : null,
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int>(
                            initialValue: _governorateId,
                            decoration: const InputDecoration(
                              labelText: 'Gouvernorat d’origine',
                            ),
                            items: governorates
                                .map(
                                  (governorate) => DropdownMenuItem(
                                    value: governorate.id,
                                    child: Text(governorate.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _governorateId = value),
                            validator: (value) => value == null
                                ? 'Choisis un gouvernorat.'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _imageUrl,
                            decoration: const InputDecoration(
                              labelText: 'Lien de l’image (facultatif)',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _imageCredit,
                            decoration: const InputDecoration(
                              labelText: 'Crédit de l’image (facultatif)',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _story,
                            minLines: 2,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              labelText:
                                  'Histoire ou savoir-faire culturel (facultatif)',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _storySource,
                            decoration: const InputDecoration(
                              labelText: 'Source culturelle (facultatif)',
                            ),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _available,
                            title: const Text(
                              'Publier et rendre l’article disponible',
                            ),
                            onChanged: (value) =>
                                setState(() => _available = value),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _saving ? null : _save,
                            icon: _saving
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.publish_rounded),
                            label: const Text('Enregistrer l’article'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
          ),
        ),
      ),
    );
  }
}
