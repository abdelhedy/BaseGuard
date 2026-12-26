<?php
require 'includes/config.php';
$titre = 'Détail de la commande - Gestion des commandes';

$id = (int) ($_GET['id'] ?? 0);
$stmt = $pdo->prepare(
    'SELECT co.id_commande, co.date_commande, co.statut, co.montant_total, c.prenom, c.nom, c.email
       FROM commande co JOIN client c ON c.id_client = co.id_client
      WHERE co.id_commande = ?'
);
$stmt->execute([$id]);
$commande = $stmt->fetch();

$lignes = [];
if ($commande) {
    $stmt = $pdo->prepare(
        'SELECT p.libelle, l.quantite, l.prix_unitaire, l.quantite * l.prix_unitaire AS sous_total
           FROM ligne_commande l JOIN produit p ON p.id_produit = l.id_produit
          WHERE l.id_commande = ? ORDER BY l.id_ligne'
    );
    $stmt->execute([$id]);
    $lignes = $stmt->fetchAll();
}

require 'includes/header.php';
?>
<?php if (!$commande): ?>
    <div class="message erreur" id="message-erreur">Commande introuvable.</div>
<?php else: ?>
    <?php if (isset($_GET['nouvelle'])): ?>
        <div class="message succes" id="message-succes">Commande n° <?= e($commande['id_commande']) ?> enregistrée avec succès.</div>
    <?php endif; ?>

    <h1>Commande n° <span id="numero-commande"><?= e($commande['id_commande']) ?></span></h1>
    <p class="sous-titre">
        Client : <strong id="client-commande"><?= e($commande['prenom'] . ' ' . $commande['nom']) ?></strong>
        (<?= e($commande['email']) ?>) &middot; <?= e(date('d/m/Y H:i', strtotime($commande['date_commande']))) ?>
        &middot; <span class="badge <?= e($commande['statut']) ?>"><?= e(str_replace('_', ' ', $commande['statut'])) ?></span>
    </p>

    <div class="carte">
        <table id="table-lignes">
            <thead><tr><th>Produit</th><th class="nombre">Quantité</th><th class="nombre">Prix unitaire</th><th class="nombre">Sous-total</th></tr></thead>
            <tbody>
            <?php foreach ($lignes as $l): ?>
                <tr>
                    <td><?= e($l['libelle']) ?></td>
                    <td class="nombre"><?= e($l['quantite']) ?></td>
                    <td class="nombre"><?= prix($l['prix_unitaire']) ?></td>
                    <td class="nombre"><?= prix($l['sous_total']) ?></td>
                </tr>
            <?php endforeach; ?>
            </tbody>
            <tfoot>
                <tr><td colspan="3">Total</td><td class="nombre" id="montant-total"><?= prix($commande['montant_total']) ?></td></tr>
            </tfoot>
        </table>
        <a class="bouton" href="commandes.php">Retour aux commandes</a>
    </div>
<?php endif; ?>
<?php require 'includes/footer.php'; ?>
