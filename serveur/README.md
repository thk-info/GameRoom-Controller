# Serveur métier Java

> À venir : le code sera ajouté pendant l'implémentation.

Le serveur prend toutes les décisions et il est le seul composant à accéder à la base MySQL.

- Il écoute les clients sur le port TCP **5000** et l'Arduino sur le port TCP **5001**.
- Il accède à la base par JDBC (`jdbc:mysql://127.0.0.1:3306/gameroom`), avec le compte `gameroom_app`.

Classes prévues (partie 9.1 du dossier) :

| Classe | Rôle |
|---|---|
| `GameRoomServer` | Démarre le serveur, ouvre les ports 5000 et 5001 |
| `ClientHandler` | Un thread par client : lecture des requêtes, droits, réponses OK/ERR |
| `SessionManager` | Règles métier : démarrer, prolonger, arrêter, fin du temps, reprise après panne |
| `ArduinoLink` | Liaison avec l'Arduino : numéros de requête, attente des ACK et DONE, HELLO, STATUS, TIME_UP, AGENT |
| `GameRoomDatabaseManager` | Seule classe qui exécute du SQL : requêtes préparées, transactions, PBKDF2, journalisation |
| `Authentificateur`, `DiffuseurEvenements` | Interfaces |
| `ProtocoleException` et ses sous-classes | Exceptions qui portent un code du protocole (E05, E10…) |

Configuration : copier `config.properties.example` en `config.properties`. Ce fichier n'est pas versionné, car il contient le mot de passe de la base.
