-- =====================================================================
--  Projet 4 : Test d'intégration avec une base de données
--  Script 1/2 : création de la base, des tables et des triggers
--  À importer une seule fois dans phpMyAdmin (onglet SQL ou Importer)
--  Compatible MySQL 5.7 / 8.x et MariaDB
--
--  Les règles "prix > 0", "stock >= 0" et "quantite > 0" sont vérifiées
--  par des triggers (et non par des CHECK) : ça fonctionne sur toutes les
--  versions de MySQL et l'éditeur SQL de phpMyAdmin les accepte.
-- =====================================================================

DROP DATABASE IF EXISTS gestion_commandes;
CREATE DATABASE gestion_commandes CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE gestion_commandes;

-- ---------------------------------------------------------------------
-- Table CLIENT
-- ---------------------------------------------------------------------
CREATE TABLE client (
    id_client        INT NOT NULL AUTO_INCREMENT,
    nom              VARCHAR(50)  NOT NULL,
    prenom           VARCHAR(50)  NOT NULL,
    email            VARCHAR(100) NOT NULL,
    telephone        VARCHAR(20)  DEFAULT NULL,
    date_inscription DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_client),
    UNIQUE KEY uq_client_email (email)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Table PRODUIT
-- ---------------------------------------------------------------------
CREATE TABLE produit (
    id_produit INT NOT NULL AUTO_INCREMENT,
    libelle    VARCHAR(100)  NOT NULL,
    prix       DECIMAL(10,2) NOT NULL,
    stock      INT           NOT NULL DEFAULT 0,
    PRIMARY KEY (id_produit)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Table COMMANDE
--   Un client ne peut pas être supprimé s'il a des commandes (RESTRICT)
--   montant_total est mis à jour automatiquement par un trigger
-- ---------------------------------------------------------------------
CREATE TABLE commande (
    id_commande   INT NOT NULL AUTO_INCREMENT,
    id_client     INT           NOT NULL,
    date_commande DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    statut        ENUM('en_cours', 'validee', 'annulee') NOT NULL DEFAULT 'en_cours',
    montant_total DECIMAL(10,2) NOT NULL DEFAULT 0,
    PRIMARY KEY (id_commande),
    KEY idx_commande_client (id_client)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Table LIGNE_COMMANDE
-- ---------------------------------------------------------------------
CREATE TABLE ligne_commande (
    id_ligne      INT NOT NULL AUTO_INCREMENT,
    id_commande   INT           NOT NULL,
    id_produit    INT           NOT NULL,
    quantite      INT           NOT NULL,
    prix_unitaire DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_ligne),
    UNIQUE KEY uq_ligne_produit (id_commande, id_produit),
    KEY idx_ligne_produit (id_produit)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Clés étrangères
--   Supprimer une commande supprime ses lignes (CASCADE)
--   Un client ou un produit déjà utilisé ne peut pas être supprimé (RESTRICT)
-- ---------------------------------------------------------------------
ALTER TABLE commande
    ADD CONSTRAINT fk_commande_client FOREIGN KEY (id_client)
        REFERENCES client (id_client) ON DELETE RESTRICT;

ALTER TABLE ligne_commande
    ADD CONSTRAINT fk_ligne_commande FOREIGN KEY (id_commande)
        REFERENCES commande (id_commande) ON DELETE CASCADE,
    ADD CONSTRAINT fk_ligne_produit FOREIGN KEY (id_produit)
        REFERENCES produit (id_produit) ON DELETE RESTRICT;

-- ---------------------------------------------------------------------
-- Triggers
-- ---------------------------------------------------------------------
DELIMITER $$

-- PRODUIT : prix > 0 et stock >= 0 (insertion)
CREATE TRIGGER trg_produit_verif_insert
BEFORE INSERT ON produit
FOR EACH ROW
BEGIN
    IF NEW.prix <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Le prix doit etre superieur a 0';
    END IF;
    IF NEW.stock < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Le stock ne peut pas etre negatif';
    END IF;
END$$

-- PRODUIT : prix > 0 et stock >= 0 (modification)
CREATE TRIGGER trg_produit_verif_update
BEFORE UPDATE ON produit
FOR EACH ROW
BEGIN
    IF NEW.prix <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Le prix doit etre superieur a 0';
    END IF;
    IF NEW.stock < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Le stock ne peut pas etre negatif';
    END IF;
END$$

-- LIGNE_COMMANDE : quantite > 0, prix_unitaire > 0 et stock suffisant
CREATE TRIGGER trg_ligne_verif_insert
BEFORE INSERT ON ligne_commande
FOR EACH ROW
BEGIN
    DECLARE v_stock INT;

    IF NEW.quantite <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La quantite doit etre superieure a 0';
    END IF;
    IF NEW.prix_unitaire <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Le prix unitaire doit etre superieur a 0';
    END IF;

    SELECT stock INTO v_stock FROM produit WHERE id_produit = NEW.id_produit;
    IF v_stock IS NOT NULL AND NEW.quantite > v_stock THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuffisant';
    END IF;
END$$

-- LIGNE_COMMANDE : après chaque ligne, on diminue le stock
-- et on met à jour le total de la commande
CREATE TRIGGER trg_ligne_maj_stock_total
AFTER INSERT ON ligne_commande
FOR EACH ROW
BEGIN
    UPDATE produit
       SET stock = stock - NEW.quantite
     WHERE id_produit = NEW.id_produit;

    UPDATE commande
       SET montant_total = montant_total + NEW.quantite * NEW.prix_unitaire
     WHERE id_commande = NEW.id_commande;
END$$

DELIMITER ;
