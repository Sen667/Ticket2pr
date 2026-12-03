---
name: setup
description: Installe et configure Ticket2PR dans un projet de bout en bout (copie du kit, config Jira et checks, MCP Jira, docs/kb, vérification). À utiliser pour brancher le workflow IA sur un projet, ou pour réparer une installation incomplète.
argument-hint: "[chemin du projet cible]"
disable-model-invocation: true
---

# setup — installer et configurer Ticket2PR

Fait tout ce que demande la section « Installer » du README : copie du kit, configuration, connexion Jira, base de connaissances, vérification. Les opérations mécaniques sont dans `scripts/install.sh` ; ce skill s'occupe de ce qui demande du jugement.

## Entrée
Le chemin du projet cible. Sans chemin :
- si `.ticket2pr/config.env` existe dans le dépôt courant, c'est lui la cible (le kit y est déjà : on configure et on vérifie) ;
- sinon, le demander.

## Étapes

### 1. Diagnostic (lecture seule)
- Cible : dépôt git ? déjà équipée (`.ticket2pr/`, `AGENTS.md`, `.claude/settings.json`) ?
- Outils : `git`, `gh auth status`, `node` ou la chaîne du projet, `gitleaks` (recommandé).
- Détecter la pile : `package.json` (scripts `lint`, `typecheck`, `test`), `pom.xml` / `mvnw`, `pyproject.toml`, `Makefile`…
- Branche de base : `git symbolic-ref --short refs/remotes/origin/HEAD`.

Présenter ce qui sera copié ou modifié, puis demander : **« Je lance l'installation ? (oui / modifier / annuler) »**. Aucune écriture hors du dépôt courant sans ce « oui ».

### 2. Copie et préparation
Cible différente du dépôt courant : `bash scripts/install.sh <cible>`. Cible = dépôt courant : `bash scripts/install.sh`.
Le script n'écrase rien : copie des fichiers manquants, `@AGENTS.md` dans `CLAUDE.md`, lignes manquantes du `.gitignore`, droits d'exécution, régénération des adaptateurs.

### 3. Fichiers en conflit
Pour chaque fichier listé en fin de sortie (souvent `.claude/settings.json`, `.github/pull_request_template.md`, `AGENTS.md`), montrer la différence et proposer une **fusion** (ex. ajouter les hooks et `permissions.deny` du kit à un `settings.json` existant). Appliquer après accord, fichier par fichier.

### 3 bis. Fournisseur de tickets (premier lancement)
Si `TICKET_PROVIDER` est vide dans `.ticket2pr/config.env` (ou le fichier vient d'être créé), demander avec une question à choix : **Jira** (MCP Atlassian) ou **API HTTP** (logiciel de tickets avec login + lecture + création en JSON). Écrire la valeur (`jira` ou `api`) dans `TICKET_PROVIDER`. S'il est déjà renseigné, ne pas redemander : le rappeler et proposer de le changer seulement si le dev le veut.
- `jira` : étapes 4 (champs Jira) et 5 (connexion MCP) telles quelles.
- `api` : sauter les champs `JIRA_*` et l'étape 5 ; à la place, faire exporter `TICKET_API_URL`, `TICKET_API_MAIL`, `TICKET_API_PASSWORD` par le dev (jamais dans le fichier, jamais affichés), régler si besoin les `TICKET_API_*` optionnels (voir le README), puis tester avec `.agents/skills/_shared/ticket-api.sh prefix` et la lecture d'un ticket existant.

### 4. Configuration `.ticket2pr/config.env`
Proposer des valeurs détectées, faire valider, puis écrire :
- (`jira` seulement) `JIRA_PROJECT_KEY`, types Jira (`JIRA_TYPE_BUG`, `JIRA_TYPE_FEATURE`, `JIRA_TYPE_TASK`) : si inconnus, les lire dans Jira ou demander ;
- `TYPECHECK_CMD`, `LINT_CMD`, `TEST_CMD` : lancer chaque commande une fois pour confirmer qu'elle marche ;
- `BASE_BRANCH`, `ENV_BRANCH_MAP`, `JIRA_TRANSITION_AFTER_PR` (vide si le dev n'en veut pas).

### 5. Connexion Jira (`jira` seulement)
Donner la ligne de l'agent du dev (tableau « Agents » du README) : Claude Code `/mcp`, Codex `codex mcp login atlassian`, Cursor et Copilot via leur réglage MCP. La connexion est interactive : la faire faire au dev, puis tester en lisant un ticket existant avec `read-ticket`.

### 6. Base de connaissances `docs/kb/`
Pour chaque fichier (`onboarding`, `questions`, `environments`, `design-system`, `runbooks/`) : vérifier la présence de `proprietaire:` et `maj:`. Proposer de pré-remplir ce qui se déduit du code et du README, en marquant « à confirmer » ; **ne jamais inventer** un contrat, un référent ou une règle métier. Laisser vide ce qui manque et le lister.

### 7. Vérification
Lancer `bash scripts/checks.sh` et rendre un récapitulatif :
```
✔ kit copié (N fichiers) · ✔ config · ✔ Jira lu (KAN-1) · ✔ checks · ⚠ docs/kb : 2 fichiers à compléter
Reste à faire : <liste>
```

## Règles
- Jamais d'écrasement : fusion proposée, accord par fichier.
- Aucun commit ni push : proposer un commit `chore(KEY): installer Ticket2PR` et laisser le dev décider.
- Aucun secret ni token dans la config : Jira passe par la connexion OAuth du MCP, l'API HTTP par des variables d'environnement.
- Idempotent : relancer le skill sur un projet déjà installé ne fait que compléter et vérifier.
