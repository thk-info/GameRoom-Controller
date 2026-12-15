-- =====================================================================
--  GameRoom Controller - SAE 33
--  Script de creation de la base MySQL - version 4
--  Prerequis : MySQL 8.0.16 ou plus recent (les contraintes CHECK
--  ne sont appliquees qu'a partir de cette version).
-- =====================================================================
--  Version 4 : evenement.id_employe ajoute (auteur d'une action manuelle,
--  NULL pour un evenement automatique) pour tracer qui a fait quoi.
--  Version 3 : seul le format du mot de passe change (PBKDF2, voir
--  employe.mot_de_passe_hash) ; la structure est identique a la version 2.
--  Changements de la version 2 par rapport a la version 1 :
--   - controleur.port supprime (c'est l'Arduino qui se connecte au
--     serveur sur le port 5001 : l'Arduino n'ecoute sur aucun port).
--   - session_jeu.motif_fin ajoute (FIN_NORMALE / ARRET_MANUEL),
--     obligatoire si et seulement si la session est TERMINEE.
--   - evenement.type_evenement devient un ENUM (valeurs controlees),
--     avec deux types pour l'etat A_VERIFIER.
--   - Index ajoute pour l'historique d'un employe.
-- =====================================================================
--  Regles assurees par le serveur Java (pas par ce script) :
--   R1. Une seule session EN_ATTENTE ou EN_COURS par poste :
--         START TRANSACTION;
--         SELECT etat FROM poste WHERE id_poste = ? FOR UPDATE;
--         -- refuser (E05) si etat <> 'DISPONIBLE'
--         SELECT COUNT(*) FROM session_jeu
--           WHERE id_poste = ? AND statut IN ('EN_ATTENTE','EN_COURS');
--         -- si 0 : INSERT de la session (EN_ATTENTE) puis COMMIT
--         -- sinon : ROLLBACK et erreur E05
--   R2. EN_ATTENTE -> EN_COURS seulement apres ACK de l'Arduino (START)
--       puis DONE de l'agent (UNLOCK). date_debut et date_fin_prevue
--       sont alors recalees sur l'heure de confirmation.
--   R3. Une prolongation (INSERT prolongation + mise a jour de
--       duree_totale_sec et date_fin_prevue) se fait dans UNE transaction.
--   R4. Fin de session : statut, motif_fin, date_fin_reelle, poste.etat
--       et l'evenement sont ecrits dans UNE transaction.
--         - fin du temps          -> TERMINEE + FIN_NORMALE
--         - arret par l'employe   -> TERMINEE + ARRET_MANUEL
--         - echec avant EN_COURS  -> ANNULEE  (motif_fin NULL)
--   R5. Au demarrage du serveur, les sessions restees EN_ATTENTE
--       passent ANNULEE et leur poste passe A_VERIFIER.
--   R6. Un poste A_VERIFIER redevient DISPONIBLE seulement si l'agent
--       repond LOCKED et qu'aucune session EN_ATTENTE ou EN_COURS
--       n'existe pour ce poste.
--   R7. Le serveur Java est le seul a se connecter a la base, avec le
--       compte dedie cree en fin de script.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS gameroom
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE gameroom;

-- ---------------------------------------------------------------------
-- 1. Employes : comptes de l'application Java (client Swing)
-- ---------------------------------------------------------------------
CREATE TABLE employe (
    id_employe        INT AUTO_INCREMENT PRIMARY KEY,
    nom               VARCHAR(100) NOT NULL,
    prenom            VARCHAR(100) NOT NULL,
    identifiant       VARCHAR(50)  NOT NULL UNIQUE,
    mot_de_passe_hash VARCHAR(255) NOT NULL,      -- "iterations$sel$empreinte" (PBKDF2WithHmacSHA256,
                                                  -- 100000 iterations, sel de 16 octets, Base64), jamais en clair
    role              ENUM('EMPLOYE','GERANT') NOT NULL DEFAULT 'EMPLOYE',
    actif             BOOLEAN NOT NULL DEFAULT TRUE  -- FALSE = compte desactive (EMP_OFF)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2. Controleurs : l'Arduino central
--    Le serveur n'accepte une connexion Arduino que depuis adresse_ip.
-- ---------------------------------------------------------------------
CREATE TABLE controleur (
    id_controleur INT AUTO_INCREMENT PRIMARY KEY,
    nom           VARCHAR(50) NOT NULL,
    adresse_ip    VARCHAR(45) NOT NULL UNIQUE,
    etat          ENUM('EN_LIGNE','HORS_LIGNE') NOT NULL DEFAULT 'HORS_LIGNE',
    date_ajout    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 3. Postes de jeu
--    adresse_ip + port_agent sont envoyes a l'Arduino par CONFIG.
-- ---------------------------------------------------------------------
CREATE TABLE poste (
    id_poste      INT AUTO_INCREMENT PRIMARY KEY,   -- numero du poste dans le protocole (03)
    nom           VARCHAR(50) NOT NULL UNIQUE,      -- ex. PC-03
    adresse_ip    VARCHAR(45) NOT NULL UNIQUE,
    port_agent    INT NOT NULL DEFAULT 6000,
    id_controleur INT NOT NULL,
    etat          ENUM('DISPONIBLE','OCCUPE','HORS_LIGNE','EN_MAINTENANCE','A_VERIFIER')
                  NOT NULL DEFAULT 'HORS_LIGNE',   -- HORS_LIGNE tant que l'agent n'a pas repondu

    CONSTRAINT fk_poste_controleur
        FOREIGN KEY (id_controleur) REFERENCES controleur(id_controleur),
    -- id_poste doit rester <= 99 (2 chiffres dans le protocole) : verifie par
    -- le serveur a l'ajout (MySQL interdit un CHECK sur une colonne AUTO_INCREMENT)
    CONSTRAINT chk_poste_port   CHECK (port_agent BETWEEN 1 AND 65535)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 4. Sessions de jeu
-- ---------------------------------------------------------------------
CREATE TABLE session_jeu (
    id_session         INT AUTO_INCREMENT PRIMARY KEY,
    id_poste           INT NOT NULL,
    id_employe         INT NOT NULL,                   -- employe ayant lance la session
    nom_joueur         VARCHAR(100),                   -- facultatif
    date_debut         DATETIME NOT NULL,              -- recalee au passage EN_COURS (R2)
    date_fin_prevue    DATETIME NOT NULL,              -- reference apres une panne
    date_fin_reelle    DATETIME,                       -- NULL tant que la session n'est pas finie
    duree_initiale_sec INT NOT NULL,
    duree_totale_sec   INT NOT NULL,                   -- initiale + prolongations
    statut             ENUM('EN_ATTENTE','EN_COURS','TERMINEE','ANNULEE')
                       NOT NULL DEFAULT 'EN_ATTENTE',
    motif_fin          ENUM('FIN_NORMALE','ARRET_MANUEL') NULL,

    CONSTRAINT fk_session_poste
        FOREIGN KEY (id_poste) REFERENCES poste(id_poste),
    CONSTRAINT fk_session_employe
        FOREIGN KEY (id_employe) REFERENCES employe(id_employe),
    CONSTRAINT chk_session_durees
        CHECK (duree_initiale_sec > 0 AND duree_totale_sec >= duree_initiale_sec),
    CONSTRAINT chk_session_dates
        CHECK (date_fin_prevue > date_debut
               AND (date_fin_reelle IS NULL OR date_fin_reelle >= date_debut)),
    -- motif_fin renseigne si et seulement si la session est TERMINEE
    CONSTRAINT chk_session_motif
        CHECK ((statut = 'TERMINEE') = (motif_fin IS NOT NULL)),
    -- date_fin_reelle renseignee si et seulement si la session est finie
    CONSTRAINT chk_session_fin
        CHECK ((statut IN ('TERMINEE','ANNULEE')) = (date_fin_reelle IS NOT NULL)),

    INDEX idx_session_poste_statut (id_poste, statut),   -- regle R1
    INDEX idx_session_date_debut (date_debut),           -- HISTO par date
    INDEX idx_session_employe_date (id_employe, date_debut)  -- HISTO d'un employe
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 5. Prolongations
-- ---------------------------------------------------------------------
CREATE TABLE prolongation (
    id_prolongation   INT AUTO_INCREMENT PRIMARY KEY,
    id_session        INT NOT NULL,
    date_prolongation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    duree_ajoutee_sec INT NOT NULL,
    id_employe        INT NOT NULL,                    -- employe ayant ajoute le temps

    CONSTRAINT fk_prolongation_session
        FOREIGN KEY (id_session) REFERENCES session_jeu(id_session),
    CONSTRAINT fk_prolongation_employe
        FOREIGN KEY (id_employe) REFERENCES employe(id_employe),
    CONSTRAINT chk_prolongation_duree CHECK (duree_ajoutee_sec > 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 6. Evenements : historique des sessions, des postes et de l'Arduino
--    Au moins un des trois liens doit etre renseigne.
-- ---------------------------------------------------------------------
CREATE TABLE evenement (
    id_evenement   INT AUTO_INCREMENT PRIMARY KEY,
    id_session     INT NULL,
    id_poste       INT NULL,
    id_controleur  INT NULL,
    id_employe     INT NULL,                 -- auteur (NULL si automatique)
    date_evenement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    type_evenement ENUM(
        'SESSION_DEMARREE', 'ALERTE_5_MIN', 'PROLONGATION',
        'SESSION_ARRETEE', 'SESSION_ANNULEE', 'TEMPS_ECOULE',
        'ORDRE_VERROUILLAGE', 'VERROUILLAGE_CONFIRME',
        'ORDRE_DEVERROUILLAGE', 'DEVERROUILLAGE_CONFIRME',
        'ERREUR_VERROUILLAGE', 'ERREUR_DEVERROUILLAGE',
        'ARDUINO_CONNECTE', 'ARDUINO_DECONNECTE',
        'POSTE_HORS_LIGNE', 'POSTE_A_VERIFIER', 'POSTE_REMIS_DISPONIBLE',
        'ERREUR_COMMUNICATION'
    ) NOT NULL,
    description    VARCHAR(255),

    CONSTRAINT fk_evenement_session
        FOREIGN KEY (id_session) REFERENCES session_jeu(id_session),
    CONSTRAINT fk_evenement_poste
        FOREIGN KEY (id_poste) REFERENCES poste(id_poste),
    CONSTRAINT fk_evenement_controleur
        FOREIGN KEY (id_controleur) REFERENCES controleur(id_controleur),
    CONSTRAINT fk_evenement_employe
        FOREIGN KEY (id_employe) REFERENCES employe(id_employe),
    CONSTRAINT chk_evenement_lien
        CHECK (id_session IS NOT NULL OR id_poste IS NOT NULL OR id_controleur IS NOT NULL),

    INDEX idx_evenement_date (date_evenement)          -- EVENTS par date
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 7. Compte MySQL dedie au serveur Java (regle R7)
--    A executer en tant qu'administrateur, apres avoir choisi un vrai
--    mot de passe. Le serveur Java se connecte avec :
--    jdbc:mysql://127.0.0.1:3306/gameroom  (utilisateur gameroom_app)
-- ---------------------------------------------------------------------
-- CREATE USER 'gameroom_app'@'localhost' IDENTIFIED BY 'a_changer';
-- GRANT SELECT, INSERT, UPDATE ON gameroom.* TO 'gameroom_app'@'localhost';
