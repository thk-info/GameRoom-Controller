# Protocole de communication – aide-mémoire

Ce fichier résume les messages définis dans la partie 8 du [dossier d'analyse et de conception](Dossier%20d'analyse%20et%20de%20conception.pdf).
C'est le dossier qui fait foi : en cas de différence, il faut se reporter à lui.

## Règles communes

- Chaque message est une ligne de texte ASCII terminée par `\n`.
- Les champs sont séparés par `#`. Le premier champ, en majuscules, donne le type du message.
- Taille maximale : 64 caractères sur les liaisons de l'Arduino, 512 entre le client et le serveur.
- `poste` s'écrit sur 2 chiffres (`03`). `00` signifie « aucun poste ».
- `session` est l'identifiant de la session dans la base ; `0` signifie « aucune session ».
- Les durées sont en secondes.
- `req` est le numéro de requête choisi par le serveur, de 1 à 9999. L'Arduino garde ses 8 dernières réponses : une commande renvoyée avec le même `req` n'est donc pas exécutée deux fois.

| Liaison | Port | Qui ouvre la connexion | Durée de la connexion |
|---|---|---|---|
| Client Java Swing → Serveur métier Java | TCP 5000 | Client | Permanente |
| Arduino → Serveur métier Java | TCP 5001 | Arduino | Permanente |
| Arduino → Agent Java | TCP 6000 | Arduino | Une connexion courte par commande |
| Serveur métier Java → MySQL | 3306 (JDBC) | Serveur | — |

Le Serveur métier Java ne communique jamais directement avec les Agents Java : tout passe par l'Arduino.

## Réponses

| Réponse | Sens | Signification |
|---|---|---|
| `ACK#req` | Arduino → serveur | Commande acceptée, l'Arduino a fait sa part |
| `DONE#req` | Arduino → serveur | L'agent a confirmé (UNLOCK, LOCK, STOP), toujours après le ACK |
| `NACK#req#code` | Arduino → serveur | Refus à la place du ACK, ou échec à la place du DONE (E08) |
| `OK#…` / `ERR#type#code` | Serveur → client | Réponse positive ou erreur |

## Client → serveur

| Requête | Réponse positive | Délai du client |
|---|---|---|
| `LOGIN#identifiant#motdepasse` | `OK#LOGIN#role#prenom` | 5 s |
| `POSTES` | lignes `POSTE#poste#nom#etat#session#reste#joueur`, puis `END#POSTES#n` | 5 s |
| `START#poste#duree[#nomJoueur]` | `OK#START#poste#session` | 20 s |
| `EXTEND#session#ajout` | `OK#EXTEND#session#reste` | 10 s |
| `STOP#session` | `OK#STOP#session` | 20 s |
| `HISTO#AAAA-MM-JJ` | lignes `SESSION#…`, puis `END#HISTO#n` | 5 s |
| `EVENTS#AAAA-MM-JJ` (gérant) | lignes `EVENT#heure#type#poste#session#employe#description`, puis `END#EVENTS#n` | 5 s |
| `EMP_ADD#identifiant#nom#prenom#role#motdepasse` (gérant) | `OK#EMP_ADD#id` | 5 s |
| `EMP_OFF#id` (gérant) | `OK#EMP_OFF#id` | 5 s |
| `POSTE_ADD#nom#ip#port` (gérant) | `OK#POSTE_ADD#poste` | 5 s |
| `POSTE_MAINT#poste#ON` ou `OFF` (gérant) | `OK#POSTE_MAINT#poste` | 5 s |
| `LOGOUT` | `OK#LOGOUT`, puis fermeture | 5 s |

Événements envoyés spontanément par le serveur : `EVT#TIME#poste#reste`, `EVT#ALERT#poste#reste`, `EVT#END#poste#session#motif`, `EVT#POSTE#poste#etat#session` et `EVT#INCIDENT#code#poste`.

## Serveur → Arduino

| Commande | Réponses |
|---|---|
| `CONFIG#req#poste#ip#port` | `ACK#req` ou `NACK#req#E11` |
| `START#req#poste#session#duree` | `ACK#req` ou `NACK#req#E04` / `E05` |
| `EXTEND#req#poste#session#ajout` | `ACK#req#reste` ou `NACK#req#E06` |
| `UNLOCK#req#poste#reste` | `ACK#req`, puis `DONE#req` ou `NACK#req#E08` |
| `LOCK#req#poste` | `ACK#req`, puis `DONE#req` ou `NACK#req#E08` |
| `STOP#req#poste#session` | `ACK#req`, puis `DONE#req` ou `NACK#req#E08` |
| `WELCOME`, `OK#TIME_UP#poste` | aucune |

## Arduino → serveur

| Message | Moment d'envoi |
|---|---|
| `HELLO` | À chaque connexion |
| `ALIVE` | Toutes les 10 s |
| `STATUS#poste#session#reste` | Toutes les 10 s pour chaque décompte actif |
| `TIME_UP#poste#session` | À la fin d'un décompte, répété toutes les 5 s jusqu'au `OK#TIME_UP` |
| `AGENT#poste#LOCKED` ou `UNLOCKED` | À la première réponse d'un agent, puis à chaque changement |
| `AGENT_DOWN#poste` | Après 3 interrogations `ETAT` sans réponse |

## Arduino → Agent Java

| Commande | Réponse de l'agent |
|---|---|
| `UNLOCK#poste#reste` | `DONE#UNLOCK#poste` |
| `LOCK#poste` | `DONE#LOCK#poste` |
| `ETAT#poste#reste` | `ETAT#poste#LOCKED` ou `ETAT#poste#UNLOCKED` |

## Codes d'erreur

| Code | Signification |
|---|---|
| E01 | Message mal formé ou valeur invalide |
| E02 | Client non authentifié |
| E03 | Droits insuffisants |
| E04 | Poste ou compte inconnu ; poste non configuré sur l'Arduino |
| E05 | Poste indisponible, ou décompte d'une autre session en cours |
| E06 | Session inconnue ou déjà terminée |
| E07 | Arduino déconnecté |
| E08 | Agent injoignable ou commande non confirmée |
| E09 | Identifiant ou mot de passe incorrect, ou compte désactivé |
| E10 | Délai de réponse dépassé |
| E11 | Configuration refusée |
| E12 | Valeur déjà utilisée |
