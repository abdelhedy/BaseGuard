# BaseGuard

**Tests d'intégration automatisés entre une application web PHP et sa base de données MySQL.**

![Robot Framework](https://img.shields.io/badge/Robot%20Framework-7.5-1F3864)
![Selenium](https://img.shields.io/badge/Selenium-4-4E8A3A)
![PHP](https://img.shields.io/badge/PHP-8.0-777BB4)
![MySQL](https://img.shields.io/badge/MySQL-MariaDB%2010.4-4479A1)
![Tests](https://img.shields.io/badge/tests-32%20r%C3%A9ussis-2E7D32)

BaseGuard vérifie que l'application *GestionCommandes* (clients, produits, commandes) et sa base de données restent cohérentes, aussi bien quand une opération est valide que lorsqu'elle doit être refusée. Le projet compte **32 tests** : 18 agissent directement sur la base, 14 passent par l'interface web puis contrôlent le résultat dans la base.

[Démo](#démo) · [Architecture](#architecture) · [Structure du dépôt](#structure-du-dépôt) · [Démarrage rapide](#démarrage-rapide) · [Lancer les tests](#lancer-les-tests) · [Tests couverts](#tests-couverts) · [Résultats](#résultats)

## Démo

[![Aperçu des tests web exécutés par Selenium](demo/apercu.gif)](demo/demo_tests_web.mp4)

Aperçu accéléré des 14 tests web. **[Voir la vidéo complète](demo/demo_tests_web.mp4)** (1 min 50, sans son).

## Architecture

```mermaid
flowchart LR
    S1["Suite 1<br/>18 tests"] --> DB["DatabaseLibrary<br/>+ PyMySQL"]
    S2["Suite 2<br/>14 tests"] --> SE["SeleniumLibrary<br/>+ Chrome"]
    SE --> APP["Application PHP<br/>GestionCommandes"]
    DB -->|requêtes SQL| BASE[("Base MySQL<br/>contraintes + triggers")]
    APP -->|SQL| BASE
    S2 -.->|vérifie le résultat| DB
```

- **Double vérification** : un test web contrôle le message affiché, puis les données réellement enregistrées.
- **Tests indépendants** : la base est remise dans le même état avant chaque test.
- **Règles dans la base** : quatre triggers contrôlent les quantités, les prix et le stock, et mettent à jour le stock et le montant total.

## Structure du dépôt

```text
BaseGuard/
├── application_web/
│   └── gestion_commandes/              # application PHP testée
├── sql/
│   ├── 01_schema.sql                   # base, tables, contraintes et triggers
│   ├── 02_donnees.sql                  # données de test, rechargées avant chaque test
│   ├── tx_commande_valide.sql          # transaction valide (TC16)
│   └── tx_commande_invalide.sql        # transaction à annuler (TC17)
├── tests/
│   ├── tests_gestion_commandes.robot   # 18 tests directement sur la base
│   └── tests_web.robot                 # 14 tests à travers l'application web
├── resultats/
│   ├── report.html                     # résumé de l'exécution
│   └── log.html                        # détail de chaque mot-clé
├── rapport/                            # rapport du projet (PDF)
├── demo/                               # vidéo et aperçu animé
├── requirements.txt                    # bibliothèques Python
└── README.md
```

## Démarrage rapide

**Prérequis :** [XAMPP](https://www.apachefriends.org/) (Apache, PHP, MySQL), Python 3.12 et Google Chrome, sous Windows.

**1. Récupérer le projet et installer les bibliothèques**

```bash
git clone https://github.com/abdelhedy/BaseGuard.git
cd BaseGuard
pip install -r requirements.txt
```

**2. Créer la base de données**

Démarrer **Apache** et **MySQL** dans XAMPP, puis importer dans [phpMyAdmin](http://localhost/phpmyadmin), dans cet ordre :

1. `sql/01_schema.sql`
2. `sql/02_donnees.sql`, après avoir sélectionné la base `gestion_commandes` à gauche

> [!WARNING]
> `01_schema.sql` supprime la base `gestion_commandes` si elle existe déjà, puis la recrée.

**3. Installer l'application**

Copier le dossier `application_web/gestion_commandes` dans `C:\xampp\htdocs\`, puis ouvrir <http://localhost/gestion_commandes>. Le tableau de bord doit afficher 4 clients, 5 produits et 3 commandes.

## Lancer les tests

**Avec RIDE :** ouvrir le dossier `tests`, puis cliquer sur **Start** dans l'onglet **Run**.

**En ligne de commande**, depuis la racine du projet :

```bash
robot -d resultats tests                                  # les deux suites
robot -d resultats tests/tests_gestion_commandes.robot    # la base seulement
robot -d resultats tests/tests_web.robot                  # l'interface web seulement
robot -d resultats --include negatif tests                # les cas de refus seulement
```

Ces commandes remplacent les fichiers du dossier `resultats/`.

<details>
<summary><b>Configuration</b></summary>

<br>

Les valeurs par défaut sont celles de XAMPP. Elles se changent avec l'option `-v`, par exemple `robot -v VITESSE:0s tests`.

| Variable | Valeur par défaut | Rôle |
|---|---|---|
| `URL` | `http://localhost/gestion_commandes` | Adresse de l'application |
| `BROWSER` | `chrome` | Navigateur (`headlesschrome` pour ne pas l'afficher) |
| `VITESSE` | `0.4s` | Pause après chaque action, pour suivre les tests à l'écran |
| `DBHost`, `DBPort` | `localhost`, `3306` | Serveur MySQL |
| `DBUser`, `DBPass` | `root`, vide | Compte MySQL |

La connexion de l'application se règle dans `application_web/gestion_commandes/includes/config.php`.

</details>

## Tests couverts

| Suite | Thème | Tests | Exemples |
|---|---|:---:|---|
| Base | Opérations CRUD | 4 | Ajouter, lire, modifier et supprimer un client |
| Base | Contraintes et règles | 7 | Email unique, clés étrangères, quantité ou prix invalide |
| Base | Cohérence des données | 3 | Stock mis à jour, total égal à la somme des lignes |
| Base | Transactions et stock | 3 | Commande enregistrée en entier ou pas du tout |
| Base | Sécurité | 1 | Démonstration d'une injection SQL |
| Web | Gestion des clients | 9 | Formulaires valides, email déjà utilisé, suppression refusée |
| Web | Gestion des commandes | 5 | Total calculé, stock insuffisant, quantité négative |

17 des 32 tests vérifient qu'une opération incorrecte est bien **refusée**.

## Résultats

| Suite | Réussis | Échoués |
|---|:---:|:---:|
| Base de données | 18 | 0 |
| Application web | 14 | 0 |
| **Total** | **32** | **0** |

Le détail se trouve dans `resultats/report.html` et `resultats/log.html`, à télécharger puis à ouvrir dans un navigateur.

La démarche, les exigences et l'analyse des résultats sont présentées dans le **[rapport du projet](rapport/Rapport%20-%20Projet4-Abdelhedi%20Yasmine.pdf)**.

## Auteure

**Yasmine Abdelhedi**, 3 IDSD (Ingénieur en Données et Systèmes Décisionnels), ENET'Com Sfax.
Projet réalisé dans le cadre du module *Test et Validation*, encadré par Mme Ines Jemal.
