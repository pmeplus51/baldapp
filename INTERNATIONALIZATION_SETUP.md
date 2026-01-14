# Configuration de l'internationalisation - World-Wide

## Objectif
L'application doit être en **français** pour la France et en **anglais** pour tous les autres pays.

## Configuration dans Xcode

### 1. Ajouter les langues supportées

1. Ouvrez le projet dans Xcode
2. Sélectionnez le projet `baldapp` dans le navigateur
3. Sélectionnez la cible `baldapp`
4. Allez dans l'onglet **Info**
5. Dans **Localizations**, cliquez sur le **+**
6. Ajoutez :
   - **French (fr)** - si pas déjà présent
   - **English (en)** - si pas déjà présent

### 2. Configuration des fichiers de localisation

Les fichiers suivants doivent être localisés :
- `Localizable.strings` (déjà créé dans `fr.lproj/` et `en.lproj/`)

### 3. Configuration pour la détection automatique

iOS détecte automatiquement la langue de l'appareil et utilise le fichier correspondant :
- Si l'appareil est en français → utilise `fr.lproj/Localizable.strings`
- Sinon → utilise `en.lproj/Localizable.strings`

**Note importante** : Pour forcer spécifiquement selon la région (France = français, autres = anglais), vous devrez peut-être configurer cela dans le fichier `Info.plist` en ajoutant :

```xml
<key>CFBundleDevelopmentRegion</key>
<string>$(DEVELOPMENT_LANGUAGE)</string>
<key>CFBundleLocalizations</key>
<array>
    <string>fr</string>
    <string>en</string>
</array>
```

### 4. Configuration avancée (Optionnelle)

Si vous voulez forcer la langue selon la région du téléphone (pas seulement la langue), vous pouvez utiliser le helper dans `String+Localization.swift` :

```swift
extension Locale {
    static var shouldUseFrench: Bool {
        guard let regionCode = Locale.current.region?.identifier else {
            return Locale.preferredLanguages.first?.hasPrefix("fr") ?? false
        }
        return regionCode == "FR"
    }
}
```

## Utilisation dans le code

Toutes les strings doivent utiliser la méthode `.localized` :

```swift
Text("diagnostic.title".localized)
```

Les strings avec arguments :

```swift
Text("profile.memberSince".localized(user.memberSinceFormatted))
```

## Fichiers de localisation

- **Français** : `baldapp/fr.lproj/Localizable.strings`
- **Anglais** : `baldapp/en.lproj/Localizable.strings`

## Test

Pour tester les différentes langues :
1. Dans le Simulateur, allez dans **Réglages** → **Général** → **Langue et région**
2. Changez la langue de l'appareil
3. Relancez l'app

Ou dans Xcode :
1. Dans le schéma de build, sous **Options**, changez **Application Language**

## État actuel

✅ Fichiers de localisation créés (FR et EN)
✅ Extension String+Localization créée
✅ DiagnosticView partiellement localisé
⏳ Autres vues à localiser progressivement


