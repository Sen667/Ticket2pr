---
name: setup
description: Configure Ticket2PR sur la machine (config globale, accès à l'API de tickets, interdictions de sécurité) et, si besoin, pour le repo courant (checks, branche de base, base de connaissances). Ne copie aucun fichier du plugin dans le repo. À utiliser au premier lancement, ou pour réparer ou vérifier une configuration.
disable-model-invocation: true
---

# setup — configurer Ticket2PR

Le plugin est installé une fois pour toute la machine : rien n'est copié dans les repos. Ce skill règle la configuration et vérifie que tout marche.

Configuration, dans cet ordre (la dernière l'emporte) :
1. **globale** : `~/.config/ticket2pr/config.env` (URL de l'API de tickets, préfixe, valeurs communes) ;
2. **repo** (optionnelle) : `.ticket2pr/config.env` à la racine du repo (checks, branche de base, environnements propres à ce repo) ;
3. **détection automatique** pour ce qui reste vide : branche de base depuis `origin/HEAD`, checks depuis les scripts npm.

Modèle commenté : `${CLAUDE_PLUGIN_ROOT}/config.example.env`. Config effective : `ticket2pr-config`.

## Étapes

### 1. Diagnostic (lecture seule)
- `ticket2pr-config` : sources présentes, valeurs effectives.
- Outils : `git`, `curl`, `jq`, `gh auth status` (nécessaire pour `/ticket2pr:pr`), `gitleaks` (recommandé).
- Repo courant : pile détectée (`package.json` et ses scripts `lint` / `typecheck` / `test`, `pom.xml`, `pyproject.toml`, `Makefile`…), branche de base (`git symbolic-ref --short refs/remotes/origin/HEAD`).

Présenter ce qui manque et ce qui sera écrit, puis demander : **« Je configure ? (oui / modifier / annuler) »**. Aucune écriture sans ce « oui ».

### 2. Config globale
Si `~/.config/ticket2pr/config.env` n'existe pas : le créer à partir de `${CLAUDE_PLUGIN_ROOT}/config.example.env` avec `TICKET_API_URL` (demander l'URL au dev) et, si l'outil n'est pas l'API par défaut, les `TICKET_API_*` optionnels. S'il existe : ne modifier que les valeurs que le dev demande de changer, en montrant la différence.

### 3. Accès à l'API de tickets
- Les identifiants **ne vont jamais dans un fichier de config** : le dev exporte `TICKET_API_MAIL` et `TICKET_API_PASSWORD` dans son shell (ex. `~/.zshrc`, ou mieux le trousseau macOS : `export TICKET_API_PASSWORD="$(security find-generic-password -s ticket2pr -w)"`). Ne jamais les demander dans la conversation ni les afficher.
- Tester : `ticket2pr-ticket-api prefix`, puis la lecture d'un ticket existant que le dev indique (`ticket2pr-ticket-api read <CLÉ>`). Afficher seulement la clé et le titre lus.

### 4. Repo courant (optionnel, seulement si le dev le veut)
Proposer des valeurs détectées, faire valider, puis écrire `.ticket2pr/config.env` dans le repo **uniquement pour ce qui diffère de la détection automatique** :
- `TYPECHECK_CMD`, `LINT_CMD`, `TEST_CMD` : lancer chaque commande une fois pour confirmer qu'elle marche ;
- `BASE_BRANCH` si `origin/HEAD` ne donne pas la bonne branche ;
- `ENV_BRANCH_MAP` (pour `/ticket2pr:where-ticket`).
Le fichier ne contient aucun secret : le dev choisit de le commiter (partagé avec l'équipe) ou de l'ignorer.

### 4 bis. Setup IA installé avec Ticket2PR
`install.sh` (repo du plugin) installe le setup complet ; ici on vérifie et on complète, accord par élément :
- Plugins actifs (`claude plugin list --json`) : `caveman@caveman`, `ponytail@ponytail`, `context7@anthropic-plugin-directory` (obligatoires, Ticket2PR ne se charge pas sans eux) ; `claude-mem@thedotmack`, `playwright@anthropic-plugin-directory`, `github@anthropic-plugin-directory`, `floorplan@floorplan` (optionnels). Absent : proposer `claude plugin install <id>` (catalogue manquant : `bash install.sh`).
- **context7 en double** : si le plugin context7 est actif et qu'un serveur MCP `context7` ajouté à la main existe aussi (`claude mcp list`), proposer `claude mcp remove context7 -s user` pour ne le charger qu'une fois.
- OpenSpec (`command -v openspec`) : absent, proposer `npm i -g @fission-ai/openspec@2.2.0`. bun (pour claude-mem) : absent, l'indiquer.
- Préférences partagées : si `~/.claude/CLAUDE.md` n'importe pas `~/.config/ticket2pr/CLAUDE.ticket2pr.md`, proposer de les ajouter (copie de `${CLAUDE_PLUGIN_ROOT}/standards/claude-global.md` + une ligne d'import, rien d'écrasé).

### 5. Interdictions de sécurité (une fois par machine)
Un plugin ne peut pas embarquer d'interdictions : elles vont dans `~/.claude/settings.json`. Lire le fichier, montrer exactement les règles manquantes parmi :
```
"Read(**/.env)", "Read(**/.env.*)", "Read(**/*.pem)", "Read(**/*.key)",
"Bash(git push --force*)", "Bash(git push -f*)", "Bash(git push origin main*)", "Bash(git push origin master*)",
"Bash(git reset --hard*)", "Bash(npm publish*)"
```
et demander : **« Je les ajoute à `permissions.deny` de `~/.claude/settings.json` ? (oui / non) »**. Après « oui » : ajouter seulement les règles manquantes, sans toucher au reste du fichier (fusion JSON, pas de réécriture), puis vérifier que le JSON reste valide.

### 6. Base de connaissances du repo (optionnel)
Les skills `questions`, `onboarding`, `environnement`, `incident`, `visual-design` et `adr-*` lisent `docs/kb/` et `docs/adr/` **du repo** ; sans eux, ils le disent et ne devinent rien. Si le dev le veut, copier les modèles de `${CLAUDE_PLUGIN_ROOT}/standards/templates/kb/` dans `docs/kb/` (sans écraser un fichier existant), avec `proprietaire:` et `maj:` à remplir. Ne **jamais inventer** un contrat, un référent ou une règle métier : laisser vide et le lister.

### 7. Vérification
Lancer `ticket2pr-checks` dans le repo courant et rendre un récapitulatif :
```
✔ config globale · ✔ API lue (INN-1) · ✔ checks · ✔ interdictions · ⚠ docs/kb absent
Reste à faire : <liste>
```

## Règles
- Jamais d'écrasement : différence montrée, accord par fichier.
- Aucun commit ni push.
- Aucun secret dans un fichier de config ni dans la conversation.
- Idempotent : relancer le skill ne fait que compléter et vérifier.
