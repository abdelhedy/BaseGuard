<?php
require 'includes/config.php';
$titre = 'Commandes - Gestion des commandes';
$commandes = $pdo->query(
    'SELECT co.id_commande, co.date_commande, co.statut, co.montant_total, c.prenom, c.nom
       FROM commande co JOIN client c ON c.id_client = co.id_client
      ORDER BY co.id_commande'
)->fetchAll();
require 'includes/header.php';
?>
<h1>Commandes</h1>
<p class="sous-titre">Toutes les commandes passées, avec leur montant total.</p>

<div class="carte">
    <table id="table-commandes">
        <thead><tr><th>N°</th><th>Client</th><th>Date</th><th>Statut</th><th class="nombre">Total</th><th></th></tr></thead>
        <tbody>
        <?php foreach ($commandes as $co): ?>
            <tr id="commande-<?= e($co['id_commande']) ?>">
                <td><?= e($co['id_commande']) ?></td>
                <td><?= e($co['prenom'] . ' ' . $co['nom']) ?></td>
                <td><?= e(date('d/m/Y H:i', strtotime($co['date_commande']))) ?></td>
                <td><span class="badge <?= e($co['statut']) ?>"><?= e(str_replace('_', ' ', $co['statut'])) ?></span></td>
                <td class="nombre"><?= prix($co['montant_total']) ?></td>
                <td><a href="commande.php?id=<?= e($co['id_commande']) ?>">Détail</a></td>
            </tr>
        <?php endforeach; ?>
        </tbody>
    </table>
</div>
<?php require 'includes/footer.php'; ?>
