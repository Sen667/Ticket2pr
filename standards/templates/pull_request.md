## Ticket
<KEY> : <titre> · <lien du ticket>

## Résumé
<2 à 4 lignes : ce qui change et pourquoi, en langage métier.>

## Critères d'acceptation
| AC | Preuve (test ou fichier:ligne) | ✅ |
|---|---|---|
| AC1 : … | `chemin/du/test` | |

## Effets de bord et points d'attention
- <effet de bord, migration, configuration, compatibilité, ou « Aucun »>

## Tests
- Checks automatiques (`ticket2pr-checks`) : <résultat réel>
- Tests ajoutés ou modifiés : <fichiers>

## Décisions
- <lien vers `docs/adr/NNNN-….md`, ou « Aucune »>

## Review agent
Verdict : <APPROVE (n tour(s)) | non applicable>. Findings restants : <aucun | liste>.

## À regarder en priorité (review humaine)
- <les 1 à 3 endroits où une relecture humaine apporte le plus>

## Checklist
- [ ] Plan validé respecté, rien hors scope
- [ ] Un test par AC
- [ ] Checks verts (tests, lint, typecheck, CVE, secrets)
- [ ] Doc de la feature à jour
- [ ] ADR créé si choix structurant
- [ ] Aucune donnée réelle ni secret
