# Programme de l'Arduino

> À venir : le code sera ajouté pendant l'implémentation.

Matériel : Arduino UNO, shield Ethernet (W5100 ou W5500, **absent du kit, à se procurer**), un voyant par poste et un écran LCD 1602. Voir [docs/materiel.md](../docs/materiel.md) : le kit contient des LED rouges, jaunes et vertes plutôt qu'une LED RGB.

Rôle de l'Arduino :
- se connecter au serveur sur le port **5001** et garder la connexion ouverte ;
- décompter le temps de chaque poste ;
- relayer `UNLOCK` et `LOCK` vers les agents (port 6000, une connexion courte par commande) ;
- interroger chaque agent toutes les 10 secondes.

Principes de programmation retenus (parties 5.5, 5.6 et 6.8 du dossier) :
- une boucle principale sans `delay()`, avec toutes les temporisations sur `millis()` ;
- une connexion vers un agent limitée à 300 ms, et un échange suivi par une petite machine à états ;
- pas de classe `String`, des textes constants placés en mémoire flash avec `F()`, uniquement des tampons de taille fixe ;
- `MAX_POSTES = 8`, à confirmer par le rapport de compilation (2 048 octets de RAM).

Câblage prévu dans le dossier (LED RGB) : LED1 R D2 / V D3, LED2 R D7 / V D5, LED3 R D8 / V D6 ; LCD RS A0, E A1, D4 à D7 sur A2 à A5.
