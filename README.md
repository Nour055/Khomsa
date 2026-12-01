# Khomsa

Khomsa est une application mobile de découverte de l'artisanat et du patrimoine tunisien, accompagnée d'une API Spring Boot et MySQL.

## Dossiers

- `lib/` : application Flutter, avec des contenus actuellement marqués comme démonstrations.
- `backend/` : API Spring Boot/Maven et migrations MySQL Flyway.
- `logo application.jpeg` : logo officiel utilisé par l'application.

Les supports de cours ne sont pas inclus dans ce dépôt.

## Application Flutter

Le projet utilise la langue française et le logo à la racine du dépôt. Dépendances Flutter locales :

```powershell
flutter pub get
flutter run
```

L'application utilise `https://khomsa-production.up.railway.app` pour charger le catalogue. Pour changer cette adresse au lancement, utilise `--dart-define=KHOMSA_API_URL=https://ton-api.example`.

Les projets Android et iOS sont fournis. Android demande Android Studio avec le SDK et un émulateur ou un téléphone branché. Pour iOS, l'ouverture et la compilation se font sur macOS avec Xcode.

Pour lancer l'application avec une autre adresse d'API :

```powershell
flutter run --dart-define=KHOMSA_API_URL=https://ton-api.example
```

Les écrans d'accueil, d'exploration et de boutique lisent les gouvernorats, catégories et produits depuis l'API. Le catalogue accepte la recherche, les filtres par catégorie, gouvernorat, prix et disponibilité, le tri et la pagination.
Le panier et les favoris sont conservés localement sur l’appareil. La validation d’une commande en ligne attend encore les routes d’écriture correspondantes côté API.

Pour contrôler le code et les scénarios :

```powershell
flutter analyze
flutter test
```

## API

Voir [`backend/README.md`](backend/README.md) pour lancer l'API et configurer sa connexion MySQL. Les identifiants de la base restent dans les variables d'environnement et ne doivent pas être ajoutés au dépôt.
