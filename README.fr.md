# Nettoyeur de données système

Utilitaire natif macOS (SwiftUI) pour récupérer de l’espace souvent classé dans **Données système** (Réglages Système → Général → Stockage).

[English](README.md) · [简体中文](README.zh-Hans.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · [한국어](README.ko.md) · [Español](README.es.md)

## Nouveautés

Voir [CHANGELOG.fr.md](CHANGELOG.fr.md). Cette version : cache dyld du simulateur, détection des bases Cursor/VS Code trop volumineuses, détection des résidus plus sûre et espace libéré plus exact.

## Fonctionnalités

- Analyse des caches, gestionnaires de paquets, modèles IA, fichiers développeur, conteneurs/VM, Application Support, bac à sable, instantanés, Corbeille, etc.
- Niveaux de risque : Sûr / Prudence / Lecture seule
- Désinstallation d’apps (Corbeille) et nettoyage des résidus
- Détection des résidus orphelins
- Langues : chinois simplifié, anglais, japonais, allemand, français, coréen, espagnol
- **Langue système par défaut**, changeable dans l’app

## Prérequis

- macOS 14+
- Xcode / Swift 5.9+

## Compilation

```bash
./scripts/build_app.sh
open dist/系统数据清除器.app
```

## Accès complet au disque

Si l’analyse semble incomplète : **Réglages Système → Confidentialité et sécurité → Accès complet au disque**.

## Sécurité

- Commencez par les éléments « Sûr »
- « Prudence » peut supprimer chats, modèles, VM ou données d’apps
- Les fichiers système macOS ne sont pas ciblés
- Les totaux diffèrent souvent de ceux des Réglages Système

## Licence

**Personal-Free Commercial-Restricted (PFCR-1.0)** — voir [LICENSE](LICENSE)

- Usage personnel non commercial : **gratuit**
- Usage commercial / dérivés commerciaux : **autorisation requise** — voir [COMMERCIAL.md](COMMERCIAL.md)
