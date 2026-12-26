*** Settings ***
Documentation     Projet 4 : Test d'intégration avec une base de données (gestion_commandes)
...               Tables : client, produit, commande, ligne_commande
...               Avant chaque test, la base est remise dans son état initial (02_donnees.sql).
Library           DatabaseLibrary
Library           pymysql
Suite Setup       Connect To Database    pymysql    ${DBName}    ${DBUser}    ${DBPass}    ${DBHost}    ${DBPort}
Suite Teardown    Disconnect From Database
Test Setup        Execute Sql Script    ${CURDIR}/../sql/02_donnees.sql

*** Variables ***
${DBName}         gestion_commandes
${DBUser}         root
${DBPass}         ${EMPTY}
${DBHost}         localhost
${DBPort}         3306

*** Test Cases ***
# =====================================================================
# 1. CRUD (cas positifs)
# =====================================================================
TC01 Ajouter Un Client
    [Tags]    crud
    Execute Sql String    INSERT INTO client (nom, prenom, email) VALUES ('Jemai', 'Rania', 'rania.jemai@mail.tn')
    ${nb}=    Row Count    SELECT * FROM client WHERE email = 'rania.jemai@mail.tn'
    Should Be Equal As Integers    ${nb}    1
    ${total}=    Row Count    SELECT * FROM client
    Should Be Equal As Integers    ${total}    5

TC02 Lire Les Commandes D Un Client
    [Tags]    crud
    ${res}=    Query    SELECT id_commande FROM commande WHERE id_client = 1 ORDER BY id_commande
    Log Many    @{res}
    Length Should Be    ${res}    2
    Should Be Equal As Integers    ${res}[0][0]    1
    Should Be Equal As Integers    ${res}[1][0]    2

TC03 Modifier L Email D Un Client
    [Tags]    crud
    Execute Sql String    UPDATE client SET email = 'sami.nouveau@mail.tn' WHERE id_client = 1
    ${res}=    Query    SELECT email FROM client WHERE id_client = 1
    Should Be Equal    ${res}[0][0]    sami.nouveau@mail.tn

TC04 Supprimer Un Client Sans Commande
    [Tags]    crud
    Execute Sql String    DELETE FROM client WHERE id_client = 4
    ${nb}=    Row Count    SELECT * FROM client WHERE id_client = 4
    Should Be Equal As Integers    ${nb}    0
    ${total}=    Row Count    SELECT * FROM client
    Should Be Equal As Integers    ${total}    3

# =====================================================================
# 2. Contraintes (cas négatifs : l'opération doit être refusée)
# =====================================================================
TC05 Email Deja Utilise Refuse
    [Tags]    contraintes    negatif    data-driven
    [Documentation]    Contrainte UNIQUE sur client.email : chaque email existant est refusé.
    FOR    ${email}    IN    sami.benali@mail.tn    amira.trabelsi@mail.tn    lina.mansour@mail.tn
        ${erreur}=    Run Keyword And Expect Error    *    Execute Sql String    INSERT INTO client (nom, prenom, email) VALUES ('Test', 'Test', '${email}')
        Should Contain    ${erreur}    Duplicate entry
    END
    Nombre De Lignes Doit Etre    client    4

TC06 Client Sans Nom Refuse
    [Tags]    contraintes    negatif
    ${erreur}=    Run Keyword And Expect Error    *    Execute Sql String    INSERT INTO client (nom, prenom, email) VALUES (NULL, 'Test', 'test@mail.tn')
    Should Contain    ${erreur}    cannot be null
    Nombre De Lignes Doit Etre    client    4

TC07 Commande Pour Client Inexistant Refusee
    [Tags]    contraintes    negatif
    ${erreur}=    Run Keyword And Expect Error    *    Execute Sql String    INSERT INTO commande (id_client) VALUES (99)
    Should Contain    ${erreur}    foreign key constraint fails
    Nombre De Lignes Doit Etre    commande    3

TC08 Supprimer Un Client Avec Commandes Refuse
    [Tags]    contraintes    negatif
    ${erreur}=    Run Keyword And Expect Error    *    Execute Sql String    DELETE FROM client WHERE id_client = 1
    Should Contain    ${erreur}    foreign key constraint fails
    Nombre De Lignes Doit Etre    client    4

TC09 Quantite Nulle Ou Negative Refusee
    [Tags]    contraintes    negatif    data-driven
    [Documentation]    Trigger sur ligne_commande.quantite : toute quantité <= 0 est refusée.
    FOR    ${quantite}    IN    0    -1    -10
        ${erreur}=    Run Keyword And Expect Error    *    Execute Sql String    INSERT INTO ligne_commande (id_commande, id_produit, quantite, prix_unitaire) VALUES (2, 1, ${quantite}, 45.00)
        Should Contain    ${erreur}    La quantite doit etre superieure a 0
    END
    Nombre De Lignes Doit Etre    ligne_commande    5

TC10 Prix Negatif Refuse
    [Tags]    contraintes    negatif
    ${erreur}=    Run Keyword And Expect Error    *    Execute Sql String    INSERT INTO produit (libelle, prix, stock) VALUES ('Produit test', -5.00, 10)
    Should Contain    ${erreur}    Le prix doit etre superieur a 0
    Nombre De Lignes Doit Etre    produit    5

TC11 Ligne Pour Produit Inexistant Refusee
    [Tags]    contraintes    negatif
    ${erreur}=    Run Keyword And Expect Error    *    Execute Sql String    INSERT INTO ligne_commande (id_commande, id_produit, quantite, prix_unitaire) VALUES (2, 99, 1, 10.00)
    Should Contain    ${erreur}    foreign key constraint fails
    Nombre De Lignes Doit Etre    ligne_commande    5

# =====================================================================
# 3. Cohérence des données
# =====================================================================
TC12 Montant Total Egal A La Somme Des Lignes
    [Tags]    coherence
    ${res}=    Query    SELECT c.id_commande, c.montant_total, SUM(l.quantite * l.prix_unitaire) FROM commande c JOIN ligne_commande l ON l.id_commande = c.id_commande GROUP BY c.id_commande, c.montant_total
    FOR    ${ligne}    IN    @{res}
        Log    Commande ${ligne}[0] : total = ${ligne}[1], somme des lignes = ${ligne}[2]
        Should Be Equal As Numbers    ${ligne}[1]    ${ligne}[2]
    END

TC13 Le Stock Diminue Apres Une Commande
    [Tags]    coherence
    ${avant}=    Stock Du Produit    2
    Execute Sql String    INSERT INTO ligne_commande (id_commande, id_produit, quantite, prix_unitaire) VALUES (2, 2, 5, 25.00)
    ${apres}=    Stock Du Produit    2
    ${attendu}=    Evaluate    ${avant} - 5
    Should Be Equal As Integers    ${apres}    ${attendu}

TC14 Supprimer Une Commande Supprime Ses Lignes
    [Tags]    coherence
    ${nb}=    Row Count    SELECT * FROM ligne_commande WHERE id_commande = 3
    Should Be Equal As Integers    ${nb}    2
    Execute Sql String    DELETE FROM commande WHERE id_commande = 3
    ${nb}=    Row Count    SELECT * FROM ligne_commande WHERE id_commande = 3
    Should Be Equal As Integers    ${nb}    0

# =====================================================================
# 4. Transactions et règles métier
# =====================================================================
TC15 Quantite Superieure Au Stock Refusee
    [Tags]    transaction    negatif
    ${erreur}=    Run Keyword And Expect Error    *    Execute Sql String    INSERT INTO ligne_commande (id_commande, id_produit, quantite, prix_unitaire) VALUES (2, 3, 500, 320.00)
    Should Contain    ${erreur}    Stock insuffisant
    Nombre De Lignes Doit Etre    ligne_commande    5
    ${stock}=    Stock Du Produit    3
    Should Be Equal As Integers    ${stock}    19

TC16 Transaction Valide Enregistree
    [Tags]    transaction
    Execute Sql Script    ${CURDIR}/../sql/tx_commande_valide.sql
    ${res}=    Query    SELECT montant_total FROM commande WHERE id_commande = 10
    Should Be Equal As Numbers    ${res}[0][0]    185
    ${stock}=    Stock Du Produit    1
    Should Be Equal As Integers    ${stock}    45

TC17 Transaction Invalide Annulee
    [Tags]    transaction    negatif
    ${erreur}=    Run Keyword And Expect Error    *    Execute Sql Script    ${CURDIR}/../sql/tx_commande_invalide.sql
    Should Contain    ${erreur}    Stock insuffisant
    ${nb}=    Row Count    SELECT * FROM commande WHERE id_commande = 11
    Should Be Equal As Integers    ${nb}    0
    ${stock}=    Stock Du Produit    1
    Should Be Equal As Integers    ${stock}    48

# =====================================================================
# 5. Bonus : sécurité
# =====================================================================
TC18 Demonstration Injection SQL
    [Tags]    securite
    [Documentation]    Une requête construite par concaténation est vulnérable :
    ...                la saisie ' OR '1'='1 renvoie tous les clients au lieu d'aucun.
    ${saisie_normale}=    Set Variable    Abdelhedi
    ${nb}=    Row Count    SELECT * FROM client WHERE nom = '${saisie_normale}'
    Should Be Equal As Integers    ${nb}    1
    ${saisie_malveillante}=    Set Variable    ' OR '1'='1
    ${nb}=    Row Count    SELECT * FROM client WHERE nom = '${saisie_malveillante}'
    Log    Injection : ${nb} clients renvoyés au lieu de 0    WARN
    Should Be Equal As Integers    ${nb}    4

*** Keywords ***
Nombre De Lignes Doit Etre
    [Arguments]    ${table}    ${attendu}
    ${nb}=    Row Count    SELECT * FROM ${table}
    Should Be Equal As Integers    ${nb}    ${attendu}

Stock Du Produit
    [Arguments]    ${id_produit}
    ${res}=    Query    SELECT stock FROM produit WHERE id_produit = ${id_produit}
    RETURN    ${res}[0][0]
