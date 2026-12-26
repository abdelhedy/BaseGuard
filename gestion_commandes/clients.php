<?php
require 'includes/config.php';
$titre = 'Clients - Gestion des commandes';

$erreur = '';
$succes = '';
$vide = ['nom' => '', 'prenom' => '', 'email' => '', 'telephone' => ''];
$saisie = $vide;
$id_modif = 0; // 0 = ajout, sinon identifiant du client en cours de modification
$action = $_POST['action'] ?? '';

if ($action === 'supprimer') {
    try {
        $stmt = $pdo->prepare('DELETE FROM client WHERE id_client = ?');
        $stmt->execute([(int) ($_POST['id_client'] ?? 0)]);
        if ($stmt->rowCount() > 0) {
            $succes = 'Client supprimé avec succès.';
        } else {
            $erreur = 'Client introuvable.';
        }
    } catch (PDOException $ex) {
        // 1451 : la clé étrangère protège les clients qui ont des commandes
        if (($ex->errorInfo[1] ?? 0) == 1451) {
            $erreur = 'Suppression impossible : ce client a des commandes.';
        } else {
            $erreur = 'Erreur lors de la suppression : ' . $ex->getMessage();
        }
    }
} elseif ($action === 'modifier' || isset($_GET['modifier'])) {
    // Lecture du client à modifier (le formulaire est pré-rempli avec ses données)
    $stmt = $pdo->prepare('SELECT id_client, nom, prenom, email, telephone FROM client WHERE id_client = ?');
    $stmt->execute([(int) ($_POST['id_client'] ?? $_GET['modifier'] ?? 0)]);
    $client = $stmt->fetch();
    if ($client) {
        $id_modif = (int) $client['id_client'];
        $saisie = array_intersect_key($client, $vide);
    } else {
        $erreur = 'Client introuvable.';
    }
}

if ($action === 'ajouter' || ($action === 'modifier' && $id_modif)) {
    foreach ($saisie as $champ => $v) {
        $saisie[$champ] = trim($_POST[$champ] ?? '');
    }

    // Validation côté serveur
    if ($saisie['nom'] === '' || $saisie['prenom'] === '' || $saisie['email'] === '') {
        $erreur = 'Les champs Nom, Prénom et Email sont obligatoires.';
    } elseif (!filter_var($saisie['email'], FILTER_VALIDATE_EMAIL)) {
        $erreur = 'Adresse email invalide.';
    } else {
        try {
            // Requête préparée : protège contre l'injection SQL
            $valeurs = [
                $saisie['nom'],
                $saisie['prenom'],
                $saisie['email'],
                $saisie['telephone'] !== '' ? $saisie['telephone'] : null,
            ];
            if ($id_modif) {
                $stmt = $pdo->prepare('UPDATE client SET nom = ?, prenom = ?, email = ?, telephone = ? WHERE id_client = ?');
                $stmt->execute([...$valeurs, $id_modif]);
                $succes = 'Client modifié avec succès.';
            } else {
                $stmt = $pdo->prepare('INSERT INTO client (nom, prenom, email, telephone) VALUES (?, ?, ?, ?)');
                $stmt->execute($valeurs);
                $succes = 'Client ajouté avec succès.';
            }
            $saisie = $vide;
            $id_modif = 0;
        } catch (PDOException $ex) {
            if (($ex->errorInfo[1] ?? 0) == 1062) {
                $erreur = 'Cet email est déjà utilisé par un autre client.';
            } else {
                $erreur = 'Erreur lors de l\'enregistrement : ' . $ex->getMessage();
            }
        }
    }
}

$clients = $pdo->query(
    'SELECT c.id_client, c.nom, c.prenom, c.email, c.telephone, COUNT(co.id_commande) AS nb_commandes
       FROM client c LEFT JOIN commande co ON co.id_client = c.id_client
      GROUP BY c.id_client, c.nom, c.prenom, c.email, c.telephone
      ORDER BY c.id_client'
)->fetchAll();

require 'includes/header.php';
?>
<h1>Clients</h1>
<p class="sous-titre">Liste des clients enregistrés : ajout, modification et suppression.</p>

<?php if ($succes): ?><div class="message succes" id="message-succes"><?= e($succes) ?></div><?php endif; ?>
<?php if ($erreur): ?><div class="message erreur" id="message-erreur"><?= e($erreur) ?></div><?php endif; ?>

<div class="grille">
    <div class="carte">
        <h2>Liste des clients</h2>
        <table id="table-clients">
            <thead><tr><th>#</th><th>Nom</th><th>Email</th><th>Téléphone</th><th class="nombre">Commandes</th><th>Actions</th></tr></thead>
            <tbody>
            <?php foreach ($clients as $c): ?>
                <tr id="client-<?= e($c['id_client']) ?>">
                    <td><?= e($c['id_client']) ?></td>
                    <td><?= e($c['prenom'] . ' ' . $c['nom']) ?></td>
                    <td class="email"><?= e($c['email']) ?></td>
                    <td><?= e($c['telephone'] ?? '-') ?></td>
                    <td class="nombre"><?= e($c['nb_commandes']) ?></td>
                    <td class="actions">
                        <a class="lien" id="btn-modifier-<?= e($c['id_client']) ?>" href="clients.php?modifier=<?= e($c['id_client']) ?>">Modifier</a>
                        <form method="post" action="clients.php" onsubmit="return confirm('Supprimer ce client ?');">
                            <input type="hidden" name="action" value="supprimer">
                            <input type="hidden" name="id_client" value="<?= e($c['id_client']) ?>">
                            <button type="submit" class="lien danger" id="btn-supprimer-<?= e($c['id_client']) ?>">Supprimer</button>
                        </form>
                    </td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>

    <div class="carte">
        <h2><?= $id_modif ? 'Modifier le client n° ' . e($id_modif) : 'Ajouter un client' ?></h2>
        <!-- novalidate : la validation est faite côté serveur (et testée) -->
        <form method="post" action="clients.php" id="form-client" novalidate>
            <input type="hidden" name="action" value="<?= $id_modif ? 'modifier' : 'ajouter' ?>">
            <input type="hidden" name="id_client" value="<?= e($id_modif) ?>">
            <label for="nom">Nom *</label>
            <input type="text" id="nom" name="nom" value="<?= e($saisie['nom']) ?>">
            <label for="prenom">Prénom *</label>
            <input type="text" id="prenom" name="prenom" value="<?= e($saisie['prenom']) ?>">
            <label for="email">Email *</label>
            <input type="email" id="email" name="email" value="<?= e($saisie['email']) ?>">
            <label for="telephone">Téléphone</label>
            <input type="text" id="telephone" name="telephone" value="<?= e($saisie['telephone']) ?>">
            <?php if ($id_modif): ?>
                <button type="submit" class="bouton" id="btn-enregistrer-client">Enregistrer</button>
                <a class="lien" href="clients.php">Annuler</a>
            <?php else: ?>
                <button type="submit" class="bouton" id="btn-ajouter-client">Ajouter le client</button>
            <?php endif; ?>
        </form>
    </div>
</div>
<?php require 'includes/footer.php'; ?>
