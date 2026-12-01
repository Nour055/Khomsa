import '../models/product.dart';

final List<Product> products = [
  const Product(
    id: 1,
    title: 'Vase décoratif de Sejnane',
    description: 'Exemple de pièce inspirée du savoir-faire potier de Sejnane.',
    category: 'Poterie',
    origin: 'Sejnane · Bizerte',
    culturalStory: 'À Sejnane, les femmes façonnent des objets en terre cuite sans tour de potier. Ce savoir-faire transmis dans les familles est inscrit au patrimoine culturel immatériel de l’UNESCO depuis 2018.',
    price: 45.00,
    stock: 4,
  ),
  const Product(
    id: 2,
    title: 'Carreau décoratif de Nabeul',
    description: 'Fiche exemple autour des carreaux de céramique décorés.',
    category: 'Céramique',
    origin: 'Nabeul · Cap Bon',
    culturalStory: 'Les ateliers de potiers de Nabeul sont réputés pour leurs jarres et leurs carreaux de céramique décorés. Cette fiche de démonstration sera enrichie avec un artisan partenaire.',
    price: 20.00,
    stock: 3,
  ),
];
