<?php
require 'includes/config.php';
$titre = 'Accueil - Gestion des commandes';

$nb_clients   = $pdo->query('SELECT COUNT(*) FROM client')->fetchColumn();
$nb_produits  = $pdo->query('SELECT COUNT(*) FROM produit')->fetchColumn();
$nb_commandes = $pdo->query('SELECT COUNT(*) FROM commande')->fetchColumn();
$ca           = $pdo->query('SELECT COALESCE(SUM(montant_total), 0) FROM commande')->fetchColumn();

require 'includes/header.php';
?>
<h1>Tableau de bord</h1>
<p class="sous-titre">Application de démonstration connectée à la base <strong>gestion_commandes</strong>.</p>

<div class="stats">
    <div class="stat"><div class="valeur" id="nb-clients"><?= e($nb_clients) ?></div><div class="libelle">Clients</div></div>
    <div class="stat"><div class="valeur" id="nb-produits"><?= e($nb_produits) ?></div><div class="libelle">Produits</div></div>
    <div class="stat"><div class="valeur" id="nb-commandes"><?= e($nb_commandes) ?></div><div class="libelle">Commandes</div></div>
    <div class="stat"><div class="valeur" id="chiffre-affaires"><?= prix($ca) ?></div><div class="libelle">Chiffre d'affaires</div></div>
</div>

<div class="carte">
    <h2>Que peut-on faire ?</h2>
    <p>Ajouter des clients, consulter les produits et leur stock, passer une commande et voir son détail.
       Chaque action modifie la base MySQL, et les tests Robot Framework vérifient que l'interface et la base restent cohérentes.</p>
    <a class="bouton" href="nouvelle_commande.php">Passer une commande</a>
</div>
<?php require 'includes/footer.php'; ?>
