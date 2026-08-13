# PerfDemo — version corrigée

**C'est la version d'arrivée, les 4 corrections appliquées.** Pour repartir de
l'app cassée : `../PerfDemo-Bugged`.

```bash
xcodegen generate     # brew install xcodegen si tu ne l'as pas
open PerfDemo.xcodeproj
```

Chaque correction est commentée sur place dans `Sources` :

| Fix | Fichier | Ce qui change |
|---|---|---|
| **#1** | `ItemStore.swift` | le catalogue quitte l'`init` pour un `Task.detached` |
| **#2** | `ContentView.swift` | la vignette est mise en cache au lieu d'être redessinée |
| **#3** | `ContentView.swift` | le `DateFormatter` est créé une fois, pas une fois par ligne |
| **#4** | `ItemDetailView.swift` | `[weak self]` casse le cycle de références |

Pour voir les corrections d'un coup :

```bash
diff -u ../PerfDemo-Bugged/Sources Sources
```

Les chiffres mesurés et les réglages d'Instruments sont dans le [README du
dossier parent](../README.md).
