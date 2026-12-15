# Matériel

Ce fichier recense le matériel prévu pour GameRoom Controller : ce qui vient du kit Arduino disponible, ce qui sera utilisé, et ce qui manque encore.

## Le kit disponible

Le kit est une boîte « Arduino UNO R3 – kit de démarrage RFID ». D'après les photos, il contient :

| Catégorie | Éléments |
|---|---|
| Carte | Arduino UNO R3 (compatible) et câble USB |
| Affichage | Écran LCD 1602 (avec un petit module, probablement un adaptateur I2C, à vérifier), afficheur 7 segments à 1 chiffre et à 4 chiffres, matrice de LED 8 × 8 |
| LED et son | LED rouges, jaunes et vertes, buzzer actif et buzzer passif |
| Commandes | Boutons-poussoirs, clavier matriciel 4 × 4, joystick, potentiomètre, télécommande et récepteur infrarouge |
| Identification | Lecteur RFID RC522, avec une carte et un badge |
| Capteurs | Température et humidité (DHT11), son, niveau d'eau, flamme, photorésistances, interrupteurs à bille |
| Actionneurs | Relais, servomoteur, moteur pas à pas avec sa carte ULN2003 |
| Divers | Module horloge temps réel, breadboard, alimentation de breadboard MB-102, fils de liaison, résistances, connecteur de pile 9 V |

La liste a été établie à partir des photos du kit : certains modules sont à confirmer en ouvrant la boîte.

## Ce que GameRoom Controller utilise

| Élément du kit | Utilisation dans le projet |
|---|---|
| Arduino UNO R3 | Objet connecté : décompte du temps et relais vers les postes |
| Écran LCD 1602 | Défilement des postes occupés et de leur temps restant ; affichage « Serveur absent » |
| LED rouge, jaune et verte | Voyant de chaque poste (voir la remarque plus bas) |
| Résistances (220 à 330 Ω) | Protection des LED |
| Breadboard et fils | Montage du prototype |
| Câble USB | Programmation et alimentation de l'Arduino |
| Buzzer (facultatif) | Signal sonore à 5 minutes de la fin, sur la broche D9 |

Les autres éléments du kit (RFID, clavier, moteurs, capteurs…) ne font pas partie du projet.

## Ce qui manque

| Élément | Pourquoi il est nécessaire | Statut |
|---|---|---|
| **Shield Ethernet W5100 ou W5500** (ou un module Ethernet équivalent) | L'architecture repose sur des connexions TCP/IP entre l'Arduino, le serveur (port 5001) et les agents (port 6000). Le kit n'en contient pas. | **À se procurer** |
| Câble RJ45 et un port libre sur un switch | Pour relier l'Arduino au réseau local | À prévoir |

Sans le shield Ethernet, l'Arduino ne peut pas communiquer avec le serveur et les agents comme le décrit le dossier. Toute autre solution, par exemple une liaison série par USB avec le PC serveur, changerait l'architecture : elle devrait d'abord être validée avec le client.

## Remarque sur les LED

Le dossier prévoit une **LED RGB par poste**, qui affiche :
- le vert quand le poste est libre ;
- le rouge quand il est occupé ;
- l'orange, obtenu par PWM, à 5 minutes de la fin ;
- aucune couleur (LED éteinte) quand l'agent ne répond pas.

Le kit ne semble pas contenir de LED RGB, mais il contient des LED **verte, jaune et rouge** séparées. Une solution simple consiste à utiliser trois LED par poste, la jaune remplaçant l'orange. Elle évite la PWM, mais elle demande trois broches par poste au lieu de deux.

Calcul des broches pour 3 postes avec le shield Ethernet, qui occupe D4 et D10 à D13 :

| Écran LCD | Broches qu'il occupe | Broches restantes pour les LED | Résultat |
|---|---|---|---|
| Branché directement | 6 | 7 | 9 LED nécessaires : cela ne suffit pas pour 3 postes |
| Avec l'adaptateur I2C | 2 (A4, A5) | 11 | Assez pour 3 postes × 3 LED |

Cette adaptation, des LED séparées au lieu d'une LED RGB, n'est pas encore reportée dans le dossier. Elle sera décidée une fois le matériel vérifié.
