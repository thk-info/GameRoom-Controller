# GameRoom Controller

Gestion automatisée du temps de jeu dans une salle de jeux vidéo : l'employé démarre une session depuis une application, un objet connecté (Arduino) décompte le temps de chaque poste, le joueur est prévenu 5 minutes avant la fin, puis le poste se bloque automatiquement. Chaque action est enregistrée dans une base de données.

> **État du projet : conception terminée, développement à venir.**
> Le dépôt contient pour l'instant le dossier d'analyse et de conception, les diagrammes UML et le script de la base de données. Le code du serveur, du client, de l'agent et de l'Arduino sera ajouté au fil de l'implémentation.

Projet réalisé par **Himad TOURE** dans le cadre de la SAE 33 du BUT Réseaux & Télécommunications (2e année, parcours Cybersécurité).

## Le problème

Dans une salle de jeux, l'employé note à la main les heures de début et surveille les fins de session. Cette surveillance manuelle produit des oublis, des dépassements non facturés et des désaccords avec les joueurs, et elle ne laisse aucune trace exploitable.

## Architecture

![Architecture de GameRoom Controller](docs/images/architecture.png)

| Composant | Rôle |
|---|---|
| **Client Java Swing** | Interface de l'employé et du gérant : état des postes, démarrage, prolongation et arrêt des sessions, historique, administration |
| **Serveur métier Java** | Prend toutes les décisions, applique les règles et est le seul composant à accéder à la base |
| **Arduino UNO + shield Ethernet** | Décompte le temps de chaque poste, relaie les ordres de blocage et de déblocage vers les postes, affiche l'état sur des LED et un écran LCD 1602 ([matériel](docs/materiel.md)) |
| **Agent Java** (un par poste de jeu) | Affiche l'écran de blocage, le compteur et l'alerte des 5 minutes |
| **Base de données MySQL** | Employés, postes, sessions, prolongations et journal des événements |

Règle d'architecture : le serveur ne parle **jamais** directement aux agents. Toutes ses commandes vers les postes passent par l'Arduino.

## Fonctionnalités prévues

- Connexion des employés et du gérant, avec des mots de passe stockés sous forme d'empreinte PBKDF2.
- Tableau des postes en temps réel : disponible, occupé, hors ligne, en maintenance, à vérifier.
- Démarrage, prolongation et arrêt d'une session. Une session ne passe « en cours » qu'après deux confirmations : celle de l'Arduino et celle de l'agent.
- Alerte au joueur 5 minutes avant la fin, puis blocage automatique du poste.
- Historique des sessions et journal des événements, avec l'auteur de chaque action.
- Administration des comptes et des postes (gérant).
- Comportement prévu pour chaque panne : serveur, Arduino ou agent arrêtés, redémarrages.

![Maquette de la fenêtre principale](docs/images/maquette-client.png)

## Technologies

Java (sockets TCP, threads, Swing, JDBC) · C pour Arduino · MySQL 8.0.16 ou plus · protocole textuel sur TCP/IP · UML (PlantUML)

## Contenu du dépôt

```
GameRoom-Controller/
├── docs/
│   ├── Dossier d'analyse et de conception.pdf   dossier complet (68 pages)
│   ├── protocole.md                             aide-mémoire des messages
│   ├── materiel.md                              matériel utilisé et à prévoir
│   ├── images/                                  figures utilisées dans ce README
│   └── uml/                                     sources PlantUML (.puml) et images
├── bdd/
│   └── gameroom.sql                             création de la base (6 tables, contraintes)
├── serveur/                                     Serveur métier Java (à venir)
├── client/                                      Client Java Swing (à venir)
├── agent/                                       Agent Java des postes (à venir)
└── arduino/                                     programme de l'Arduino (à venir)
```

## Documentation

- **[Dossier d'analyse et de conception](docs/Dossier%20d'analyse%20et%20de%20conception.pdf)** :
  - besoins, acteurs et cas d'utilisation détaillés ;
  - cahier des charges et architecture ;
  - choix techniques ;
  - diagrammes d'états et de séquence ;
  - protocoles ;
  - base de données ;
  - hypothèses et limites.
- **[Aide-mémoire du protocole](docs/protocole.md)** : tous les messages et les codes d'erreur.
- **[Matériel](docs/materiel.md)** : le kit Arduino utilisé, les composants retenus et ce qui manque (shield Ethernet).
- **[Diagrammes UML](docs/uml/)** : sources modifiables avec PlantUML.

## Base de données

Le script `bdd/gameroom.sql` crée la base `gameroom` (MySQL 8.0.16 ou plus, pour les contraintes CHECK). Il a été testé sur MariaDB ; il reste à le rejouer sur MySQL.

```bash
mysql -u root -p < bdd/gameroom.sql
```

Le compte applicatif `gameroom_app`, qui n'a que les droits SELECT, INSERT et UPDATE, est prévu en fin de script. Ses lignes sont en commentaire : il faut choisir un vrai mot de passe avant de les exécuter.

## Feuille de route

- [x] Analyse des besoins et cas d'utilisation
- [x] Conception : architecture, protocoles, base de données, UML, maquettes
- [ ] Se procurer le shield Ethernet et vérifier le matériel
- [ ] Serveur métier Java
- [ ] Client Java Swing
- [ ] Agent Java
- [ ] Programme Arduino
- [ ] Tests d'intégration et captures d'écran

## Limites connues

- L'écran de blocage est applicatif : un utilisateur averti peut le contourner.
- Les échanges réseau ne sont pas chiffrés.
- Un seul Arduino gère tous les postes.

Le détail des limites et des pistes d'amélioration est donné dans la partie 12 du dossier.

## Auteur

Himad TOURE, étudiant en BUT Réseaux & Télécommunications, parcours Cybersécurité.

La rédaction du dossier et la réalisation des schémas ont été conduites avec l'assistance de l'outil d'intelligence artificielle Claude (Anthropic). Le besoin, les choix fonctionnels et l'architecture sont ceux de l'auteur.
