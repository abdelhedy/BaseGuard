-- =====================================================================
--  Projet 4 : Test d'intégration avec une base de données
--  Script 2/2 : remise à zéro + données de test
--  Peut être relancé autant de fois que nécessaire :
--    - dans phpMyAdmin
--    - ou depuis Robot Framework (Test Setup) avec
--      Execute Sql Script    ${CURDIR}/../sql/02_donnees.sql
-- =====================================================================

-- Suppression dans l'ordre enfant -> parent (pas de TRUNCATE :
-- MySQL refuse TRUNCATE sur une table référencée par une clé étrangère)
DELETE FROM ligne_commande;
DELETE FROM commande;
DELETE FROM produit;
DELETE FROM client;

-- Les compteurs AUTO_INCREMENT repartent à 1
ALTER TABLE ligne_commande AUTO_INCREMENT = 1;
ALTER TABLE commande       AUTO_INCREMENT = 1;
ALTER TABLE produit        AUTO_INCREMENT = 1;
ALTER TABLE client         AUTO_INCREMENT = 1;

-- Clients (le client 4 n'a aucune commande)
INSERT INTO client (id_client, nom, prenom, email, telephone) VALUES
    (1, 'Ben Ali',   'Sami',    'sami.benali@mail.tn',    '22111222'),
    (2, 'Trabelsi',  'Amira',   'amira.trabelsi@mail.tn', '55333444'),
    (3, 'Abdelhedi', 'Yasmine', 'yasmine.abdelhedi@mail.tn', '98555666'),
    (4, 'Mansour',   'Lina',    'lina.mansour@mail.tn',   NULL);

-- Produits (stock initial)
INSERT INTO produit (id_produit, libelle, prix, stock) VALUES
    (1, 'Clavier',       45.00,  50),
    (2, 'Souris',        25.00, 100),
    (3, 'Ecran 24 pouces', 320.00, 20),
    (4, 'Casque audio',  80.00,  30),
    (5, 'Cle USB 32 Go', 15.00, 200);

-- Commandes (montant_total = 0 au départ, calculé par le trigger)
INSERT INTO commande (id_commande, id_client, statut) VALUES
    (1, 1, 'validee'),
    (2, 1, 'en_cours'),
    (3, 2, 'validee');

-- Lignes de commande
INSERT INTO ligne_commande (id_commande, id_produit, quantite, prix_unitaire) VALUES
    (1, 1, 2,  45.00),
    (1, 2, 1,  25.00),
    (2, 3, 1, 320.00),
    (3, 5, 4,  15.00),
    (3, 4, 1,  80.00);

-- ---------------------------------------------------------------------
-- Valeurs attendues après ce script (utiles pour les assertions) :
--   client         : 4 lignes
--   commande       : 3 lignes   (client 1 : 2 commandes, client 2 : 1)
--   ligne_commande : 5 lignes
--   montant_total  : commande 1 = 115.00 | commande 2 = 320.00 | commande 3 = 140.00
--   stock          : Clavier 48 | Souris 99 | Ecran 19 | Casque 29 | Cle USB 196
-- ---------------------------------------------------------------------
