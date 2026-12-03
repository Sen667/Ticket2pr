---
name: questions
description: Répond à une question spécifique au projet (métier, exceptions, règles de gestion, choix passés) à partir de la base de connaissances docs/kb et des ADR, en citant ses sources et en vérifiant contre le code.
argument-hint: "<question>"
allowed-tools: Read Grep Glob
---

# /questions : base de connaissances du projet

Question : $ARGUMENTS

## Étapes
1. Cherche dans `docs/kb/` (en commençant par `docs/kb/questions.md`) et dans `docs/adr/`.
2. Réponds en citant chaque source : chemin du fichier, date de mise à jour (`maj:` en tête du fichier) et propriétaire (`proprietaire:`).
3. **Vérifie contre le code** quand l'affirmation est vérifiable (nom de règle, valeur, comportement). Si la doc et le code divergent, le code fait foi : donne les deux et signale que la doc est périmée, avec son propriétaire.
4. Si une source date de plus de 6 mois, ajoute « source ancienne, à confirmer ».
5. Si rien ne répond à la question, dis « Je n'ai pas trouvé de réponse dans la base de connaissances », indique où chercher ou qui interroger (propriétaire du fichier le plus proche), et propose d'ajouter l'entrée à `docs/kb/questions.md` une fois la réponse connue.

Sépare toujours ce qui est **documenté**, ce qui est **vérifié dans le code** et ce que tu **déduis**.
