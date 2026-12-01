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
```

Les dossiers de plateformes Android et iOS seront ajoutés lors de leur configuration.

## API

Voir [`backend/README.md`](backend/README.md) pour lancer l'API et configurer sa connexion MySQL. Les identifiants de la base restent dans les variables d'environnement et ne doivent pas être ajoutés au dépôt.
