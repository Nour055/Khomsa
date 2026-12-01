# Khomsa API

API Spring Boot pour Khomsa. Elle utilise Java 17, Maven, Spring Data JPA, Flyway et MySQL. Les contenus destinés aux utilisateurs sont rédigés en français ; les noms techniques des routes et des champs JSON restent en anglais pour suivre les conventions d'API.

## Démarrage local

1. Créer une base MySQL nommée `khomsa_db`.
2. Définir `DB_USERNAME` et `DB_PASSWORD` si les valeurs locales par défaut ne conviennent pas.
3. Depuis ce dossier, lancer `mvn spring-boot:run`.

Flyway applique les migrations dans l'ordre au premier démarrage. Elles créent les tables, ajoutent les 24 gouvernorats et les catégories en français, puis préparent artisans, comptes, paniers, favoris et commandes. Les fiches culturelles incomplètes et les deux produits exemples sont explicitement signalés comme données de démonstration. Les produits exemples ne sont pas disponibles à la vente.

## Variables de connexion

- `DB_URL` : URL JDBC MySQL (par défaut, MySQL local sur le port 3306).
- `DB_USERNAME` : utilisateur MySQL.
- `DB_PASSWORD` : mot de passe MySQL.
- `PORT` : port HTTP (Railway fournit cette variable au déploiement).

Ne jamais placer les identifiants Railway dans l'application Flutter ni les committer dans le dépôt.

## Routes disponibles

- `GET /api/health` : vérifie que l'API répond.
- `GET /api/categories` : liste les catégories.
- `GET /api/governorates` : liste les gouvernorats enregistrés.
- `GET /api/governorates/{id}` : détail d'un gouvernorat.
- `GET /api/products` : catalogue paginé avec filtres facultatifs `q`, `governorateId`, `categoryId`, `minPrice`, `maxPrice`, `available`, `sort`, `page` et `size`.

Valeurs de `sort` : `newest`, `popular`, `price_asc`, `price_desc`.

Exemple : `/api/products?q=poterie&governorateId=1&available=true&sort=price_asc&page=0&size=20`. La réponse contient la liste `products` et les métadonnées de pagination.

Cette première version expose les routes de lecture du catalogue. Le schéma prépare les comptes, le panier, les favoris et les commandes ; leurs routes et leur logique seront développées dans les étapes dédiées.

## Connexion à Railway

Dans le même projet Railway, créez un service **MySQL** et un service pour ce backend à partir du dossier `backend`. Dans les variables du service backend, définissez :

```text
DB_URL=jdbc:mysql://${{MySQL.MYSQLHOST}}:${{MySQL.MYSQLPORT}}/${{MySQL.MYSQLDATABASE}}?serverTimezone=UTC
DB_USERNAME=${{MySQL.MYSQLUSER}}
DB_PASSWORD=${{MySQL.MYSQLPASSWORD}}
```

Remplacez `MySQL` dans les références par le nom exact du service de base si vous l'avez nommé autrement. Les variables de connexion restent dans Railway ; ne les mettez ni dans Flutter, ni dans un fichier versionné. La migration s'exécute au démarrage du backend. Railway documente [le service MySQL](https://docs.railway.com/databases/mysql) et [les références entre variables de services](https://docs.railway.com/variables/reference).
