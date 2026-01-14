# Configuration Sign in with Apple

## Problèmes courants et solutions

### Erreur 1000 / 1001
Ces erreurs indiquent généralement que Sign in with Apple n'est pas correctement configuré.

## Étapes de configuration dans Xcode

### 1. Activer Sign in with Apple dans les Capabilities

1. Ouvrez votre projet dans Xcode
2. Sélectionnez le target "baldapp" dans le navigateur de projet
3. Allez dans l'onglet "Signing & Capabilities"
4. Cliquez sur "+ Capability"
5. Recherchez et ajoutez "Sign in with Apple"

### 2. Configurer le Bundle ID dans Apple Developer Portal

1. Allez sur [developer.apple.com](https://developer.apple.com)
2. Connectez-vous avec votre compte développeur
3. Allez dans "Certificates, Identifiers & Profiles"
4. Sélectionnez "Identifiers"
5. Trouvez ou créez votre App ID (ex: `pmeplus.baldapp`)
6. Cochez "Sign in with Apple" dans les services
7. Enregistrez les modifications

### 3. Vérifier l'entitlement

Le fichier `baldapp.entitlements` doit contenir :
```xml
<key>com.apple.developer.applesignin</key>
<array>
    <string>Default</string>
</array>
```

### 4. Test sur simulateur vs appareil réel

⚠️ **Important** : Sign in with Apple peut ne pas fonctionner correctement sur le simulateur iOS.

**Solutions :**
- Testez sur un appareil iOS réel
- Utilisez le mode test (bouton "Mode Test" visible uniquement en mode DEBUG)

### 5. Mode Test (Développement)

En mode DEBUG, un bouton "Mode Test" apparaît sur l'écran de connexion. Cela permet de tester l'application sans Sign in with Apple.

## Vérification

1. Assurez-vous que votre compte Apple Developer est actif
2. Vérifiez que le Bundle ID correspond dans Xcode et le Developer Portal
3. Testez sur un appareil réel si possible
4. Utilisez le mode test pour le développement






