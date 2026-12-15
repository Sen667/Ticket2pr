# Préférences de dev partagées (Ticket2PR)

Importé depuis `~/.claude/CLAUDE.md` par `install.sh`. Mis à jour en relançant `install.sh`. Un `CLAUDE.md` de projet prime sur ce fichier en cas de conflit.

## Style de travail
- **Zéro supposition** : ne jamais inventer variable, fonction, endpoint, table, colonne ou logique métier. Information manquante : s'arrêter et poser une question claire.
- **Recherche ciblée** : lire uniquement les fichiers liés à la demande, pas tout le repo.
- **Mimétisme** : s'intégrer à l'existant (conventions, structure, nommage, gestion d'erreurs du fichier voisin le plus proche).
- **SQL** : requêtes préparées / paramétrées uniquement. Structure de la base : la lire, ne pas la deviner.
- **Format de sortie** : uniquement les blocs modifiés avec juste assez de contexte. Jamais le fichier entier, jamais de `// ... reste du code ...`.
- **Langue** : code (variables, fonctions, commentaires) en anglais ; échanges en français.
- **Concision** : pas de salutation ni de conclusion, pas d'explication superflue.
- Faire ce qui est demandé, rien de plus ; préférer éditer un fichier existant plutôt qu'en créer un. Lire un fichier avant de l'éditer. Lancer build et tests après un changement quand le projet en a.

## Validations humaines
- Plan validé avant de coder une fonctionnalité ou un changement de comportement. Répondre à une question n'est pas un feu vert.
- Aucun commit, push, PR, ni message externe sans demande explicite dans le tour. Un accord vaut pour une action.
- Jamais de secret ni de `.env` dans le code, les commits ou la conversation : variables d'environnement. Un secret aperçu : le signaler et recommander sa révocation.
- Jamais de données réelles de clients (noms, immatriculations, adresses, tarifs, factures) dans le code, les tests ou les exemples : données fictives.

## Outils IA : lequel et quand
- **Plan de dev** : OpenSpec (`openspec-propose` → `openspec-apply-change` → `openspec-archive-change`) dans les repos qui ont `openspec/` ; ailleurs, un plan court en texte. Circuit ticket complet : `/ticket2pr:plan-ticket`.
- **Bug, test qui échoue** : reproduire, trouver la cause, puis proposer le correctif.
- **Documentation d'une bibliothèque** : Context7 plutôt que la mémoire du modèle.
- **Revue de code** : `/ponytail-review`, plus la sécurité (requêtes paramétrées, droits, cloisonnement entre clients) pour les routes, l'authentification et les données multi-clients.
- **Écran dans le navigateur** : Playwright.
- **Vue d'ensemble d'un repo** : floorplan ; sinon recherche ciblée.
- **Décision ou travail passé** : claude-mem (recherche dans la mémoire) avant de relire le code.
- **Style** : caveman pour les réponses, ponytail pour le code minimal. Si les deux rendent une réponse illisible, passer l'un en `lite`.
