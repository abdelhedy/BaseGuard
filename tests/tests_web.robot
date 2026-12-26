*** Settings ***
Documentation     Projet 4 : tests d'intégration interface web <-> base de données
...               SeleniumLibrary agit sur l'application PHP comme un utilisateur,
...               puis DatabaseLibrary vérifie dans MySQL que les données sont correctes.
...               Avant chaque test, la base est remise dans son état initial (02_donnees.sql).
Library           SeleniumLibrary
Library           DatabaseLibrary
Library           pymysql
Suite Setup       Ouvrir L Application
Suite Teardown    Fermer L Application
Test Setup        Execute Sql Script    ${CURDIR}/../sql/02_donnees.sql

*** Variables ***
${URL}            http://localhost/gestion_commandes
${BROWSER}        chrome
${VITESSE}        0.4s
${DBName}         gestion_commandes
${DBUser}         root
${DBPass}         ${EMPTY}
${DBHost}         localhost
${DBPort}         3306

*** Test Cases ***
# =====================================================================
# Clients
# =====================================================================
WEB01 La Liste Des Clients Correspond A La Base
    [Tags]    web    clients
    Go To    ${URL}/clients.php
    ${nb_page}=    Get Element Count    xpath=//table[@id='table-clients']/tbody/tr
    ${nb_base}=    Row Count    SELECT * FROM client
    Should Be Equal As Integers    ${nb_page}    ${nb_base}

WEB02 Ajouter Un Client Via Le Formulaire
    [Tags]    web    clients
    Go To    ${URL}/clients.php
    Remplir Le Formulaire Client    Jemai    Rania    rania.jemai@mail.tn    23456789
    Wait Until Element Is Visible    id=message-succes
    Element Should Contain    id=message-succes    Client ajouté avec succès
    Element Should Contain    id=table-clients    rania.jemai@mail.tn
    # Vérification dans la base
    ${nb}=    Row Count    SELECT * FROM client WHERE email = 'rania.jemai@mail.tn' AND nom = 'Jemai'
    Should Be Equal As Integers    ${nb}    1

WEB03 Email Deja Utilise Refuse
    [Tags]    web    clients    negatif
    Go To    ${URL}/clients.php
    Remplir Le Formulaire Client    Abdelhedi    Yasmine    sami.benali@mail.tn    ${EMPTY}
    Wait Until Element Is Visible    id=message-erreur
    Element Should Contain    id=message-erreur    déjà utilisé
    Nombre De Lignes Doit Etre    client    4

WEB04 Email Invalide Refuse
    [Tags]    web    clients    negatif
    Go To    ${URL}/clients.php
    Remplir Le Formulaire Client    Abdelhedi    Yasmine    email-sans-arobase    ${EMPTY}
    Wait Until Element Is Visible    id=message-erreur
    Element Should Contain    id=message-erreur    email invalide
    Nombre De Lignes Doit Etre    client    4

WEB05 Champs Obligatoires Vides Refuses
    [Tags]    web    clients    negatif
    Go To    ${URL}/clients.php
    Click Button    id=btn-ajouter-client
    Wait Until Element Is Visible    id=message-erreur
    Element Should Contain    id=message-erreur    obligatoires
    Nombre De Lignes Doit Etre    client    4

WEB11 Modifier Un Client Via Le Formulaire
    [Tags]    web    clients    crud
    Go To    ${URL}/clients.php
    Click Element    id=btn-modifier-1
    # Le formulaire est pré-rempli avec les données de la base
    Textfield Value Should Be    id=email    sami.benali@mail.tn
    Remplir Le Formulaire Client    Ben Ali    Sami    sami.nouveau@mail.tn    20111222    btn-enregistrer-client
    Wait Until Element Is Visible    id=message-succes
    Element Should Contain    id=message-succes    Client modifié avec succès
    Element Should Contain    id=client-1    sami.nouveau@mail.tn
    # Vérification dans la base : client 1 modifié, aucun client ajouté
    ${res}=    Query    SELECT email, telephone FROM client WHERE id_client = 1
    Should Be Equal    ${res}[0][0]    sami.nouveau@mail.tn
    Should Be Equal    ${res}[0][1]    20111222
    Nombre De Lignes Doit Etre    client    4

WEB12 Modifier Avec Un Email Deja Utilise Refuse
    [Tags]    web    clients    crud    negatif
    Go To    ${URL}/clients.php?modifier=1
    Remplir Le Formulaire Client    Ben Ali    Sami    amira.trabelsi@mail.tn    ${EMPTY}    btn-enregistrer-client
    Wait Until Element Is Visible    id=message-erreur
    Element Should Contain    id=message-erreur    déjà utilisé
    ${res}=    Query    SELECT email FROM client WHERE id_client = 1
    Should Be Equal    ${res}[0][0]    sami.benali@mail.tn

WEB13 Supprimer Un Client Sans Commande
    [Tags]    web    clients    crud
    Go To    ${URL}/clients.php
    Click Button    id=btn-supprimer-4
    Handle Alert    ACCEPT
    Wait Until Element Is Visible    id=message-succes
    Element Should Contain    id=message-succes    Client supprimé avec succès
    Page Should Not Contain Element    id=client-4
    ${nb}=    Row Count    SELECT * FROM client WHERE id_client = 4
    Should Be Equal As Integers    ${nb}    0
    Nombre De Lignes Doit Etre    client    3

WEB14 Supprimer Un Client Avec Commandes Refuse
    [Tags]    web    clients    crud    negatif
    Go To    ${URL}/clients.php
    Click Button    id=btn-supprimer-1
    Handle Alert    ACCEPT
    Wait Until Element Is Visible    id=message-erreur
    Element Should Contain    id=message-erreur    Suppression impossible
    Nombre De Lignes Doit Etre    client    4
    Nombre De Lignes Doit Etre    commande    3

# =====================================================================
# Commandes
# =====================================================================
WEB06 Passer Une Commande
    [Tags]    web    commandes
    Go To    ${URL}/nouvelle_commande.php
    Select From List By Value    id=client    3
    Input Text    id=qte-1    2
    Input Text    id=qte-5    3
    Click Button    id=btn-commander
    Wait Until Element Is Visible    id=message-succes
    Element Should Contain    id=message-succes    enregistrée avec succès
    Element Text Should Be    id=client-commande    Yasmine Abdelhedi
    Element Text Should Be    id=montant-total    135.00 DT
    # Vérifications dans la base
    Nombre De Lignes Doit Etre    commande    4
    ${res}=    Query    SELECT montant_total FROM commande WHERE id_client = 3
    Should Be Equal As Numbers    ${res}[0][0]    135
    Stock Doit Etre    1    46
    Stock Doit Etre    5    193

WEB07 Quantite Superieure Au Stock Refusee
    [Tags]    web    commandes    negatif
    Go To    ${URL}/nouvelle_commande.php
    Select From List By Value    id=client    3
    Input Text    id=qte-1    2
    Input Text    id=qte-3    500
    Click Button    id=btn-commander
    Wait Until Element Is Visible    id=message-erreur
    Element Should Contain    id=message-erreur    Stock insuffisant
    # Transaction annulée : ni commande, ni changement de stock
    Nombre De Lignes Doit Etre    commande    3
    Stock Doit Etre    1    48
    Stock Doit Etre    3    19

WEB08 Commande Sans Produit Refusee
    [Tags]    web    commandes    negatif
    Go To    ${URL}/nouvelle_commande.php
    Select From List By Value    id=client    3
    Click Button    id=btn-commander
    Wait Until Element Is Visible    id=message-erreur
    Element Should Contain    id=message-erreur    au moins un produit
    Nombre De Lignes Doit Etre    commande    3

WEB09 Quantite Negative Refusee
    [Tags]    web    commandes    negatif
    Go To    ${URL}/nouvelle_commande.php
    Select From List By Value    id=client    3
    Input Text    id=qte-2    -4
    Click Button    id=btn-commander
    Wait Until Element Is Visible    id=message-erreur
    Element Should Contain    id=message-erreur    Quantité invalide
    Nombre De Lignes Doit Etre    commande    3

WEB10 Le Stock Affiche Est Mis A Jour Apres Une Commande
    [Tags]    web    coherence
    Go To    ${URL}/produits.php
    Element Text Should Be    id=stock-4    29
    Go To    ${URL}/nouvelle_commande.php
    Select From List By Value    id=client    3
    Input Text    id=qte-4    4
    Click Button    id=btn-commander
    Wait Until Element Is Visible    id=message-succes
    Go To    ${URL}/produits.php
    Element Text Should Be    id=stock-4    25
    Stock Doit Etre    4    25

*** Keywords ***
Ouvrir L Application
    Connect To Database    pymysql    ${DBName}    ${DBUser}    ${DBPass}    ${DBHost}    ${DBPort}
    Open Browser    ${URL}/index.php    ${BROWSER}
    Maximize Browser Window
    Set Selenium Speed    ${VITESSE}

Fermer L Application
    Close All Browsers
    Disconnect From Database

Remplir Le Formulaire Client
    [Arguments]    ${nom}    ${prenom}    ${email}    ${telephone}    ${bouton}=btn-ajouter-client
    Input Text    id=nom          ${nom}
    Input Text    id=prenom       ${prenom}
    Input Text    id=email        ${email}
    Input Text    id=telephone    ${telephone}
    Click Button    id=${bouton}

Nombre De Lignes Doit Etre
    [Arguments]    ${table}    ${attendu}
    ${nb}=    Row Count    SELECT * FROM ${table}
    Should Be Equal As Integers    ${nb}    ${attendu}

Stock Doit Etre
    [Arguments]    ${id_produit}    ${attendu}
    ${res}=    Query    SELECT stock FROM produit WHERE id_produit = ${id_produit}
    Should Be Equal As Integers    ${res}[0][0]    ${attendu}
