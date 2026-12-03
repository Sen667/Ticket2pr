---
name: adr-search
description: Retrouve rapidement une décision d'architecture passée dans docs/adr à partir de mots-clés (statut, date, décision en une ligne). À utiliser avant de proposer un plan ou de créer un nouvel ADR.
argument-hint: "<mots-clés>"
allowed-tools: Read Grep Glob
---

# /adr-search : retrouver une décision

Recherche : $ARGUMENTS

## Étapes
1. Cherche les mots-clés (et 2 ou 3 synonymes évidents) dans `docs/adr/*.md` avec Grep, en ignorant la casse. Ne lis que les ADR trouvés.
2. Par défaut, écarte les ADR `superseded` ; mentionne-les seulement si l'ADR qui les remplace est lui-même listé.
3. Réponds par une liste, un ADR par ligne :
   `NNNN | titre | statut | date | décision en une phrase | chemin`
4. S'il n'y en a aucun : « Aucun ADR ne couvre ce sujet » (c'est une information : on peut décider librement, ou en créer un).
5. Si deux ADR actifs se contredisent, signale-le explicitement avec les deux chemins.

Ne déduis rien qui ne figure pas dans l'ADR. Si la décision décrite semble contredite par le code, dis-le : le code fait foi et l'ADR est peut-être à remplacer.
