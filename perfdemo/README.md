# PerfDemo

Une app iOS volontairement mal écrite, qui sert de banc d'essai pour
apprendre à se servir d'**Instruments**.

Elle accompagne la vidéo *« Ton app iOS a un problème que tu ne vois pas »*.

## Deux projets

Le dossier contient **deux projets complets et indépendants**. Ce sont les
mêmes fichiers, à quatre corrections près.

| Dossier | Contenu |
|---|---|
| **`PerfDemo-Bugged`** | l'app **avec les 4 bugs**. C'est ici qu'on commence. |
| **`PerfDemo-Fixed`** | l'app **corrigée**, les 4 fixes appliqués. |

```bash
git clone git@github.com:CarolaneLFBV/ios-youtube-projects.git
cd ios-youtube-projects/perfdemo

cd PerfDemo-Bugged        # ou PerfDemo-Fixed
xcodegen generate         # brew install xcodegen si tu ne l'as pas
open PerfDemo.xcodeproj
```

Pour voir toutes les corrections d'un coup :

```bash
diff -u PerfDemo-Bugged/Sources PerfDemo-Fixed/Sources
```

> Les deux projets partagent le même identifiant (`com.carolanelefebvre.PerfDemo`).
> Installer l'un remplace donc l'autre sur le téléphone — c'est voulu : on mesure
> une version, puis l'autre, dans les mêmes conditions.

## Les 4 bugs

| Bug | Où | Symptôme | Outil qui le trouve |
|---|---|---|---|
| **#1** | `ItemStore.init` | l'app met 2,5 s à s'ouvrir | App Launch |
| **#2** | `ItemRow.body` | le corps de la cellule pèse 47,8 % du CPU | Time Profiler |
| **#3** | `ItemRow.formattedDate` | 91 images en retard au scroll | Animation Hitches |
| **#4** | `ItemDetailModel.init` | 2 Mo perdus à chaque article ouvert | Allocations + Leaks |

Chaque bug est commenté sur place dans `PerfDemo-Bugged/Sources`, et chaque
correction est commentée sur place dans `PerfDemo-Fixed/Sources`.

Un bonus non traité dans la vidéo : la vignette est dessinée en 240×240 pour
être affichée en 56×56.

## Les chiffres, mesurés sur iPhone en Release

| Mesure | Avant | Après |
|---|---|---|
| Lancement complet | ~2,5 s | **143 ms** |
| dont le bloc `sceneWillConnectTo` | 2,38 s | **6 ms** |
| Corps de la cellule (Self Weight) | 47,8 % — 4,58 s | **0,0 % — 2,64 ms** |
| Images en retard au scroll | 91 | **59** |
| Retard cumulé | 1,58 s | **892 ms** |
| Pire image | 75,02 ms | **33,34 ms** |
| Mémoire fuitée | 3,84 MiB | **96 octets** (système) |
| Empreinte totale | 18,92 MiB | **13,12 MiB** |

Les deux enregistrements mémoire n'ont pas exactement la même durée : la
baisse est réelle, la comparaison est indicative.

## Avant de mesurer quoi que ce soit

Deux règles, sinon **tous tes chiffres seront faux** :

1. **iPhone physique**, jamais le simulateur — il tourne sur le processeur de
   ton Mac, et Animation Hitches refuse même de s'y linker.
2. **Configuration Release**, jamais Debug :
   `Product > Scheme > Edit Scheme… > Profile > Build Configuration: Release`

Puis `Product > Profile` (⌘I). C'est ⌘I qui recompile et réinstalle —
**pas** le bouton rouge d'une fenêtre Instruments déjà ouverte.

## Les réglages, outil par outil

| | App Launch | Time Profiler | Animation Hitches | Leaks |
|---|---|---|---|---|
| Target | Launch | Attach | Attach | Launch |
| Recording Mode | Deferred | Deferred | Deferred | Deferred |
| Stop after | 5 s | 15 s | 15 s | 60 s |
| À changer | — | décocher `Record Waiting Threads` | — | — |
| Ton geste | ne rien toucher | scroller | scroller vite 10 s | 10 allers-retours |

Pour lire un résultat du Time Profiler : bouton **Call Tree** → cocher
**Invert Call Tree**, **décocher Separate by Thread**, cocher **Hide System
Libraries**. Puis trier sur **Self Weight**.

## Deux pièges qui font perdre une heure

**`Record Waiting Threads` est coché par défaut.** Il compte les threads qui
*attendent* comme du travail — d'où `mach_msg2_trap` en tête du classement
avec dix secondes au compteur. Décoche-le.

**En Swift, la colonne `Responsible Library` est inutilisable.** C'est le
runtime qui alloue tous les objets, donc `libswiftCore.dylib` s'affiche sur
toutes les lignes, y compris les tiennes. Trie plutôt sur **Leaked Object** et
cherche le nom que tu reconnais.

## Ce que le projet n'est pas

Ce n'est pas un exemple de bon code. C'est l'inverse : chaque bug est un
pattern qu'on écrit vraiment, sans le vouloir, dans une vraie app.
