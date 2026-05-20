# WaterWise

Application Flutter : suivi de la consommation d'eau, prediction et detection de fuites par Machine Learning. **Stockage 100% local** (SQLite via `sqflite`), authentification email/mot de passe + Google Sign-In.

## Stack & architecture (Clean Architecture)

```
lib/
  core/              # theme, constantes
  data/
    db/              # AppDatabase (sqflite, tables users/households/consumption)
    models/          # AppUser, Household, ConsumptionEntry
    repositories/    # AuthRepository, HouseholdRepository, ConsumptionRepository
    services/        # MlService (regression + classifieur fuite)
  presentation/
    providers/       # AuthProvider, AppProvider (ChangeNotifier)
    pages/
      auth/          # LoginPage, SignupPage, AuthScaffold
      dashboard_page, households_page, add_consumption_page,
      leak_page, profile_page, home_shell
ml/train.py          # Re-entrainement du modele -> assets/models/model.json
assets/
  data/household_water_consumption.csv
  models/model.json  # Regression lineaire + Classifieur logistique de fuite
```

## Fonctionnalites

- **Auth locale** : signup/login email + mot de passe (SHA-256), session persistee.
- **Google Sign-In** : bouton "Continuer avec Google" via package `google_sign_in`.
- **Gestion des foyers** : creation, selection, suppression (multi-foyers).
- **Saisie manuelle** par piece : salle de bain, cuisine, buanderie, jardin + date + note.
- **Dashboard** : KPIs (mois, 7j, moyenne, fuites), tendance 14j, repartition par piece.
- **Detection de fuites ML** : classifieur logistique entraine sur le dataset, sortie 0/1 + probabilite + explication.
- **Profil** : avatar, provider, stats globales, deconnexion.

## Modele ML

Entraine par `ml/train.py` sur `household_water_consumption.csv` :

- **Regression lineaire** : predit la consommation totale (R² ~1.0).
- **Classifieur logistique de fuite** : label synthetique (z-score > 2 sur une piece OU total > p92). ACC ~0.94, AUC ~0.99.

Les coefficients sont exportes dans `assets/models/model.json` et utilises directement en Dart, sans Python a l'execution.

## Lancement

```bash
unzip waterwise.zip && cd waterwise
flutter create . --project-name waterwise --platforms=android,ios
flutter pub get
flutter run
```

Voir `SETUP.md` pour configurer Google Sign-In.
