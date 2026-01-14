# Configuration de l'authentification - Sign in with Apple

## Vue d'ensemble

L'application utilise **Sign in with Apple** pour l'authentification. Toutes les données sont stockées **localement sur l'appareil** via `UserDefaults`. Aucune donnée n'est synchronisée avec un serveur.

## Architecture

### 1. Authentification

- **Service** : `AuthService.swift`
- **Vue d'authentification** : `AuthView.swift`
- **Intégration** : `ContentView.swift` vérifie l'authentification au démarrage

### 2. Stockage local

Toutes les données sont stockées localement via `UserDefaults` :

- ✅ **Données utilisateur** : `AuthService` → `UserDefaults` (clé: `currentUser`)
- ✅ **Historique des analyses** : `AnalysisHistoryService` → `UserDefaults` (clé: `analysisHistory`)
- ✅ **Planification des soins** : `CareScheduleService` → `UserDefaults` (clé: `careScheduleItems`)
- ✅ **Dernière analyse** : `UserDefaults` (clé: `lastAnalysisResult`)

### 3. Flux d'authentification

1. **Démarrage de l'app** :
   - `ContentView` vérifie si l'utilisateur est connecté via `AuthService.shared.isSignedIn`
   - Si non connecté → affiche `AuthView`
   - Si connecté → charge les données et affiche l'app principale

2. **Connexion** :
   - L'utilisateur clique sur "Sign in with Apple"
   - Les informations (nom, email) sont récupérées
   - Un objet `User` est créé et sauvegardé dans `UserDefaults`
   - L'ID utilisateur Apple est sauvegardé pour vérification future

3. **Vérification au démarrage** :
   - `AuthService.loadUser()` est appelé au démarrage
   - Si un utilisateur est trouvé dans `UserDefaults`, il est chargé
   - Le statut Apple Sign In est vérifié pour s'assurer que le compte est toujours valide

4. **Déconnexion** :
   - `AuthService.signOut()` supprime les données utilisateur
   - L'app retourne à la vue d'authentification

## Configuration Xcode requise

Pour que Sign in with Apple fonctionne, vous devez :

1. **Activer la capability** :
   - Ouvrez le projet dans Xcode
   - Sélectionnez la target `baldapp`
   - Onglet **Signing & Capabilities**
   - Cliquez sur **+ Capability**
   - Ajoutez **Sign in with Apple**

2. **Configurer dans le Developer Portal** :
   - Allez sur [developer.apple.com](https://developer.apple.com)
   - Configurez Sign in with Apple pour votre App ID
   - Assurez-vous que le Bundle ID correspond

3. **Note importante** :
   - Sign in with Apple fonctionne mieux sur un **appareil physique**
   - Sur le simulateur, certaines fonctionnalités peuvent être limitées

## Structure des données utilisateur

```swift
struct User: Codable {
    let id: String              // User ID from Apple Sign In
    var email: String?
    var fullName: String?
    var firstName: String?
    var lastName: String?
    var profileImageData: Data?
    var memberSince: Date
    var analysisCount: Int
    var activeDays: Int
    var progress: Double
    var lastAnalysisDate: Date?
}
```

## Services utilisant le stockage local

### AuthService
- **Données** : Informations utilisateur, statut de connexion
- **Clé** : `currentUser`, `appleUserId`

### AnalysisHistoryService
- **Données** : Historique des analyses avec photos
- **Clé** : `analysisHistory`

### CareScheduleService
- **Données** : Planification des soins capillaire
- **Clé** : `careScheduleItems`

### NotificationService
- **Données** : Préférences de notifications
- **Gestion** : Via `UserDefaults` et `UNUserNotificationCenter`

## Avantages du stockage local

✅ **Confidentialité** : Aucune donnée n'est envoyée à un serveur  
✅ **Performance** : Accès instantané aux données  
✅ **Fonctionnement offline** : L'app fonctionne sans connexion internet  
✅ **RGPD-friendly** : Pas de traitement de données personnelles côté serveur  
✅ **Simplicité** : Pas besoin d'infrastructure backend

## Limitations

⚠️ **Pas de synchronisation** : Les données sont uniquement sur l'appareil  
⚠️ **Pas de backup automatique** : Les données sont perdues si l'app est supprimée (sauf si iCloud est activé pour UserDefaults)  
⚠️ **Un seul appareil** : Les données ne sont pas partagées entre appareils

## Améliorations futures possibles

Si vous souhaitez ajouter une synchronisation cloud plus tard :
- Utiliser **CloudKit** pour synchroniser entre appareils
- Utiliser **iCloud Keychain** pour sauvegarder les données sensibles
- Créer un backend si nécessaire pour des fonctionnalités avancées

## Tests

Pour tester l'authentification :

1. **Sur simulateur** : 
   - Certaines limitations peuvent exister
   - Testez sur un appareil physique pour un comportement complet

2. **Sur appareil physique** :
   - Connectez-vous avec votre compte Apple
   - Vérifiez que les données sont sauvegardées et rechargées au redémarrage
   - Testez la déconnexion et reconnexion

## Résolution de problèmes

### L'authentification ne fonctionne pas
- Vérifiez que la capability "Sign in with Apple" est activée dans Xcode
- Vérifiez que le Bundle ID correspond dans le Developer Portal
- Testez sur un appareil physique plutôt que le simulateur

### Les données ne persistent pas
- Vérifiez que `UserDefaults.standard.synchronize()` est appelé (optionnel depuis iOS 9)
- Vérifiez que les objets sont bien `Codable`
- Utilisez le débogueur pour inspecter `UserDefaults`

### Erreur "Sign in with Apple not available"
- Vérifiez que vous êtes sur iOS 13+ ou macOS 10.15+
- Vérifiez la configuration dans le Developer Portal
- Assurez-vous que l'appareil a un compte Apple configuré


