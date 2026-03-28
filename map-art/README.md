# Map Art

> [Voir la vidéo YouTube](https://www.youtube.com/watch?v=mvz1LvW5UUg)

Application iOS de souvenirs de voyage geolocalises. Chaque souvenir est rattache a un lieu et genere un poster artistique unique.

## Fonctionnalites

- **Carte du monde** avec pins sur les lieux visites
- **Posters personnalisables** : styles de carte, palettes de couleurs, mise en page
- **Souvenirs** : titre, notes, tags, photos, date et lieu
- **Sign in with Apple**
- **Onboarding** en 3 ecrans

## Stack technique

| Technologie | Usage |
|-------------|-------|
| **SwiftUI** | Interface utilisateur (iOS 17+) |
| **MapKit** | Carte interactive et snapshots |
| **Vapor** | Backend API (Swift) |
| **MongoDB** | Base de donnees |
| **JWT** | Authentification |

## Structure

```
map-art/
├── MapArt/          # App iOS (SwiftUI)
├── MapArtAPI/       # Backend Vapor (Swift)
└── project.yml      # XcodeGen
```

## Prerequis

- Xcode 15+
- iOS 17.0+
- Swift 6
- MongoDB Atlas (pour le backend)

## Installation

1. Cloner le repo
```bash
git clone git@github.com:CarolaneLFBV/ios-youtube-projects.git
```

2. **Backend** :
```bash
cd map-art/MapArtAPI
# Configurer les variables d'environnement MONGODB_URL et JWT_SECRET
swift run
```

3. **iOS** :
```bash
cd map-art
xcodegen generate
# Ouvrir MapArt.xcodeproj dans Xcode et Cmd+R
```
