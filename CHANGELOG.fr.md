# Journal des modifications

## 2026-12-18

### Ajouts
- Analyse des caches dyld du simulateur Xcode dans `/Library/Developer/CoreSimulator/Caches` (souvent classés en Données système). Un mot de passe admin peut être demandé.
- Analyse des caches d’interface, journaux, bases `state.vscdb` trop volumineuses et sauvegardes de Cursor / VS Code.
- L’aperçu précise que les Données système ne sont pas uniquement des fichiers inutiles.
- Journaux des modifications multilingues.

### Corrections
- Les identifiants d’apps utilisent le chemin complet pour éviter les collisions de noms.
- La détection des résidus Group Containers est exacte / préfixée par l’équipe, afin de ne pas supprimer les données d’autres apps.
- Les apps installées sont aussi détectées via Spotlight.
- Les chemins de scan qui se chevauchent sont dédupliqués.
- Les titres des éléments suivent la langue de l’interface.
- La désinstallation ne compte plus l’espace encore dans la Corbeille comme déjà libéré.

### Notes
- Le total « Données système » des Réglages peut encore différer.
- Les éléments Prudence (chats, bases d’éditeur, SDK, VM) ne sont pas sélectionnés par défaut.
