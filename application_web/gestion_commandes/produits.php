<?php
require 'includes/config.php';
$titre = 'Produits - Gestion des commandes';
$produits = $pdo->query('SELECT id_produit, libelle, prix, stock FROM produit ORDER BY id_produit')->fetchAll();
require 'includes/header.php';
?>
<h1>Produits</h1>
<p class="sous-titre">Catalogue et stock disponible (le stock diminue automatiquement à chaque commande).</p>

<div class="carte">
    <table id="table-produits">
        <thead><tr><th>#</th><th>Produit</th><th class="nombre">Prix</th><th class="nombre">Stock</th></tr></thead>
        <tbody>
        <?php foreach ($produits as $p): ?>
            <tr id="produit-<?= e($p['id_produit']) ?>">
                <td><?= e($p['id_produit']) ?></td>
                <td><?= e($p['libelle']) ?></td>
                <td class="nombre"><?= prix($p['prix']) ?></td>
                <td class="nombre<?= $p['stock'] < 10 ? ' stock-faible' : '' ?>" id="stock-<?= e($p['id_produit']) ?>"><?= e($p['stock']) ?></td>
            </tr>
        <?php endforeach; ?>
        </tbody>
    </table>
</div>
<?php require 'includes/footer.php'; ?>
