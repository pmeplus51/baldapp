# Configuration de la Localisation - BaldApp

## 🌍 État actuel

L'application est maintenant configurée pour supporter l'internationalisation (i18n). Les fichiers de localisation ont été créés pour :
- **Français** (fr.lproj) - Langue de base
- **Anglais** (en.lproj)

## 📋 Étapes pour finaliser dans Xcode

### 1. Ajouter les fichiers de localisation au projet Xcode

1. Ouvrez Xcode et le projet `baldapp.xcodeproj`
2. Dans le navigateur de fichiers, faites un clic droit sur le dossier `baldapp`
3. Sélectionnez "Add Files to baldapp..."
4. Naviguez vers les dossiers `fr.lproj` et `en.lproj`
5. Sélectionnez les fichiers `Localizable.strings` dans chaque dossier
6. **IMPORTANT** : Cochez "Copy items if needed" et "Create groups"
7. Dans "Add to targets", assurez-vous que "baldapp" est coché
8. Cliquez sur "Add"

### 2. Configurer les langues supportées dans le projet

1. Dans Xcode, sélectionnez le projet `baldapp` dans le navigateur
2. Sélectionnez la cible `baldapp`
3. Allez dans l'onglet "Info"
4. Dans la section "Localizations", cliquez sur le bouton "+"
5. Ajoutez les langues que vous souhaitez supporter :
   - English (en)
   - French (fr)
   - Spanish (es) - si vous créez es.lproj
   - German (de) - si vous créez de.lproj
   - etc.

### 3. Pour chaque fichier Localizable.strings

1. Sélectionnez le fichier `Localizable.strings` dans le navigateur
2. Dans le panneau "File Inspector" (à droite), trouvez la section "Localization"
3. Cochez les langues que vous souhaitez activer
4. Xcode créera automatiquement les liens entre les fichiers

### 4. Tester la localisation

Pour tester différentes langues dans le simulateur :
1. Ouvrez "Settings" (Réglages) dans le simulateur iOS
2. Allez dans "General" > "Language & Region"
3. Changez la langue de l'appareil
4. Relancez l'app

Ou dans Xcode :
1. Changez le schéma d'exécution
2. Dans "Edit Scheme..." > "Run" > "Options"
3. Changez "Application Language" pour tester différentes langues

## 🚀 Comment ajouter une nouvelle langue

1. Créez un nouveau dossier `[code-langue].lproj` (ex: `es.lproj` pour l'espagnol)
2. Copiez le fichier `Localizable.strings` du français
3. Traduisez toutes les valeurs dans ce fichier
4. Ajoutez la langue dans Xcode comme décrit ci-dessus

## 📝 Utilisation dans le code

### Textes simples
```swift
Text("home.getStarted".localized)
```

### Textes avec paramètres
```swift
Text("profile.memberSince".localized(with: dateString))
```

### Dans les enums
```swift
enum CareType {
    case shampoo
    
    var localizedName: String {
        switch self {
        case .shampoo: return "careType.shampoo".localized
        }
    }
}
```

## 🔑 Clés de localisation disponibles

Toutes les clés sont définies dans les fichiers `Localizable.strings`. Les principales catégories :

- `app.*` - Nom et tagline de l'app
- `home.*` - Écran d'accueil
- `analysis.*` - Analyse IA
- `diagnostic.*` - Diagnostic
- `products.*` - Produits
- `routine.*` - Routine
- `care.*` - Soins
- `profile.*` - Profil
- `chat.*` - Chat IA
- `notification.*` - Notifications
- `time.*` - Moments de la journée
- `careType.*` - Types de soins
- `frequency.*` - Fréquences
- `day.*` - Jours de la semaine
- `error.*` - Messages d'erreur

## ⚠️ Notes importantes

1. **L'application détecte automatiquement la langue** de l'appareil iOS de l'utilisateur
2. Si la langue n'est pas disponible, elle utilise le français (base)
3. Pour cibler le monde entier, ajoutez progressivement les langues les plus utilisées :
   - Anglais (déjà fait)
   - Espagnol
   - Allemand
   - Italien
   - Portugais
   - Chinois simplifié
   - Japonais
   - etc.

## 📚 Ressources

- [Apple Localization Guide](https://developer.apple.com/localization/)
- Les fichiers de localisation sont dans : `baldapp/fr.lproj/` et `baldapp/en.lproj/`




