<?php
$page_courante = basename($_SERVER['PHP_SELF']);
function lien_menu($fichier, $texte, $id, $page_courante)
{
    $actif = $page_courante === $fichier ? ' class="actif"' : '';
    echo "<a id=\"$id\" href=\"$fichier\"$actif>$texte</a>";
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= e($titre ?? 'Gestion des commandes') ?></title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
<header>
    <div class="conteneur entete">
        <a href="index.php" class="logo">Gestion<span>Commandes</span></a>
        <nav id="menu">
            <?php
            lien_menu('index.php', 'Accueil', 'menu-accueil', $page_courante);
            lien_menu('clients.php', 'Clients', 'menu-clients', $page_courante);
            lien_menu('produits.php', 'Produits', 'menu-produits', $page_courante);
            lien_menu('commandes.php', 'Commandes', 'menu-commandes', $page_courante);
            lien_menu('nouvelle_commande.php', 'Nouvelle commande', 'menu-nouvelle-commande', $page_courante);
            ?>
        </nav>
    </div>
</header>
<main class="conteneur">
