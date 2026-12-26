# Audit Prowler et Defender for Cloud — GRP01

Outil : Prowler 5.49.0 (Azure), exécuté depuis Cloud Shell avec le compte quotidien `salma.filahi`.
Exports complets (`.zip`, HTML, CSV) : dans l'archive finale, hors dépôt (ils contiennent l'ID d'abonnement).

## Avant / après

| | Scan initial (14/11/2026) | Scan final (12/12/2026) |
|---|---|---|
| CRITICAL | 0 | 0 |
| HIGH | 18 | 21 |
| MEDIUM | 23 | 19 |
| LOW | 2 | 2 |

Le nombre de HIGH augmente parce que de nouveaux contrôles sont apparus après le premier scan (13 plans Defender payants notamment). **Aucun des 14 HIGH initiaux corrigés ne réapparaît.**

## Les 18 HIGH initiaux

| Service | Corrigés | Justifiés |
|---|---|---|
| storage | 4/4 | — |
| network | 2/3 | `network_watcher_enabled` : 65 régions exigées, 5 autorisées par l'abonnement |
| monitor | 3/3 | — |
| entra | 3/5 | 2 « MFA » du compte Propriétaire (compte Microsoft personnel, MFA portée par le jeton : faux positif) |
| defender | 1/2 | IoT Hub : aucune ressource IoT Hub |
| iam | 1/1 | — |
| **Total** | **14** | **4** |

## HIGH apparus après le scan initial (justifiés)

- 13 plans Defender payants : environ 15 $/mois pour les ressources présentes, au-delà du crédit étudiant (cahier §8).
- Agent Log Analytics sur les VM : agent retiré par Microsoft, aucune VM Azure.
- MFA du compte d'administration : faux positif lié à la licence (lecture des méthodes MFA réservée à Entra ID P1/P2).
- `keyvault_key_rotation_enabled` : faux négatif (pare-feu du coffre) ; stratégie de rotation vérifiée au portail.
- `keyvault_private_endpoints` : point de terminaison privé facturé à l'heure.

## Defender for Cloud

Secure Score : **50 %** (17/11) → **69 %** (12/12), 0 recommandation critique, 0 chemin d'attaque.
