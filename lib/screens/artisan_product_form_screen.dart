import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/category.dart';
import '../models/governorate.dart';
import '../models/product.dart';
import '../providers/khomsa_store_scope.dart';
import '../services/api_service.dart';
import '../widgets/product_image.dart';

class ArtisanProductFormScreen extends StatefulWidget {
  const ArtisanProductFormScreen({super.key, this.product});

  final Product? product;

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
  final _imagePicker = ImagePicker();
  late Future<List<Category>> _categories;
  late Future<List<Governorate>> _governorates;
  int? _categoryId;
  int? _governorateId;
  XFile? _selectedImage;
  bool _available = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    if (product != null) {
      _name.text = product.title;
      _description.text = product.description;
      _price.text = product.price.toStringAsFixed(2);
      _stock.text = product.stock.toString();
      _available = product.available;
      _categoryId = product.categoryId;
      _governorateId = product.governorateId;
    }
    _categories = _api.getCategories();
    _governorates = _api.getGovernorates();
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImage == null && widget.product?.thumbnail == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choisis une photo de l’article.')),
      );
      return;
    }
    final token = KhomsaStoreScope.of(context).accessToken;
    if (token == null) return;
    if (widget.product == null &&
        (_categoryId == null || _governorateId == null)) {
      return;
    }
    setState(() => _saving = true);
    try {
      String imageUrl = widget.product?.thumbnail ?? '';
      if (_selectedImage != null) {
        final imageBytes = await _selectedImage!.readAsBytes();
        if (imageBytes.length > 800000) {
          throw Exception(
            'La photo est trop volumineuse. Choisis une image plus légère.',
          );
        }
        final mimeType = _selectedImage!.path.toLowerCase().endsWith('.png')
            ? 'image/png'
            : 'image/jpeg';
        imageUrl = 'data:$mimeType;base64,${base64Encode(imageBytes)}';
      }
      final payload = {
        'name': _name.text.trim(),
        'price': double.parse(_price.text.trim().replaceAll(',', '.')),
        'stock': int.parse(_stock.text.trim()),
        'imageUrl': imageUrl,
      };
      final existingProduct = widget.product;
      if (existingProduct != null) {
        await _api.updateArtisanProduct(token, existingProduct.id, payload);
      } else {
        await _api.addArtisanProduct(token, {
          ...payload,
          'description': _description.text.trim(),
          'available': _available,
          'governorateId': _governorateId,
          'categoryId': _categoryId,
        });
      }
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
      appBar: AppBar(
        title: Text(widget.product == null ? 'Ajouter un article' : 'Modifier l’article'),
      ),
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
                          if (widget.product == null) ...[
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
                          ],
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
                          if (widget.product == null) DropdownButtonFormField<int>(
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
                          if (widget.product == null) Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: _saving ? null : _addCategory,
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text('Ajouter une catégorie'),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                foregroundColor: const Color(0xFF245D6D),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (widget.product == null) DropdownButtonFormField<int>(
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
                          _buildImagePicker(),
                          if (widget.product == null) SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _available,
                            title: const Text(
                              'Rendre l’article disponible',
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
                                : const Icon(Icons.save_outlined),
                            label: Text(widget.product == null
                                ? 'Enregistrer l’article'
                                : 'Enregistrer les modifications'),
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

  Future<void> _addCategory() async {
    final token = KhomsaStoreScope.of(context).accessToken;
    if (token == null) return;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nouvelle catégorie'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 100,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Nom de la catégorie'),
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              Navigator.of(dialogContext).pop(value.trim());
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.of(dialogContext).pop(controller.text.trim());
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
    if (name == null || !mounted) return;
    try {
      final category = await _api.addArtisanCategory(token, name);
      if (!mounted) return;
      setState(() {
        _categoryId = category.id;
        _categories = _api.getCategories();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Catégorie « ${category.name} » ajoutée.')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _chooseImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 78,
        maxWidth: 1200,
      );
      if (image != null && mounted) setState(() => _selectedImage = image);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible d’ouvrir la galerie photo.'),
          ),
        );
      }
    }
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutlinedButton.icon(
          onPressed: _saving ? null : _chooseImage,
          icon: const Icon(Icons.add_a_photo_outlined),
          label: Text(
            _selectedImage == null ? 'Ajouter une photo' : 'Changer la photo',
          ),
        ),
        if (_selectedImage != null) ...[
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(
              File(_selectedImage!.path),
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ] else if (widget.product?.thumbnail != null) ...[
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 180,
              width: double.infinity,
              child: ProductImage(product: widget.product!),
            ),
          ),
        ],
      ],
    );
  }
}
