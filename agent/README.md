# Agent Java (un par poste de jeu)

> À venir : le code sera ajouté pendant l'implémentation.

L'agent fonctionne sur chaque PC de jeu.
- Il affiche l'écran de blocage dès son démarrage, puis le retire seulement sur un ordre `UNLOCK`.
- Pendant une session, il affiche le compteur du temps restant et l'alerte des 5 minutes.
- Il écoute sur le port TCP **6000** et n'accepte les commandes que de l'adresse IP de l'Arduino.

Éléments prévus :
- `AgentMain` : lancement ;
- `AgentConfig` : lecture de `agent.properties` ;
- `AgentServer` : écoute sur le port 6000 et filtrage de l'adresse de l'Arduino ;
- `LockScreen` : écran de blocage ;
- `CounterWindow` : compteur et alerte.

Configuration : copier `agent.properties.example` en `agent.properties` sur chaque poste.

![Maquette de l'agent](../docs/images/maquette-agent.png)
