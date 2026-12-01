import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:khomsa_mobile/models/product.dart';
import 'package:khomsa_mobile/services/khomsa_store.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  const product = Product(
    id: 7,
    title: 'Vase de Nabeul',
    description: 'Pièce artisanale',
    category: 'Poterie et céramique',
    origin: 'Nabeul',
    culturalStory: 'Savoir-faire local',
    price: 12.5,
    stock: 3,
    isDemo: false,
    available: true,
    governorateId: 16,
    categoryId: 1,
  );

  test('ajoute les articles et calcule le total', () async {
    final store = KhomsaStore();
    await store.load();

    expect(store.addToCart(product), AddToCartResult.added);
    expect(store.addToCart(product), AddToCartResult.added);
    expect(store.articleCount, 2);
    expect(store.cartTotal, 25.0);

    await store.flush();
  });

  test('ne dépasse pas le stock et permet de retirer un article', () async {
    final store = KhomsaStore();
    await store.load();

    store.addToCart(product);
    store.addToCart(product);
    store.addToCart(product);
    expect(store.addToCart(product), AddToCartResult.quantityLimit);

    expect(store.changeQuantity(product.id, 2), isTrue);
    expect(store.changeQuantity(product.id, 4), isFalse);
    store.removeFromCart(product.id);
    expect(store.articleCount, 0);

    store.addToCart(product);
    store.clearCart();
    expect(store.articleCount, 0);

    await store.flush();
  });

  test('refuse un produit indisponible ou de démonstration', () async {
    final store = KhomsaStore();
    await store.load();
    const demoProduct = Product(
      id: 9,
      title: 'Exemple',
      description: 'Démo',
      category: 'Poterie',
      price: 4,
      stock: 2,
      isDemo: true,
      available: true,
    );

    expect(store.addToCart(demoProduct), AddToCartResult.unavailable);
    expect(store.articleCount, 0);
  });

  test('conserve panier et favoris après rechargement', () async {
    final firstStore = KhomsaStore();
    await firstStore.load();
    firstStore.addToCart(product);
    firstStore.toggleFavorite(product);
    await firstStore.flush();

    final nextStore = KhomsaStore();
    await nextStore.load();

    expect(nextStore.articleCount, 1);
    expect(nextStore.cartItems.single.product.title, product.title);
    expect(nextStore.isFavorite(product.id), isTrue);
    expect(nextStore.toggleFavorite(product), isFalse);
    expect(nextStore.isFavorite(product.id), isFalse);
    await nextStore.flush();
  });
}
