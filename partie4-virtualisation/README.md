# partie4-virtualisation

Voir l'arborescence dans le README principal. Aucun secret dans ce dossier.

## Inventaire des VM et politique de snapshots (Membre 1)

`AtlasLog_GRP01_Inventaire_VM.xlsx` :

| Onglet | Contenu |
|---|---|
| Inventaire VM | Relevé automatique daté (vmrun) de toutes les VM de l'hyperviseur du PC 1, projet et hors projet ; lignes à compléter par les propriétaires des PC 2 à 4 |
| Hyperviseurs | Version et mises à jour (PC 1 : VMware Workstation Pro 26H1u1, à jour depuis le 23/12/2026), RAM de l'hôte, règle des 50 % |
| Registre snapshots | Toutes les créations, suppressions et renommages d'instantanés |
| Politique snapshots | Objet, nommage `NN-description-GRP01`, rétention (3 maximum), personnes autorisées, risques |

## Segmentation de l'hyperviseur (PC 1)

| Réseau | Rôle | Adaptateur hôte | DHCP |
|---|---|---|---|
| VMnet1 | Management (`192.168.70.0/24`) | Oui (`192.168.70.1`, poste d'administration) | Oui |
| VMnet2 | Production (`10.100.0.0/27`) | Non | Non |
| VMnet3 | DMZ (`10.100.0.64/27`) | Non | Non |
| VMnet8 | NAT (uplink Internet) | Oui | Oui |

Test d'isolation : depuis un poste placé en production, le réseau de management est injoignable.
