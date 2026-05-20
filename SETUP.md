# SETUP

## 1. Pre-requis

- Flutter SDK >= 3.4
- Android Studio / Xcode pour l'emulateur
- Python 3 + scikit-learn (uniquement pour re-entrainer le modele)

## 2. Initialisation

Les dossiers natifs `android/` et `ios/` ne sont pas inclus pour garder le ZIP leger.

```bash
unzip waterwise.zip && cd waterwise
flutter create . --project-name waterwise --platforms=android,ios
flutter pub get
flutter run
```

## 3. (Optionnel) Re-entrainer le modele ML

```bash
pip install pandas scikit-learn numpy
python ml/train.py
# Reecrit assets/models/model.json
```

## 4. Activer Google Sign-In (optionnel)

Le bouton "Continuer avec Google" utilise le package officiel `google_sign_in`.

### Android
1. Generer le SHA-1 de votre keystore :
   ```
   ./gradlew signingReport
   ```
2. Creer un projet sur https://console.cloud.google.com -> API & Services -> Credentials.
3. Creer un **OAuth client ID** type Android, renseigner package `com.example.waterwise` et le SHA-1.
4. Telecharger `google-services.json` -> `android/app/`.
5. Dans `android/build.gradle` ajouter classpath `com.google.gms:google-services:4.4.2`, dans `android/app/build.gradle` appliquer le plugin `com.google.gms.google-services`.

### iOS
1. Creer un OAuth client iOS, recuperer le `REVERSED_CLIENT_ID`.
2. L'ajouter en URL Scheme dans `ios/Runner/Info.plist`.

Sans configuration, le bouton affiche un message d'erreur explicite. L'authentification email/mot de passe locale fonctionne immediatement.

## 5. Base de donnees locale

SQLite gere par `sqflite`. Le fichier `waterwise.db` est cree dans le dossier des documents de l'app au premier lancement. Tables :
- `users` (id, email, name, password_hash, provider, avatar)
- `households` (id, user_id, name, occupants)
- `consumption` (id, household_id, date, bathroom, kitchen, laundry, gardening, note)
- `session` (singleton pour la session active)
