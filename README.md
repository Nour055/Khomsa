# Khomsa

Application Flutter en français pour découvrir l'artisanat et le patrimoine tunisien, avec une API Spring Boot et une base MySQL.

## Projet

- `lib/` : application Flutter et ses écrans.
- `backend/` : API Spring Boot/Maven et migrations Flyway.
- `android/`, `ios/` : projets mobiles.
- `logo application.jpeg` : logo officiel.

## Lancer l'application Flutter

```powershell
flutter pub get
flutter run
```

L'adresse de l'API est `https://khomsa-production.up.railway.app`. Pour utiliser une autre adresse :

```powershell
flutter run --dart-define=KHOMSA_API_URL=https://ton-api.example
```

Les écrans Accueil, Explorer et Boutique lisent le catalogue en ligne. Les filtres couvrent la recherche, la catégorie, le gouvernorat, le prix, la disponibilité et le tri.

L’écran Explorer affiche aussi une carte interactive des 24 gouvernorats. Les limites locales proviennent de Map Tunisia / OpenStreetMap ; l’attribution et la licence sont indiquées sous la carte et dans `assets/maps/README.md`.

Les articles du catalogue de démonstration présentent des savoir-faire et des traditions documentés. Les prix et quantités sont fictifs pour permettre de tester le panier, les favoris, l'inscription, la connexion et le parcours de commande. Il n'y a pas de livraison ni de paiement réels.

Une fois connecté, le panier et les favoris sont synchronisés avec l'API et MySQL. Le profil et l'historique des commandes sont également enregistrés dans la base distante.

Deux rôles sont disponibles à l'inscription :

- **Visiteur** : parcourt le catalogue, gère son panier et ses favoris, puis passe une commande transmise aux artisans concernés.
- **Artisan** : publie ses articles, consulte les commandes liées à ses créations et confirme leur disponibilité. Quand tous les artisans concernés confirment leurs articles, la commande passe automatiquement en livraison.

À la réception, le visiteur peut confirmer que sa commande est arrivée. Une commande encore en attente peut être annulée depuis son historique.

Les comptes existants sont considérés comme visiteurs par la migration V6.

## Vérifier Flutter

```powershell
flutter analyze
flutter test
```

## API

Voir [`backend/README.md`](backend/README.md) pour les routes, les migrations MySQL et les variables Railway. Ne jamais ajouter les secrets de base de données au dépôt ou à l'application mobile.
