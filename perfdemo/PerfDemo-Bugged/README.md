# PerfDemo — version buguée

**C'est la version de départ, celle qui contient les 4 bugs.** C'est ici qu'on
commence dans la vidéo.

```bash
xcodegen generate     # brew install xcodegen si tu ne l'as pas
open PerfDemo.xcodeproj
```

Les 4 bugs sont commentés sur place dans `Sources` :

| Bug | Fichier | Outil qui le trouve |
|---|---|---|
| **#1** | `ItemStore.swift` | App Launch |
| **#2** | `ContentView.swift` | Time Profiler |
| **#3** | `ContentView.swift` | Animation Hitches |
| **#4** | `ItemDetailView.swift` | Allocations + Leaks |

La version corrigée est dans `../PerfDemo-Fixed`. Les réglages d'Instruments,
les chiffres mesurés et les pièges à éviter sont dans le [README du
dossier parent](../README.md).

> Mesure sur **iPhone physique** et en configuration **Release**, sinon tous
> tes chiffres seront faux.
