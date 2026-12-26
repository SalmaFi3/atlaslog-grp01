# Partie 6 — Cloud Microsoft Azure (GRP01)

Responsable : Salma Filahi (Membre 4). Abonnement Azure for Students, région **Spain Central** (France Central refusée par l'abonnement étudiant), groupe de ressources `rg-atlaslog-grp01`.

Azure remplace AWS, comme le cahier l'autorise. Correspondances : bucket → compte de stockage Blob, VPC / Security Groups → VNet / NSG, CloudTrail → Activity Log + Log Analytics, Secrets Manager → Key Vault, SCP → Azure Policy.

> Exports obtenus depuis la **vue JSON** du portail (lecture seule). Identifiants masqués : `<SUBSCRIPTION_ID>`, `<TENANT_ID>`, `<PRINCIPAL_ID>`, `<CLIENT_ID>`, `<WORKSPACE_ID>`, `<IP_PUBLIQUE_ADMIN>`. Aucune clé d'accès ni valeur de secret. Les captures et les exports Prowler complets sont dans le rapport et dans l'archive finale.

## Ressources

| Ressource | Nom | Fichier |
|---|---|---|
| Compte de stockage + conteneur privé | `atlaslogdocsgrp01` / `atlaslog-docs-grp01` | `01-stockage/stockage-atlaslogdocsgrp01.json` |
| Réseau virtuel | `vnet-atlaslog-grp01` (10.110.0.0/24) | `02-reseau/vnet.json` |
| Sous-réseau public + NSG | `snet-public-grp01` (10.110.0.0/26) / `nsg-public-grp01` | `02-reseau/nsg-public.json` |
| Sous-réseau privé + NSG | `snet-private-grp01` (10.110.0.64/26) / `nsg-private-grp01` | `02-reseau/nsg-private.json` |
| Workspace Log Analytics | `law-atlaslog-grp01` | `03-journalisation/law.json` |
| Alerte Activity Log | `alert-nsg-rule-change-grp01` → groupe d'actions `ag-atlaslog-grp01` | `03-journalisation/alerte-nsg.json` |
| Coffre de clés | `kv-atlaslog-grp01` | `05-key-vault/coffre-config.json` |
| Identités et rôles | comptes nominatifs, RBAC | `04-identite-rbac/README.md` |
| Audit | Prowler 5.49.0, Defender for Cloud | `06-prowler/resume-prowler.md` |

## Exigences du cahier → configuration

### Socle

| Exigence | Configuration (extrait des exports) | Objectif |
|---|---|---|
| Stockage privé | `allowBlobPublicAccess: false`, `publicNetworkAccess: Disabled`, pare-feu `defaultAction: Deny` | Confidentialité |
| Chiffrement | Clé gérée par le client `cmk-atlaslog-docs-grp01` dans `kv-atlaslog-grp01`, identité managée affectée par l'utilisateur ; HTTPS uniquement, TLS 1.2 minimum | Confidentialité |
| Accès restrictif | `allowSharedKeyAccess: false` (clés de compte désactivées, authentification Entra ID uniquement), `defaultToOAuthAuthentication: true`, `allowCrossTenantReplication: false` | Moindre privilège |
| Versioning | Activé sur le service Blob (réglage du service Blob, absent de la vue JSON du compte ; preuve par capture) | Intégrité, disponibilité |
| Sous-réseaux public / privé | 2 sous-réseaux /26, chacun avec son NSG ; `defaultOutboundAccess: false` | Segmentation |
| Aucun SSH/RDP depuis Internet | Public : 443 depuis Internet, 22 depuis 10.100.0.0/24 uniquement, **Deny 22/3389 depuis Internet** (4000). Privé : 5432 depuis le sous-réseau public, 22 depuis 10.100.0.0/24, **Deny tout en entrée** et **Deny Internet en sortie** | Moindre privilège |
| Journalisation de gestion | Activity Log envoyé vers `law-atlaslog-grp01` (rétention 30 jours, quota 0,1 Go/jour pour rester gratuit) | Traçabilité |
| Alerte testée | `alert-nsg-rule-change-grp01` : catégorie Administrative, `securityRules/write` réussi → e-mail ; 3 alertes de portée abonnement ajoutées (écriture / suppression de NSG, suppression d'attribution de stratégie) | Traçabilité |

### Challenge

| Exigence | Configuration | Objectif |
|---|---|---|
| Secrets externalisés | `kv-atlaslog-grp01` : autorisation **RBAC** (`enableRbacAuthorization: true`, aucune stratégie d'accès), suppression réversible 7 jours + **protection contre la purge**, pare-feu `Deny` sans IP autorisée hors administration (accès juste-à-temps), journalisation AuditEvent | Confidentialité, traçabilité |
| Prowler : HIGH initiaux remédiés | 14 HIGH sur 18 corrigés, 4 justifiés (voir `06-prowler/`) | Amélioration mesurée |

## Écarts justifiés

| Constat | Justification |
|---|---|
| Pas de point de terminaison privé (stockage, coffre) | Facturé à l'heure ; compensé par accès réseau public désactivé ou pare-feu `Deny`, RBAC et journalisation (cahier §8 : rester dans les limites gratuites) |
| Stockage LRS, pas de géo-redondance | Coût ; données de test |
| Pas de chiffrement d'infrastructure (double chiffrement) | Réglage possible seulement à la création du compte ; la CMK couvre l'exigence de chiffrement |
| `ipRules` du stockage contient encore une adresse | Règle inactive : `publicNetworkAccess: Disabled` bloque tout accès public. À supprimer lors du nettoyage |
| Log Analytics : accès public en ingestion et en requête | Nécessaire sans point de terminaison privé ; accès limité par RBAC (`enableLogAccessUsingOnlyResourcePermissions: true`) |

## Fin de projet

Supprimer le groupe de ressources `rg-atlaslog-grp01` (et les ressources `NetworkWatcherRG`) après la soutenance, après avoir vérifié qu'aucune donnée n'est à conserver.
