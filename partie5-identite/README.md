# Partie 5 - Identité (AD) - GRP01

## Mesures appliquées (atl-dc-GRP01)
- Mot de passe : 12 caractères min., historique 12, 90 jours max. Verrouillage : 5 essais, 15 min.
- LmCompatibilityLevel = 5 (NTLMv1 désactivé), SMBv1 désactivé.
- Spooler désactivé, corbeille AD activée, MachineAccountQuota = 0.
- Comptes d'administration séparés (tiering).

## PingCastle (plus le score est bas, mieux c'est)
| Score | Avant | Après (27/12) |
|---|---|---|
| Global | 50 | 50 |
| Stale Objects | 25 | 21 |
| Privileged Accounts | 50 | 30 |
| Trust | 0 | 0 |
| Anomalies | 45 | 50 |

Limite : le scan « avant » a été fait après la politique de mots de passe. Le score global n'a pas baissé.

## Kerberoasting
- Avant : mot de passe du compte svc-web cassé avec John.
- Après : remplacé par le gMSA gmsa-web, svc-web désactivé, l'attaque rejouée échoue.
- Test de rejeu fait en RC4 (temporaire), puis chiffrement remis à 28.

## BloodHound
- Avant : test.user membre de Account Operators.
- Après : ce chemin n'existe plus.

## Fichiers
- Exports GPO, politique, groupes, comptes : `partie5-exports/`
- IAM cloud : [04-identite-rbac](../partie6-cloud-azure/04-identite-rbac/)
