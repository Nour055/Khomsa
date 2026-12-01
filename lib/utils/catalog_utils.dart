import '../models/product.dart';

// Garde seulement les produits de la catégorie demandée
List<Product> byCategory(List<Product> products, String category) {
  List<Product> resultat = [];
  for (final p in products) {
    if (p.category == category) {
      resultat.add(p);
    }
  }
  return resultat;
}

// Additionne les prix, puis divise par le nombre de produits
double averagePrice(List<Product> products) {
  if (products.isEmpty) return 0;
  double total = 0;
  for (final p in products) {
    total += p.price;
  }
  return total / products.length;
}

// Le produit le moins cher, ou null si la liste est vide
Product? cheapest(List<Product> products) {
  if (products.isEmpty) return null;
  Product min = products[0];
  for (final p in products) {
    if (p.price < min.price) min = p;
  }
  return min;
}

// Les catégories sans doublon
List<String> categories(List<Product> products) {
  List<String> resultat = [];
  for (final p in products) {
    if (!resultat.contains(p.category)) {
      resultat.add(p.category);
    }
  }
  return resultat;
}