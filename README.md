# BaldApp - Application iOS de Diagnostic Capillaire

Application iOS native développée en SwiftUI pour l'évaluation et les soins capillaires personnalisés.

## Fonctionnalités principales

- 🤖 **Analyse IA par photo** : Diagnostic automatique du cuir chevelu en 30 secondes
- 📊 **Diagnostic détaillé** : Évaluation précise de la densité capillaire et du recul frontal
- 💬 **IA spécialisée** : Chat avec un expert capillaire disponible 7/7
- 🛍️ **Boutique intégrée** : Accès direct aux produits recommandés (https://www.baldappshop.com)
- 📅 **Routine personnalisée** : Planification des soins avec notifications
- 📈 **Suivi de progression** : Historique des analyses et évolution dans le temps
- 🌍 **Multilingue** : Support français et anglais

## Technologies utilisées

- **SwiftUI** : Interface utilisateur moderne
- **Sign in with Apple** : Authentification sécurisée
- **Core ML / Vision** : Analyse d'images
- **UserNotifications** : Rappels de routine
- **iCloud** : Synchronisation des données
- **Localisation** : Support multi-langues (FR/EN)

## Configuration requise

- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+

## Installation

1. Cloner le dépôt :
```bash
git clone [URL_DU_DEPOT]
cd baldapp
```

2. Ouvrir le projet dans Xcode :
```bash
open baldapp.xcodeproj
```

3. Configurer Sign in with Apple :
   - Voir `CONFIGURATION_SIGN_IN_APPLE.md` pour les détails

4. Configurer les localisations :
   - Les fichiers de localisation sont dans `baldapp/fr.lproj/` et `baldapp/en.lproj/`

5. Compiler et lancer l'application sur un simulateur ou un appareil iOS

## Structure du projet

```
baldapp/
├── Models/              # Modèles de données
├── Views/              # Vues SwiftUI
│   ├── Components/     # Composants réutilisables
├── Services/           # Services métier
├── Extensions/         # Extensions Swift
├── Assets.xcassets/    # Assets (images, icônes)
├── fr.lproj/          # Localisations françaises
└── en.lproj/          # Localisations anglaises
```

## Configuration backend

L'application nécessite un backend n8n pour l'analyse IA. Voir le dossier `backend/` pour plus d'informations.

## Auteur

Développé par l'équipe BaldApp

## Licence

[Spécifier la licence ici]

