<?php
require 'includes/config.php';
$titre = 'Nouvelle commande - Gestion des commandes';

$erreur = '';
$clients  = $pdo->query('SELECT id_client, prenom, nom FROM client ORDER BY nom')->fetchAll();
$produits = $pdo->query('SELECT id_produit, libelle, prix, stock FROM produit ORDER BY id_produit')->fetchAll();

$id_client_choisi = $_POST['client'] ?? '';
$quantites        = $_POST['qte'] ?? [];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // 1. Validation de la saisie
    $lignes = [];
    if ($id_client_choisi === '') {
        $erreur = 'Veuillez choisir un client.';
    } else {
        foreach ($produits as $p) {
            $saisie = trim($quantites[$p['id_produit']] ?? '');
            if ($saisie === '' || $saisie === '0') {
                continue;
            }
            if (!preg_match('/^-?\d+$/', $saisie) || (int) $saisie < 0) {
                $erreur = 'Quantité invalide pour « ' . $p['libelle'] . ' ».';
                break;
            }
            $lignes[] = ['id_produit' => $p['id_produit'], 'quantite' => (int) $saisie, 'prix' => $p['prix']];
        }
        if (!$erreur && count($lignes) === 0) {
            $erreur = 'Choisissez au moins un produit.';
        }
    }

    // 2. Enregistrement dans une transaction : tout ou rien
    if (!$erreur) {
        try {
            $pdo->beginTransaction();

            $stmt = $pdo->prepare("INSERT INTO commande (id_client, statut) VALUES (?, 'en_cours')");
            $stmt->execute([$id_client_choisi]);
            $id_commande = $pdo->lastInsertId();

            // Les triggers vérifient le stock, le diminuent et calculent le total
            $stmt = $pdo->prepare('INSERT INTO ligne_commande (id_commande, id_produit, quantite, prix_unitaire) VALUES (?, ?, ?, ?)');
            foreach ($lignes as $l) {
                $stmt->execute([$id_commande, $l['id_produit'], $l['quantite'], $l['prix']]);
            }

            $pdo->commit();
            header('Location: commande.php?id=' . $id_commande . '&nouvelle=1');
            exit;
        } catch (PDOException $ex) {
            $pdo->rollBack();
            if (strpos($ex->getMessage(), 'Stock insuffisant') !== false) {
                $erreur = 'Stock insuffisant : la commande a été annulée.';
            } else {
                $erreur = 'La commande a été annulée : ' . $ex->getMessage();
            }
        }
    }
}

require 'includes/header.php';
?>
<h1>Nouvelle commande</h1>
<p class="sous-titre">Choisissez un client et les quantités souhaitées (laisser vide = produit non commandé).</p>

<?php if ($erreur): ?><div class="message erreur" id="message-erreur"><?= e($erreur) ?></div><?php endif; ?>

<form method="post" id="form-commande" class="grille" novalidate>
    <div class="carte">
        <h2>Produits</h2>
        <table id="table-choix-produits">
            <thead><tr><th>Produit</th><th class="nombre">Prix</th><th class="nombre">En stock</th><th class="nombre">Quantité</th></tr></thead>
            <tbody>
            <?php foreach ($produits as $p): ?>
                <tr>
                    <td><?= e($p['libelle']) ?></td>
                    <td class="nombre"><?= prix($p['prix']) ?></td>
                    <td class="nombre"><?= e($p['stock']) ?></td>
                    <td class="nombre">
                        <input class="qte" type="text" id="qte-<?= e($p['id_produit']) ?>"
                               name="qte[<?= e($p['id_produit']) ?>]" value="<?= e($quantites[$p['id_produit']] ?? '') ?>">
                    </td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>

    <div class="carte">
        <h2>Client</h2>
        <select id="client" name="client">
            <option value="">-- Choisir un client --</option>
            <?php foreach ($clients as $c): ?>
                <option value="<?= e($c['id_client']) ?>" <?= (string) $id_client_choisi === (string) $c['id_client'] ? 'selected' : '' ?>>
                    <?= e($c['prenom'] . ' ' . $c['nom']) ?>
                </option>
            <?php endforeach; ?>
        </select>
        <button type="submit" class="bouton" id="btn-commander">Valider la commande</button>
    </div>
</form>
<?php require 'includes/footer.php'; ?>
