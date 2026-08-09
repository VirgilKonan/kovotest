# Test Technique - Application Auth & Profil Flutter

Cette application Flutter consomme une API REST sécurisée par JWT pour gérer le cycle d'authentification et l'édition de profil.

## 🚀 Fonctionnalités
- **Inscription (`POST /api/register`)** : Création de compte avec `name`, `email`, `password`.
- **Connexion (`POST /api/login`)** : Authentification et récupération du token JWT.
- **Stockage Sécurisé JWT** : Utilisation de `flutter_secure_storage` (Keystore iOS/Android).
- **Profil (`GET /api/profile`)** : Consultation des données utilisateur.
- **Modification (`PUT /api/profile`)** : Mise à jour du nom, email et mot de passe.
- **Déconnexion** : Suppression locale du token JWT.

## 🛠 Configuration
1. Cloner le projet.
2. Exécuter `flutter pub get`.
3. Modifier la variable `baseUrl` dans `lib/auth_service.dart` pour pointer vers votre API backend.

## 📱 Générer l'APK
```bash
flutter build apk --release