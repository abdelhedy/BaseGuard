# BaseGuard : test d'intégration avec une base de données

Mini-projet du module **Test et Validation**, réalisé par **Yasmine Abdelhedi** (3 SD).

Le projet vérifie que l'application web PHP *GestionCommandes* et sa base de données MySQL fonctionnent correctement ensemble. Les tests sont écrits avec **Robot Framework** dans **RIDE**.

| Suite | Tests | Ce qui est vérifié |
|---|---|---|
| `tests_gestion_commandes.robot` | 18 | Directement dans la base : CRUD, contraintes, triggers, transactions, démonstration d'injection SQL |
| `tests_web.robot` | 14 | Par l'interface web avec Selenium, puis contrôle du résultat dans la base |

**Dernier résultat : 32 tests réussis, 0 échec** (voir `report.html` et `log.html`, à télécharger puis à ouvrir dans un navigateur).

## Contenu

| Fichier ou dossier | Rôle |
|---|---|
| `Rapport - Projet4-Abdelhedi Yasmine.pdf` | Rapport du projet |
| `01_schema.sql` | Création de la base, des tables et des triggers |
| `02_donnees.sql` | Remise à zéro et données de test, exécuté avant chaque test |
| `sql/` | Transactions utilisées par les tests TC16 et TC17 |
| `gestion_commandes/` | Application web PHP |

## Installation

Il faut XAMPP (Apache, PHP, MySQL), Python et Google Chrome.

1. Démarrer **Apache** et **MySQL** dans XAMPP.
2. Importer `01_schema.sql`, puis `02_donnees.sql`, dans phpMyAdmin.
   Attention : `01_schema.sql` supprime la base `gestion_commandes` si elle existe déjà, puis la recrée.
3. Copier le dossier `gestion_commandes` dans `C:\xampp\htdocs\`.
4. Vérifier que l'application s'ouvre sur <http://localhost/gestion_commandes>.
5. Installer les bibliothèques :

```
pip install robotframework robotframework-databaselibrary robotframework-seleniumlibrary pymysql
```

## Lancer les tests

Dans RIDE, ouvrir le dossier du projet puis cliquer sur **Start** dans l'onglet **Run**. Ou dans un terminal, depuis ce dossier :

```
robot tests_gestion_commandes.robot tests_web.robot
```

La connexion utilise les paramètres par défaut de XAMPP (utilisateur `root`, mot de passe vide). Ils se modifient dans les variables des fichiers `.robot` et dans `gestion_commandes/includes/config.php`.
