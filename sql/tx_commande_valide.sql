-- Transaction valide : une commande + 2 lignes (tout doit être enregistré)
INSERT INTO commande (id_commande, id_client, statut) VALUES (10, 3, 'en_cours');
INSERT INTO ligne_commande (id_commande, id_produit, quantite, prix_unitaire) VALUES (10, 1, 3, 45.00);
INSERT INTO ligne_commande (id_commande, id_produit, quantite, prix_unitaire) VALUES (10, 2, 2, 25.00);
