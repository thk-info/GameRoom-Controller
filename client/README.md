# Client Java Swing

> À venir : le code sera ajouté pendant l'implémentation.

C'est l'application de l'employé et du gérant. Elle se connecte uniquement au Serveur métier Java, sur le port TCP 5000.

Éléments prévus (partie 9.2 du dossier) :
- `GameRoomClient` : lancement de l'application ;
- `ServerConnection` : connexion au serveur et thread de lecture ;
- `PostesModel` : données du tableau des postes ;
- `MainWindow`, `LoginDialog`, `StartDialog`, `ExtendDialog`, `AdminPanel` : fenêtres et panneaux ;
- `ClientController` : actions de l'utilisateur.

Le code suit le principe modèle-vue-contrôleur. Les requêtes longues sont exécutées en arrière-plan (`SwingWorker`) pour que la fenêtre ne se fige pas.

Les maquettes des écrans figurent dans la partie 10 du dossier.

![Maquette](../docs/images/maquette-client.png)
