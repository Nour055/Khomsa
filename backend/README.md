# API Khomsa

API Spring Boot en Java 17, Maven, MySQL et Flyway pour l'application mobile Khomsa.

## Démarrage local

1. Créer une base MySQL `khomsa_db`.
2. Définir `DB_URL`, `DB_USERNAME` et `DB_PASSWORD` dans l'environnement.
3. Depuis ce dossier, lancer `mvn spring-boot:run`.

Au démarrage, Flyway applique les migrations V1 à V6 : catalogue et gouvernorats, contenus de démonstration, profils/paniers/favoris/commandes, offres d'étude, sessions persistantes et rôles Visiteur/Artisan.

Variables principales :

- `DB_URL` : URL JDBC MySQL.
- `DB_USERNAME` et `DB_PASSWORD` : compte MySQL de l'API.
- `PORT` : port HTTP fourni par Railway.

Ne pas placer les identifiants Railway dans Flutter ou dans un fichier commité. Le fichier `.env.example` est un modèle sans secret.

## Routes

Routes publiques :

- `GET /api/health`
- `GET /api/categories`
- `GET /api/governorates` et `GET /api/governorates/{id}`
- `GET /api/products` : recherche, filtres et tri
- `GET /api/products/{id}`
- `POST /api/auth/register` : `fullName`, `email`, `password`, `phone` facultatif, `role` (`VISITEUR` par défaut ou `ARTISAN`), `artisanLocation` facultatif
- `POST /api/auth/login` : `email`, `password`

Routes compte — envoyer `Authorization: Bearer <token>` :

- `GET /api/auth/me`, `PATCH /api/auth/me` : profil
- `POST /api/auth/logout`
- Routes visiteur : `GET /api/cart`, `POST /api/cart/items`, `PATCH /api/cart/items/{productId}`
- `DELETE /api/cart/items/{productId}`, `DELETE /api/cart`
- `GET /api/favorites`, `POST /api/favorites`, `DELETE /api/favorites/{productId}`
- `POST /api/orders` : crée une commande de démonstration à partir du panier
- `GET /api/orders` : historique du compte
- Routes artisan : `GET /api/artisan/products`, `POST /api/artisan/products` (création d’un article lié à son profil)
- `GET /api/artisan/orders` : détails des lignes de commande qui contiennent ses articles, client et statut

Les paramètres de recherche du catalogue sont `q`, `governorateId`, `categoryId`, `minPrice`, `maxPrice`, `available`, `sort`, `page` et `size`. Les tris possibles sont `newest`, `popular`, `price_asc` et `price_desc`.

Les mots de passe sont hachés avec BCrypt. Les jetons de session aléatoires sont stockés sous forme de SHA-256 et expirent après 30 jours. L’API refuse les routes de panier, favoris et commandes aux artisans, et réserve les routes de publication et de consultation des commandes aux artisans.

## Données de démonstration

Les fiches ajoutées s'appuient sur des objets, pratiques artisanales ou traditions culinaires documentés. Les prix et les stocks sont simulés pour les scénarios universitaires. Elles ne représentent pas l'inventaire d'un artisan et ne déclenchent ni paiement ni livraison. Les images sont attribuées selon leur licence ; le détail affiche la source culturelle et le crédit photo.

## Déploiement Railway

Dans le service backend, définir les variables de connexion à partir des variables Railway du service MySQL :

```text
DB_URL=jdbc:mysql://${{MySQL.MYSQLHOST}}:${{MySQL.MYSQLPORT}}/${{MySQL.MYSQLDATABASE}}?serverTimezone=UTC
DB_USERNAME=${{MySQL.MYSQLUSER}}
DB_PASSWORD=${{MySQL.MYSQLPASSWORD}}
```

Remplacer `MySQL` par le nom exact du service de base s'il diffère. Lors du déploiement du backend, Flyway ajoute les nouvelles migrations sans recréer les migrations déjà appliquées.
