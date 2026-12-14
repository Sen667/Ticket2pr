# Base de connaissances du projet

Lue par `/onboarding`, `/questions`, `/environnement`, `/visual-design` et `/incident`.

## Règles (sinon la doc périme sans que personne ne le voie)
1. Chaque fichier commence par un en-tête :
   ```
   ---
   proprietaire: <nom ou équipe>
   maj: AAAA-MM-JJ
   ---
   ```
2. Une entrée sans propriétaire n'est pas acceptée en revue de PR.
3. **Le code fait foi.** Si la doc contredit le code, on corrige la doc (ou on ouvre un ticket), jamais l'inverse en silence.
4. Au-delà de 6 mois sans mise à jour, les skills affichent « source ancienne, à confirmer ».
5. Une PR qui change un comportement documenté met à jour le fichier concerné.

## Contenu
- `onboarding.md` : périmètre, langage métier, exceptions, référents.
- `questions.md` : questions/réponses spécifiques au projet.
- `environments.md` : les autres projets et micro-services liés.
- `design-system.md` : design system et bonnes pratiques front-end.
- `runbooks/` : une procédure par type d'incident.
