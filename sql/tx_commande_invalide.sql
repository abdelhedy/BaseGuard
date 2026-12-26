-- Transaction invalide : la 2ème ligne dépasse le stock de l'écran (19)
-- => erreur "Stock insuffisant" => rien ne doit rester (ni la commande, ni la 1ère ligne)
INSERT INTO commande (id_commande, id_client, statut) VALUES (11, 3, 'en_cours');
INSERT INTO ligne_commande (id_commande, id_produit, quantite, prix_unitaire) VALUES (11, 1, 3, 45.00);
INSERT INTO ligne_commande (id_commande, id_produit, quantite, prix_unitaire) VALUES (11, 3, 500, 320.00);
