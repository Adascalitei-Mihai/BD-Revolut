-- ============================================================
-- #1 - Abonamente
-- ============================================================

-- 1.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.ABONAMENTE_PK) violated
INSERT INTO Abonamente (id, denumire, taxa_zilnica)
VALUES (100, 'Standard', 0);

-- 1.2 NN (denumire nulla)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ABONAMENTE"."DENUMIRE")
INSERT INTO Abonamente (denumire, taxa_zilnica)
VALUES (NULL, 2);

-- 1.3 UK (denumire duplicata)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.ABONAMENTE_DENUMIRE_UK) violated
INSERT INTO Abonamente (denumire, taxa_zilnica)
VALUES ('Standard', 3);

-- 1.4.1 CK (taxa negativa - denumire unica 'Ultra' pentru a evita UK)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.ABONAMENTE_TAXA_CK) violated
INSERT INTO Abonamente (denumire, taxa_zilnica)
VALUES ('Ultra', -1.50);

-- 1.4.2 CK (denumire invalida)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.ABONAMENTE_DENUMIRE_CK) violated
INSERT INTO Abonamente (denumire, taxa_zilnica)
VALUES ('Gold', 10);

-- 1.5 FK la DELETE (abonament referit in alte tabele)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.ABONAMENTE_P_C_FK) violated - child record found
DELETE FROM Abonamente
WHERE denumire = 'Standard';


-- ============================================================
-- #4 - Valute
-- ============================================================

-- 4.1 PK (Id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.VALUTE_PK) violated
INSERT INTO Valute (Id, Cod, Denumire)
VALUES ((SELECT MIN(Id) FROM Valute), 'CHF', 'Franc elvetian');

-- 4.2.1 NN (Cod nul - Id specificat explicit)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."VALUTE"."COD")
INSERT INTO Valute (Id, Cod, Denumire)
VALUES (991, NULL, 'Franc elvetian');

-- 4.2.2 NN (Denumire nula - Id specificat explicit)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."VALUTE"."DENUMIRE")
INSERT INTO Valute (Id, Cod, Denumire)
VALUES (992, 'CHF', NULL);

-- 4.3 UK (Cod duplicat - Id specificat explicit)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.VALUTE_COD_UK) violated
INSERT INTO Valute (Id, Cod, Denumire)
VALUES (993, 'RON', 'Alt leu');

-- 4.4 FK la DELETE (valuta referita in rate_conversie / Conturi_Curente)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.VALUTE_RATE_CONVERSIE_SURSA_FK) violated - child record found
DELETE FROM Valute
WHERE Cod = 'RON';


-- ============================================================
-- #5 - rate_conversie
-- ============================================================

-- 5.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.ISTORIC_DOBANZI_PKV1) violated
--Încercăm să inserăm un rând folosind un ID care există deja în tabelă (cel mai mic ID existent). Cheia primară obligă ca fiecare înregistrare să aibă un ID unic.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    (SELECT MIN(id) FROM rate_conversie),
    4.980000, DATE '2026-12-01',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.2.1 NN (rata_schimb nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."RATE_CONVERSIE"."RATA_SCHIMB")
--Coloana rata_schimb este setată ca obligatorie (NOT NULL), deci nu putem salva o rată de conversie fără a specifica cursul valutar.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999901, NULL, DATE '2026-12-01',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.2.2 NN (data_actualizare nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."RATE_CONVERSIE"."DATA_ACTUALIZARE")
--Coloana data_actualizare este obligatorie (NOT NULL). Orice curs valutar trebuie să aibă o dată la care este valabil.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999902, 4.980000, NULL,
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.2.3 NN (valuta_sursa_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."RATE_CONVERSIE"."VALUTA_SURSA_ID")
--Coloana valuta_sursa_id este obligatorie (NOT NULL). Nu putem defini o conversie fără să știm din ce monedă pornim.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999903, 4.980000, DATE '2026-12-01',
    NULL,
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.2.4 NN (valuta_destinatie_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."RATE_CONVERSIE"."VALUTA_DESTINATIE_ID")
--Coloana valuta_destinatie_id este obligatorie (NOT NULL). Nu putem defini o conversie fără să știm în ce monedă transformăm suma.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999904, 4.980000, DATE '2026-12-01',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    NULL
);

-- 5.3 CK (rata_schimb = 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.RATE_C_RATA_SCHIMB_CK) violated
--Tabela are o regulă care impune ca rata de schimb să fie strict mai mare decât 0 (rata_schimb > 0). Valoarea 0 este respinsă deoarece este invalidă financiar.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999905, 0, DATE '2026-12-01',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.4.1 CK date la INSERT (data_actualizare in viitor, trigger trg_rate_conversie_briu)
-- Eroare: ORA-20001: Data invalida: data_actualizare nu poate fi mai mare decat data curenta.
--La inserare (INSERT), trigger-ul trg_rate_conversie_briu verifică data și respinge operațiunea deoarece s-a pus SYSDATE + 1 (ziua de mâine), iar un curs valutar nu poate fi înregistrat în avans.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999909, 4.980000, SYSDATE + 1,
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.4.2 CK date la UPDATE (mutarea unei rate existente in viitor, trigger trg_rate_conversie_briu)
-- Eroare: ORA-20001: Data invalida: data_actualizare nu poate fi mai mare decat data curenta.
--Același trigger (trg_rate_conversie_briu) se declanșează și la actualizare (UPDATE), blocând modificarea unui curs existent cu o dată de peste 30 de zile (SYSDATE + 30).
UPDATE rate_conversie
SET data_actualizare = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM rate_conversie);

-- 5.5.1 FK la INSERT (valuta_sursa_id inexistenta)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.VALUTE_RATE_CONVERSIE_SURSA_FK) violated - parent key not found
--Încercăm să inserăm ID-ul 999 ca valută sursă, dar în tabela părinte Valute nu există nicio monedă cu ID-ul 999.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999907, 4.980000, DATE '2026-12-01',
    999,
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.5.2 FK la INSERT (valuta_destinatie_id inexistenta)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.VALUTE_RATE_C_DEST_FK) violated - parent key not found
--Încercăm să inserăm ID-ul 999 ca valută destinație, dar în tabela părinte Valute nu există nicio monedă cu ID-ul 999.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999908, 4.980000, DATE '2026-12-01',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    999
);

-- 5.5.3 FK la DELETE (valuta EUR referita in rate_conversie)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.VALUTE_RATE_CONVERSIE_SURSA_FK) violated - child record found
--Baza de date nu permite ștergerea monedei 'EUR' din tabela Valute deoarece există deja înregistrări în tabela rate_conversie care folosesc această monedă.
DELETE FROM Valute
WHERE Cod = 'EUR';


-- ============================================================
-- #6 - Clienti
-- ============================================================

-- 6.1 NN (nume nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CLIENTI"."NUME")
INSERT INTO Clienti (id, id_abonament, nume, prenume, data_inregistrare)
VALUES (100001, NULL, NULL, 'Andrei', DATE '2025-11-02');


-- ============================================================
-- #7 - Tipuri_Carduri
-- ============================================================

-- 7.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.TIPURI_CARDURI_PK) violated
INSERT INTO Tipuri_Carduri (id, denumire, limita_tranzactie)
VALUES ((SELECT MIN(id) FROM Tipuri_Carduri), 'Test PK', 1000);

-- 7.2.1 NN (denumire nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TIPURI_CARDURI"."DENUMIRE")
INSERT INTO Tipuri_Carduri (denumire, limita_tranzactie)
VALUES (NULL, 1000);

-- 7.2.2 NN (limita_tranzactie nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TIPURI_CARDURI"."LIMITA_TRANZACTIE")
INSERT INTO Tipuri_Carduri (denumire, limita_tranzactie)
VALUES ('Test limita nula', NULL);

-- 7.3 UK (denumire duplicata)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.TIPURI_CARDURI_DENUMIRE_UK) violated
INSERT INTO Tipuri_Carduri (denumire, limita_tranzactie)
VALUES ('Standard', 15000);

-- 7.4 CK (limita_tranzactie = 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TIPURI_CARDURI_LIMITA_CK) violated
INSERT INTO Tipuri_Carduri (denumire, limita_tranzactie)
VALUES ('Test limita zero', 0);

-- 7.5 FK la DELETE (Metal e permis in Posibilitati_Carduri_NM)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.TIPURI_CARDURI_P_C_FK) violated - child record found
DELETE FROM Tipuri_Carduri
WHERE denumire = 'Metal';


-- ============================================================
-- #8 - Posibilitati_Carduri_NM & Beneficii_Abonament_NM
-- ============================================================

-- 8.1 PK (perechea Standard - Standard exista deja)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.POSIBILITATI_CARDURI_NM_PK) violated
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    2
);

-- 8.2.1 NN (abonament_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."POSIBILITATI_CARDURI_NM"."ABONAMENT_ID")
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    NULL,
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Metal'),
    1
);

-- 8.2.2 NN (tip_card_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."POSIBILITATI_CARDURI_NM"."TIP_CARD_ID")
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    NULL,
    1
);

-- 8.2.3 NN (max_carduri_permise nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."POSIBILITATI_CARDURI_NM"."MAX_CARDURI_PERMISE")
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Metal'),
    NULL
);

-- 8.3.1 CK (limita 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.MAX_CARDURI_PERMISE_CK) violated
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Metal'),
    0
);

-- 8.3.2 CK (limita peste 20)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.MAX_CARDURI_PERMISE_CK) violated
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Metal'),
    21
);

-- 8.4.1 FK la INSERT (abonament inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.ABONAMENTE_P_C_FK) violated - parent key not found
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    999,
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Metal'),
    1
);

-- 8.4.2 FK la INSERT (tip de card inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.TIPURI_CARDURI_P_C_FK) violated - parent key not found
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    999,
    1
);

-- Beneficii_Abonament_NM
-- 8.5 PK (pereche duplicata abonament_id, valuta_id)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.BENEFICII_ABONAMENT_NM_PK) violated
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT Id FROM Valute WHERE Cod = 'RON'),
    0.0150, 1.00
);

-- 8.6.1 NN (abonament_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."BENEFICII_ABONAMENT_NM"."ABONAMENT_ID")
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (NULL, (SELECT Id FROM Valute WHERE Cod = 'RON'), 0.0200, 1.00);

-- 8.6.2 NN (valuta_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."BENEFICII_ABONAMENT_NM"."VALUTA_ID")
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES ((SELECT id FROM Abonamente WHERE denumire = 'Standard'), NULL, 0.0200, 1.00);

-- 8.6.3 NN (rata_dobanda_anuala nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."BENEFICII_ABONAMENT_NM"."RATA_DOBANDA_ANUALA")
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT Id FROM Valute WHERE Cod = 'GBP'),
    NULL, 1.00
);

-- 8.6.4 NN (multiplicator_puncte nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."BENEFICII_ABONAMENT_NM"."MULTIPLICATOR_PUNCTE")
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT Id FROM Valute WHERE Cod = 'GBP'),
    0.0200, NULL
);

-- 8.7 CK (rata_dobanda_anuala negativa)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.RATA_DOBANDA_ANUALA_CK) violated
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT Id FROM Valute WHERE Cod = 'GBP'),
    -0.0100, 1.00
);

-- 8.8.1 FK la INSERT (abonament_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.ABONAMENTE_BENEFICII_FK) violated - parent key not found
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (999, (SELECT Id FROM Valute WHERE Cod = 'RON'), 0.0200, 1.00);

-- 8.8.2 FK la INSERT (valuta_id inexistenta)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.VALUTE_BEN_A_NM_FK) violated - parent key not found
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES ((SELECT id FROM Abonamente WHERE denumire = 'Standard'), 999, 0.0200, 1.00);

-- 8.8.3 FK la DELETE (valuta USD referita in tabele copil)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.VALUTE_RATE_CONVERSIE_SURSA_FK) violated - child record found
DELETE FROM Valute
WHERE Cod = 'USD';


-- ============================================================
-- #9 - Carduri
-- ============================================================

-- 9.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.CARDURI_PK) violated
INSERT INTO Carduri (id, cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Carduri),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000101', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.2.1 NN (cont_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CARDURI"."CONT_ID")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    NULL,
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000201', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.2.2 NN (tip_card_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CARDURI"."TIP_CARD_ID")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    NULL,
    '4000000000000202', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.2.3 NN (numar_card nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CARDURI"."NUMAR_CARD")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    NULL, DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.2.4 NN (data_expirare nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CARDURI"."DATA_EXPIRARE")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000204', NULL, '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.2.5 NN (cvv nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CARDURI"."CVV")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000205', DATE '2030-12-31', NULL, '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.2.6 NN (pin nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CARDURI"."PIN")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000206', DATE '2030-12-31', '123', NULL, 'ACTIVE', DATE '2026-11-01'
);

-- 9.2.7 NN (status nul scris explicit)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CARDURI"."STATUS")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000207', DATE '2030-12-31', '123', '1234', NULL, DATE '2026-11-01'
);

-- 9.2.8 NN (data_emitere nula scrisa explicit)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CARDURI"."DATA_EMITERE")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000208', DATE '2030-12-31', '123', '1234', 'ACTIVE', NULL
);

-- 9.3 UK (numar de card deja folosit)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.CARDURI_NUMAR_CARD_UK) violated
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4111222233334444', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.4.1 CK (numar de card cu litere)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.CARDURI_NUMAR_CARD_CK) violated
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000ABCD00000401', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.4.2 CK (numar de card cu 12 cifre)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.CARDURI_NUMAR_CARD_CK) violated
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '400000000402', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.4.3 CK (CVV din doua cifre)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.CARDURI_CVV_CK) violated
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000403', DATE '2030-12-31', '47', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.4.4 CK (PIN cu litere)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.CARDURI_PIN_CK) violated
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000404', DATE '2030-12-31', '123', '12a4', 'ACTIVE', DATE '2026-11-01'
);

-- 9.4.5 CK (status invalid)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.CARDURI_STATUS_CK) violated
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000405', DATE '2030-12-31', '123', '1234', 'BLOCKED', DATE '2026-11-01'
);

-- 9.4.6 CK nivel de tabel (cardul expira inainte sa fie emis)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.CARDURI_EXPIRARE_CK) violated
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000406', DATE '2026-10-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.5.1 CK data la INSERT (card emis in viitor, trigger trg_carduri_briu)
-- Eroare: ORA-20001: Data invalida: data_emitere nu poate fi mai mare decat data curenta.
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000509', DATE '2030-12-31', '123', '1234', 'ACTIVE', SYSDATE + 1
);

-- 9.5.2 CK data la UPDATE (mutarea emiterii unui card existent in viitor, trigger trg_carduri_briu)
-- Eroare: ORA-20001: Data invalida: data_emitere nu poate fi mai mare decat data curenta.
UPDATE Carduri
SET data_emitere = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM Carduri);

-- 9.6.1 FK la INSERT (cont curent inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CONTURI_CURENTE_CARDURI_FK) violated - parent key not found
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    999999999,
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000601', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.6.2 FK la INSERT (tip de card inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.TIPURI_CARDURI_CARDURI_FK) violated - parent key not found
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    999,
    '4000000000000602', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.6.3 FK la DELETE (card folosit la o plata)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.CARDURI_PLATI_FK) violated - child record found
DELETE FROM Carduri
WHERE id = (SELECT MIN(card_id) FROM Plati);


-- ============================================================
-- #10 - Depozite
-- ============================================================

-- 10.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.DEPOZITE_PK) violated
INSERT INTO Depozite (id, cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Depozite), (SELECT MIN(id) FROM Conturi_Curente), 100, 'BCR - test', DATE '2026-11-01', 'SUCCESS', NULL);

-- 10.2.1 NN (cont_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."DEPOZITE"."CONT_ID")
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES (NULL, 100, 'BCR - test', DATE '2026-11-01', 'SUCCESS', NULL);

-- 10.2.2 NN (suma nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."DEPOZITE"."SUMA")
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), NULL, 'BCR - test', DATE '2026-11-01', 'SUCCESS', NULL);

-- 10.2.3 NN (nume_sursa nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."DEPOZITE"."NUME_SURSA")
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, NULL, DATE '2026-11-01', 'SUCCESS', NULL);

-- 10.2.4 NN (data_tranzactie nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."DEPOZITE"."DATA_TRANZACTIE")
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, 'BCR - test', NULL, 'SUCCESS', NULL);

-- 10.2.5 NN (status nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."DEPOZITE"."STATUS")
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, 'BCR - test', DATE '2026-11-01', NULL, NULL);

-- 10.3.1 CK (suma zero)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.SYS_C0013830) violated
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 0, 'BCR - test', DATE '2026-11-01', 'SUCCESS', NULL);

-- 10.3.2 CK (nume sursa de un caracter)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.DEPOZITE_NUME_SURSA_CK) violated
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, 'X', DATE '2026-11-01', 'SUCCESS', NULL);

-- 10.3.3 CK (status invalid)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.DEPOZITE_MOTIV_ESUARE_CK) violated
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, 'BCR - test', DATE '2026-11-01', 'PENDING', NULL);

-- 10.3.4 CK nivel de tabel (depozit reusit, dar cu motiv de esuare)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.DEPOZITE_MOTIV_ESUARE_CK) violated
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, 'BCR - test', DATE '2026-11-01', 'SUCCESS', 'Fonduri insuficiente');

-- 10.3.5 CK nivel de tabel (depozit esuat, fara motiv)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.DEPOZITE_MOTIV_ESUARE_CK) violated
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, 'BCR - test', DATE '2026-11-01', 'FAIL', NULL);

-- 10.4.1 CK data la INSERT (depozit in viitor, trigger trg_depozite_briu)
-- Eroare: ORA-20001: Data invalida: data_tranzactie nu poate fi mai mare decat data curenta.
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, 'BCR - test', SYSDATE + 1, 'SUCCESS', NULL);

-- 10.4.2 CK data la UPDATE (mutarea unui depozit existent in viitor, trigger trg_depozite_briu)
-- Eroare: ORA-20001: Data invalida: data_tranzactie nu poate fi mai mare decat data curenta.
UPDATE Depozite
SET data_tranzactie = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM Depozite);

-- 10.5.1 FK la INSERT (cont inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.DEPOZITE_CONT_ID_FK) violated - parent key not found
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES (999999999, 100, 'BCR - test', DATE '2026-11-01', 'SUCCESS', NULL);

-- 10.5.2 FK la DELETE (depozitul de bonus e referit in Istoric_Referral)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.DEPOZITE_ISTORIC_REFERRAL_FK) violated - child record found
DELETE FROM Depozite
WHERE nume_sursa = 'Revolut Referral';


-- ============================================================
-- #11 - Plati
-- ============================================================

-- 11.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.PLATI_PK) violated
INSERT INTO Plati (
    id, card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data, status, motiv_esuare
) VALUES (
    (SELECT MIN(id) FROM Plati),
    (SELECT MIN(id) FROM Carduri),
    (SELECT MIN(Id) FROM Valute),
    50.00, 'Test PK',
    50.00, 0.00, NULL,
    DATE '2026-11-20', 'SUCCESS', NULL
);

-- 11.2 NN (nume destinatie null)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."PLATI"."NUME_DESTINATIE")
INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data, status, motiv_esuare
) VALUES (
    (SELECT MIN(id) FROM Carduri),
    (SELECT MIN(Id) FROM Valute),
    50.00, NULL,
    50.00, 0.00, NULL,
    DATE '2026-11-20', 'SUCCESS', NULL
);

-- 11.3.1 CK (suma_totala = 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.PLATI_SUMA_TOTALA_CK) violated
INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data, status, motiv_esuare
) VALUES (
    (SELECT MIN(id) FROM Carduri),
    (SELECT MIN(Id) FROM Valute),
    0.00, 'Mega Image',
    10.00, 0.00, NULL,
    DATE '2026-11-20', 'SUCCESS', NULL
);

-- 11.3.2 CK (suma_valuta negativa)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.PLATI_SUMA_VALUTA_CK) violated
INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data, status, motiv_esuare
) VALUES (
    (SELECT MIN(id) FROM Carduri),
    (SELECT MIN(Id) FROM Valute),
    50.00, 'Mega Image',
    -10.00, 0.00, NULL,
    DATE '2026-11-20', 'SUCCESS', NULL
);

-- 11.3.3 CK (suma_split_RON negativa)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.PLATI_SUMA_SPLIT_RON) violated
INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data, status, motiv_esuare
) VALUES (
    (SELECT MIN(id) FROM Carduri),
    (SELECT MIN(Id) FROM Valute),
    50.00, 'Mega Image',
    50.00, -5.00, NULL,
    DATE '2026-11-20', 'SUCCESS', NULL
);

-- 11.3.4 CK (rata_conversie <= 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.PLATI_RATA_CONVERSIE_CK) violated
INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data, status, motiv_esuare
) VALUES (
    (SELECT MIN(id) FROM Carduri),
    (SELECT MIN(Id) FROM Valute),
    50.00, 'Amazon EU',
    20.00, 149.40, 0,
    DATE '2026-11-20', 'SUCCESS', NULL
);

-- 11.3.5 CK (status invalid)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.PLATI_MOTIV_ESUARE_CK) violated
INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data, status, motiv_esuare
) VALUES (
    (SELECT MIN(id) FROM Carduri),
    (SELECT MIN(Id) FROM Valute),
    50.00, 'Mega Image',
    50.00, 0.00, NULL,
    DATE '2026-11-20', 'PENDING', NULL
);

-- 11.3.6 CK nivel de tabel (status FAIL fara motiv_esuare)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.PLATI_MOTIV_ESUARE_CK) violated
INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data, status, motiv_esuare
) VALUES (
    (SELECT MIN(id) FROM Carduri),
    (SELECT MIN(Id) FROM Valute),
    50.00, 'eMAG',
    50.00, 0.00, NULL,
    DATE '2026-11-20', 'FAIL', NULL
);

-- 11.3.7 CK nivel de tabel (suma_valuta = 0 si suma_split_RON = 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.PLATI_SUMA_VALUTA_CK) violated
INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data, status, motiv_esuare
) VALUES (
    (SELECT MIN(id) FROM Carduri),
    (SELECT MIN(Id) FROM Valute),
    50.00, 'Mega Image',
    0.00, 0.00, NULL,
    DATE '2026-11-20', 'SUCCESS', NULL
);

-- 11.3.8 CK nivel de tabel (suma_split_RON > 0 fara rata_conversie)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.PLATI_SUMA_SPLIT_RON) violated
INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data, status, motiv_esuare
) VALUES (
    (SELECT MIN(id) FROM Carduri),
    (SELECT MIN(Id) FROM Valute),
    50.00, 'Amazon EU',
    20.00, 149.40, NULL,
    DATE '2026-11-20', 'SUCCESS', NULL
);

-- 11.3.9 CK date (data in viitor, trigger trg_plati_briu)
-- Eroare: ORA-20001: Data invalida: data platii nu poate fi mai mare decat data curenta.
INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data, status, motiv_esuare
) VALUES (
    (SELECT MIN(id) FROM Carduri),
    (SELECT MIN(Id) FROM Valute),
    50.00, 'Amazon EU',
    20.00, 149.40, 2.4,
    SYSDATE + 1, 'SUCCESS', NULL
);

-- 11.4.1 FK (card_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CARDURI_PLATI_FK) violated - parent key not found
INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data, status, motiv_esuare
) VALUES (
    9999999999,
    (SELECT MIN(Id) FROM Valute),
    50.00, 'Mega Image',
    50.00, 0.00, NULL,
    DATE '2026-11-20', 'SUCCESS', NULL
);

-- 11.4.2 FK (valuta_id inexistenta)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.VALUTE_PLATI_FK) violated - parent key not found
INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data, status, motiv_esuare
) VALUES (
    (SELECT MIN(id) FROM Carduri),
    999,
    50.00, 'Mega Image',
    50.00, 0.00, NULL,
    DATE '2026-11-20', 'SUCCESS', NULL
);


-- ============================================================
-- #12 - Transferuri_Interne
-- ============================================================

-- 12.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.TRANSFERURI_INTERNE_PK) violated
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare, Id11, Id12, id1, id2
)
VALUES (
    NVL((SELECT MIN(id) FROM Transferuri_Interne), 1),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, DATE '2026-11-10', 'SUCCESS', NULL,
    1, 1, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente)
);

-- 12.2.1 NN (cont_sursa_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANSFERURI_INTERNE"."CONT_SURSA_ID")
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare, Id11, Id12, id1, id2
)
VALUES (
    999801,
    NULL, (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, DATE '2026-11-10', 'SUCCESS', NULL,
    1, 1, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente)
);

-- 12.2.2 NN (cont_destinatie_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANSFERURI_INTERNE"."CONT_DESTINATIE_ID")
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare, Id11, Id12, id1, id2
)
VALUES (
    999802,
    (SELECT MIN(id) FROM Conturi_Curente), NULL,
    100, 0.20, 20, DATE '2026-11-10', 'SUCCESS', NULL,
    1, 1, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente)
);

-- 12.2.3 NN (suma_trimisa nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANSFERURI_INTERNE"."SUMA_TRIMISA")
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare, Id11, Id12, id1, id2
)
VALUES (
    999803,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    NULL, 0.20, 20, DATE '2026-11-10', 'SUCCESS', NULL,
    1, 1, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente)
);

-- 12.2.4 NN (suma_primita nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANSFERURI_INTERNE"."SUMA_PRIMITA")
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare, Id11, Id12, id1, id2
)
VALUES (
    999804,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, NULL, DATE '2026-11-10', 'SUCCESS', NULL,
    1, 1, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente)
);

-- 12.2.5 NN (data_tranzactie nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANSFERURI_INTERNE"."DATA_TRANZACTIE")
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare, Id11, Id12, id1, id2
)
VALUES (
    999805,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, NULL, 'SUCCESS', NULL,
    1, 1, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente)
);

-- 12.2.6 NN (status nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANSFERURI_INTERNE"."STATUS")
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare, Id11, Id12, id1, id2
)
VALUES (
    999806,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, DATE '2026-11-10', NULL, NULL,
    1, 1, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente)
);

-- 12.3.1 CK (suma_trimisa = 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.SUMA_TRIMISA_CK) violated
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare, Id11, Id12, id1, id2
)
VALUES (
    999807,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    0, 0.20, 20, DATE '2026-11-10', 'SUCCESS', NULL,
    1, 1, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente)
);

-- 12.3.2 CK (suma_primita = 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.SUMA_PRIMITA_CK) violated
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare, Id11, Id12, id1, id2
)
VALUES (
    999808,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 0, DATE '2026-11-10', 'SUCCESS', NULL,
    1, 1, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente)
);

-- 12.3.3 CK (status invalid)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.SYS_C0013951) violated
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare, Id11, Id12, id1, id2
)
VALUES (
    999809,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, DATE '2026-11-10', 'PENDING', NULL,
    1, 1, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente)
);

-- 12.3.4 CK nivel de tabel (status SUCCESS cu motiv_esuare)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.SYS_C0013951) violated
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare, Id11, Id12, id1, id2
)
VALUES (
    999810,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, DATE '2026-11-10', 'SUCCESS', 'Fonduri insuficiente',
    1, 1, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente)
);

-- 12.3.5 CK nivel de tabel (status FAIL fara motiv_esuare)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.SYS_C0013951) violated
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare, Id11, Id12, id1, id2
)
VALUES (
    999811,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, DATE '2026-11-10', 'FAIL', NULL,
    1, 1, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente)
);

-- 12.4.1 FK (cont_sursa_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CONTURI_CUR_T_I_FK) violated - parent key not found
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare, Id11, Id12, id1, id2
)
VALUES (
    999812,
    999999999, (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, DATE '2026-11-10', 'SUCCESS', NULL,
    1, 1, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente)
);

-- 12.4.2 FK (cont_destinatie_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CONTURI_CUR_T_I_FKV2) violated - parent key not found
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare, Id11, Id12, id1, id2
)
VALUES (
    999813,
    (SELECT MIN(id) FROM Conturi_Curente), 999999999,
    100, 0.20, 20, DATE '2026-11-10', 'SUCCESS', NULL,
    1, 1, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente)
);


-- ============================================================
-- #13 - Transferuri_externe
-- ============================================================

-- 13.1 PK (Id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.TRANSFERURI_EXTERNE_PK) violated
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    (SELECT MIN(Id) FROM Transferuri_externe),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.2.1 NN (Client_sursa_valuta_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANSFERURI_EXTERNE"."CLIENT_SURSA_VALUTA_ID")
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    999701,
    NULL,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.2.2 NN (Client_sursa_RON_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANSFERURI_EXTERNE"."CLIENT_SURSA_RON_ID")
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    999702,
    (SELECT MIN(id) FROM Conturi_Curente),
    NULL,
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.2.3 NN (Cont_destinatie_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANSFERURI_EXTERNE"."CONT_DESTINATIE_ID")
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    999703,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    NULL,
    100, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.2.4 NN (Suma_totala nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANSFERURI_EXTERNE"."SUMA_TOTALA")
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    999704,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    NULL, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.2.5 NN (Data_tranzactie nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANSFERURI_EXTERNE"."DATA_TRANZACTIE")
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    999705,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, NULL, 'SUCCESS', NULL
);

-- 13.2.6 NN (Status nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANSFERURI_EXTERNE"."STATUS")
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    999706,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, DATE '2026-11-10', NULL, NULL
);

-- 13.3.1 CK (Suma_totala = 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TR_EXT_SUMA_T_CK) violated
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    999707,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    0, 0, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.3.2 CK (Suma_debitata_valuta negativa)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TR_EXT_SUMA_D_V_CK) violated
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    999708,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, -10, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.3.3 CK (Suma_debitata_RON negativa)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TR_EXT_RATA_CONV_CK) violated
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    999709,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, -5, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.3.4 CK (Status invalid)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TR_EXT_STATUS_CK) violated
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    999710,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, DATE '2026-11-10', 'PENDING', NULL
);

-- 13.4.1 CK date la adaugare (Data_tranzactie in viitor, trigger trg_transferuri_ext_briu)
-- Eroare: ORA-20001: Data invalida: Data_tranzactie nu poate fi mai mare decat data curenta.
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    999715,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, SYSDATE + 1, 'SUCCESS', NULL
);

-- 13.4.2 CK date la modificare (Data_tranzactie in viitor, trigger trg_transferuri_ext_briu)
-- Eroare: ORA-20001: Data invalida: Data_tranzactie nu poate fi mai mare decat data curenta.
UPDATE Transferuri_externe
SET Data_tranzactie = SYSDATE + 30
WHERE Id = (SELECT MIN(Id) FROM Transferuri_externe);

-- 13.5.1 FK (Client_sursa_valuta_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CONT_CURENT_TRANSF_EXT_VAL_FK) violated - parent key not found
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    999712,
    999999999,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.5.2 FK (Client_sursa_RON_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CONT_CURENT_TRANSF_EXT_RON_FK) violated - parent key not found
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    999713,
    (SELECT MIN(id) FROM Conturi_Curente),
    999999999,
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.5.3 FK (Cont_destinatie_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CONT_CURENT_TRANSF_EXT_DEST_FK) violated - parent key not found
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    999714,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    999999999,
    100, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);


-- ============================================================
-- #17 - Tranzactii_Economii
-- ============================================================

-- 17.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.TRANZACTII_ECONOMII_PK) violated
INSERT INTO Tranzactii_Economii (id, cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Tranzactii_Economii),
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    100, 'DEPUNERE', 'SUCCESS', DATE '2026-11-01', NULL
);

-- 17.2 NN (suma nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANZACTII_ECONOMII"."SUMA")
INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    NULL, 'DEPUNERE', 'SUCCESS', DATE '2026-11-01', NULL
);

-- 17.3.1 CK (suma = 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TRANZACTII_ECONOMII_SUMA_CK) violated
INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    0, 'DEPUNERE', 'SUCCESS', DATE '2026-11-01', NULL
);

-- 17.3.2 CK (tip_operatiune invalid)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TRANZACTII_ECONOMII_TIP_CK) violated
INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    100, 'TRANSFER', 'SUCCESS', DATE '2026-11-01', NULL
);

-- 17.3.3 CK (status invalid)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TRANZACTII_ECONOMII_MOTIV_CK) violated
INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    100, 'DEPUNERE', 'PENDING', DATE '2026-11-01', NULL
);

-- 17.3.4 CK nivel de tabel (status SUCCESS cu motiv_esuare)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TRANZACTII_ECONOMII_MOTIV_CK) violated
INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    100, 'DEPUNERE', 'SUCCESS', DATE '2026-11-01', 'Fonduri insuficiente'
);

-- 17.3.5 CK nivel de tabel (status FAIL fara motiv_esuare)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TRANZACTII_ECONOMII_MOTIV_CK) violated
INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    100, 'DEPUNERE', 'FAIL', DATE '2026-11-01', NULL
);

-- 17.3.6 CK date la adaugare (data_tranzactie in viitor, trigger trg_tranzactii_econ_briu)
-- Eroare: ORA-20001: Data invalida: data_tranzactie nu poate fi mai mare decat data curenta.
INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    100, 'DEPUNERE', 'SUCCESS', DATE '2030-01-01', NULL
);

-- 17.3.7 CK date la modificare (data_tranzactie in viitor, trigger trg_tranzactii_econ_briu)
-- Eroare: ORA-20001: Data invalida: data_tranzactie nu poate fi mai mare decat data curenta.
UPDATE Tranzactii_Economii
SET data_tranzactie = DATE '2030-01-01'
WHERE id = (SELECT MIN(id) FROM Tranzactii_Economii);

-- 17.4.1 FK (cont_curent_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CONTURI_CUR_TRANZ_EC_FK) violated - parent key not found
INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    999999999, (SELECT MIN(id) FROM Conturi_Economii),
    100, 'DEPUNERE', 'SUCCESS', DATE '2026-11-01', NULL
);

-- 17.4.2 FK (cont_economii_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CONTURI_ECON_TRANZ_EC_FK) violated - parent key not found
INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), 999999999,
    100, 'DEPUNERE', 'SUCCESS', DATE '2026-11-01', NULL
);

-- 17.4.3 FK la stergere (cont de economii care are tranzactii)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.CONTURI_ECON_TRANZ_EC_FK) violated - child record found
DELETE FROM Conturi_Economii
WHERE id = (SELECT MIN(cont_economii_id) FROM Tranzactii_Economii);


-- ============================================================
-- #18 - istoric_dobanzi & istoric_plati_abonamente
-- ============================================================

-- 18.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.ISTORIC_DOBANZI_PK) violated
--Încercăm să inserăm un rând folosind un ID care există deja în tabelă (cel mai mic ID existent). Cheia primară impune ca fiecare înregistrare de dobândă să aibă un ID unic.
INSERT INTO istoric_dobanzi (id, cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (
    (SELECT MIN(id) FROM istoric_dobanzi),
    (SELECT MIN(id) FROM Conturi_Economii),
    1000, 0.000050, 0.05, 'SUCCES', DATE '2026-12-01'
);

-- 18.2.1 NN (cont_economii_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_DOBANZI"."CONT_ECONOMII_ID")
--Coloana cont_economii_id este obligatorie (NOT NULL). Nu putem înregistra o dobândă fără a specifica pentru ce cont de economii a fost calculată.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (NULL, 1000, 0.000050, 0.05, 'SUCCES', DATE '2026-12-01');

-- 18.2.2 NN (sold_initial nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_DOBANZI"."SOLD_INITIAL")
--Coloana sold_initial este obligatorie (NOT NULL), deoarece calculul dobânzii depinde de suma existentă inițial în cont.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), NULL, 0.000050, 0.05, 'SUCCES', DATE '2026-12-01');

-- 18.2.3 NN (rata_dobanda_zilnica nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_DOBANZI"."RATA_DOBANDA_ZILNICA")
--Coloana rata_dobanda_zilnica este obligatorie (NOT NULL). Trebuie precizat procentul zilnic aplicat la calcul.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, NULL, 0.05, 'SUCCES', DATE '2026-12-01');

-- 18.2.4 NN (suma_generata nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_DOBANZI"."SUMA_GENERATA")
--Coloana suma_generata este obligatorie (NOT NULL). Trebuie înregistrată suma efectivă de bani rezultată din dobândă.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, 0.000050, NULL, 'SUCCES', DATE '2026-12-01');

-- 18.2.5 NN (status nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_DOBANZI"."STATUS")
--Coloana status este obligatorie (NOT NULL). Sistemul trebuie să știe starea operațiunii (ex: 'SUCCES', 'ESUAT').
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, 0.000050, 0.05, NULL, DATE '2026-12-01');

-- 18.2.6 NN (data_acordare nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_DOBANZI"."DATA_ACORDARE")
--Coloana data_acordare este obligatorie (NOT NULL). Orice dobândă acordată trebuie să aibă o dată calendaristică.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, 0.000050, 0.05, 'SUCCES', NULL);

-- 18.3.1 CK (sold_initial negativ)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.IST_DOBANZI_SOLD_INIT_CK) violated
--Există o regulă care impune ca soldul inițial să fie pozitiv sau zero (sold_initial >= 0). Valoarea -500 este respinsă.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), -500, 0.000050, 0.05, 'SUCCES', DATE '2026-12-01');

-- 18.3.2 CK (rata_dobanda_zilnica negativa)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.IST_DOBANZI_RATA_DOB_ZIL) violated
-- Rata dobânzii nu poate fi negativă (-0.000050). Constrângerea impune o valoare >= 0 (sau > 0).
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, -0.000050, 0.05, 'SUCCES', DATE '2026-12-01');

-- 18.3.3 CK (suma_generata negativa)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.IST_DOBANZI_SUM_GEN_CK) violated
--Suma generată din dobândă nu poate fi negativă (-0.05). Regula impune ca suma să fie >= 0.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, 0.000050, -0.05, 'SUCCES', DATE '2026-12-01');

-- 18.3.4 CK (status invalid)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.SYS_C0013854) violated
--Coloana status acceptă doar o listă fixă de valori permise (de ex. 'SUCCES', 'ESUAT', 'IN_ASTEPTARE'). Valoarea 'ANULATA' nu se află printre opțiunile valide.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, 0.000050, 0.05, 'ANULATA', DATE '2026-12-01');

-- 18.4.1 CK date la INSERT (data_acordare in viitor, trigger trg_istoric_dobanzi_briu)
-- Eroare: ORA-20001: Data invalida: data_acordare nu poate fi mai mare decat data curenta.
--La inserare (INSERT), trigger-ul trg_istoric_dobanzi_briu verifică data și blochează operațiunea deoarece SYSDATE + 1 reprezintă ziua de mâine, iar o dobândă nu poate fi acordată în avans.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, 0.000050, 0.05, 'SUCCES', SYSDATE + 1);

-- 18.4.2 CK date la UPDATE (mutarea unei dobanzi existente in viitor, trigger trg_istoric_dobanzi_briu)
-- Eroare: ORA-20001: Data invalida: data_acordare nu poate fi mai mare decat data curenta.
--Același trigger (trg_istoric_dobanzi_briu) se declanșează la actualizare (UPDATE) și respinge mutarea datei de acordare peste 30 de zile (SYSDATE + 30).
UPDATE istoric_dobanzi
SET data_acordare = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM istoric_dobanzi);

-- 18.5.1 FK la INSERT (cont_economii_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CONTURI_ECONOMII_I_D_FK) violated - parent key not found
--Încercăm să asociem dobânda cu contul de economii având ID-ul 999999999, dar acest ID nu există în tabela părinte Conturi_Economii.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (999999999, 1000, 0.000050, 0.05, 'SUCCES', DATE '2026-12-01');

-- 18.5.2 FK la DELETE (cont de economii referit in istoric_dobanzi)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.CONTURI_ECONOMII_I_D_FK) violated - child record found
--Baza de date blochează ștergerea contului din tabela Conturi_Economii deoarece există deja înregistrări în istoric_dobanzi care aparțin acestui cont.
DELETE FROM Conturi_Economii
WHERE id = (SELECT MIN(cont_economii_id) FROM istoric_dobanzi);

-- istoric_plati_abonamente
-- 18.6 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.ISTORIC_PLATI_ABONAMENTE_PK) violated
--Încercăm să inserăm o plată folosind un ID care există deja în tabela istoric_plati_abonamente (cel mai mic ID existent). ID-ul trebuie să fie unic.
INSERT INTO istoric_plati_abonamente (id, client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM istoric_plati_abonamente),
    (SELECT MIN(id) FROM Clienti),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Abonamente),
    10, DATE '2026-12-01', 'SUCCES', NULL
);

-- 18.7.1 NN (client_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_PLATI_ABONAMENTE"."CLIENT_ID")
--Coloana client_id este obligatorie (NOT NULL). Orice plată de abonament trebuie să fie asociată unui client.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (NULL, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), 10, DATE '2026-12-01', 'SUCCES', NULL);

-- 18.7.2 NN (cont_RON_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_PLATI_ABONAMENTE"."CONT_RON_ID")
--Coloana cont_RON_id este obligatorie (NOT NULL). Trebuie specificat contul din care s-a efectuat plata abonamentului.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), NULL, (SELECT MIN(id) FROM Abonamente), 10, DATE '2026-12-01', 'SUCCES', NULL);

-- 18.7.3 NN (abonament_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_PLATI_ABONAMENTE"."ABONAMENT_ID")
--Coloana abonament_id este obligatorie (NOT NULL). Trebuie precizat tipul de abonament pentru care s-a făcut plata.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), NULL, 10, DATE '2026-12-01', 'SUCCES', NULL);

-- 18.7.4 NN (suma nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_PLATI_ABONAMENTE"."SUMA")
--Coloana suma este obligatorie (NOT NULL). Nu se poate înregistra o plată fără valoarea sumei achitate.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), NULL, DATE '2026-12-01', 'SUCCES', NULL);

-- 18.7.5 NN (data_tranzactiei nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_PLATI_ABONAMENTE"."DATA_TRANZACTIEI")
--Coloana data_tranzactiei este obligatorie (NOT NULL). Trebuie înregistrat momentul în care a avut loc tranzacția.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), 10, NULL, 'SUCCES', NULL);

-- 18.7.6 NN (status nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_PLATI_ABONAMENTE"."STATUS")
--Coloana status este obligatorie (NOT NULL), fiind necesară pentru a ști dacă plata a reușit sau a eșuat.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), 10, DATE '2026-12-01', NULL, NULL);

-- 18.8.1 CK (suma <= 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.IST_PLATI_ABON_SUMA_CK) violated
--Regula impune ca suma plătită pentru abonament să fie strict pozitivă (suma > 0). Valoarea negativă (-10) este invalidă și respinsă.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), -10, DATE '2026-12-01', 'SUCCES', NULL);

-- 18.8.2 CK (status invalid)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.SYS_C0013864) violated
--Coloana status acceptă doar valorile predefinite în constrângere (ex: 'SUCCES', 'ESUAT'). Valoarea 'ANULATA' nu este permisă.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), 10, DATE '2026-12-01', 'ANULATA', NULL);

-- 18.9.1 CK date la INSERT (data_tranzactiei in viitor, trigger trg_ist_plati_abon_briu)
-- Eroare: ORA-20001: Data invalida: data_tranzactiei nu poate fi mai mare decat data curenta.
--La inserare (INSERT), trigger-ul trg_ist_plati_abon_briu verifică data tranzacției și respinge operațiunea deoarece SYSDATE + 1 este în viitor (mâine).
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), 10, SYSDATE + 1, 'SUCCES', NULL);

-- 18.9.2 CK date la UPDATE (data_tranzactiei in viitor, trigger trg_ist_plati_abon_briu)
-- Eroare: ORA-20001: Data invalida: data_tranzactiei nu poate fi mai mare decat data curenta.
--Același trigger (trg_ist_plati_abon_briu) intervine la actualizare (UPDATE) și interzice setarea datei tranzacției peste 30 de zile (SYSDATE + 30).
UPDATE istoric_plati_abonamente
SET data_tranzactiei = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM istoric_plati_abonamente);

-- 18.10.1 FK la INSERT (client_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CLIENTI_ISTORIC_P_A_FK) violated - parent key not found
--Încercăm să inserăm o plată pentru clientul cu ID-ul 99999999, dar acest client nu există în tabela părinte Clienti.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (99999999, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), 10, DATE '2026-12-01', 'SUCCES', NULL);

-- 18.10.2 FK la INSERT (cont_RON_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CONTURI_CURENTE_I_P_A_FK) violated - parent key not found
--Încercăm să debităm contul curent cu ID-ul 999999999, dar acest ID nu există în tabela părinte Conturi_Curente.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), 999999999, (SELECT MIN(id) FROM Abonamente), 10, DATE '2026-12-01', 'SUCCES', NULL);

-- 18.10.3 FK la INSERT (abonament_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.ABONAMENTE_ISTORIC_PA_FK) violated - parent key not found
--Încercăm să înregistrăm plata pentru abonamentul cu ID-ul 999, dar acest tip de abonament nu există în tabela părinte Abonamente.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), 999, 10, DATE '2026-12-01', 'SUCCES', NULL);

-- 18.10.4 FK la DELETE (abonament Metal referit)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.ABONAMENTE_RECOMPENSE_FK) violated - child record found
--Baza de date blochează ștergerea abonamentului 'Metal' din tabela Abonamente deoarece există înregistrări care depind de el (în acest caz, recompense asociate acestui abonament, conform numelui constrângerii ABONAMENTE_RECOMPENSE_FK).
DELETE FROM Abonamente
WHERE denumire = 'Metal';


-- ============================================================
-- #19 - Portofele_Puncte
-- ============================================================

-- 19.1 PK / UK (clientul 'Popescu Andrei' are deja portofel)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.PORTOFELE_PUNCTE_PK) violated
INSERT INTO Portofele_Puncte (id, sold, data_creare)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    100, DATE '2026-03-01'
);

-- 19.2.1 NN (id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."PORTOFELE_PUNCTE"."ID")
INSERT INTO Portofele_Puncte (id, sold, data_creare)
VALUES (NULL, 100, DATE '2026-03-01');

-- 19.2.2 NN (sold nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."PORTOFELE_PUNCTE"."SOLD")
INSERT INTO Portofele_Puncte (id, sold, data_creare)
VALUES (205, NULL, DATE '2026-03-01');

-- 19.2.3 NN (data_creare nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."PORTOFELE_PUNCTE"."DATA_CREARE")
INSERT INTO Portofele_Puncte (id, sold, data_creare)
VALUES (205, 100, NULL);

-- 19.3 CK (sold negativ)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.PORTOFELE_PUNCTE_SOLD_CK) violated
INSERT INTO Portofele_Puncte (id, sold, data_creare)
VALUES (205, -10, DATE '2026-03-01');

-- 19.4.1 FK la INSERT (client inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CLIENTI_PORT_PCT_FK) violated - parent key not found
INSERT INTO Portofele_Puncte (id, sold, data_creare)
VALUES (99999999, 100, DATE '2026-03-01');

-- 19.4.2 FK la DELETE (client cu portofel)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.CLIENTI_PORT_PCT_FK) violated - child record found
DELETE FROM Clienti
WHERE nume = 'Popescu' AND prenume = 'Andrei';

-- 19.5.1 CK data la INSERT (client fara portofel -> declanseaza trigger trg_portofele_puncte_briu inainte de PK/FK)
-- Eroare: ORA-20001: Data invalida: data_creare nu poate fi mai mare decat data curenta.
INSERT INTO Portofele_Puncte (id, sold, data_creare)
VALUES (
    NVL((SELECT MIN(id) FROM Clienti WHERE id NOT IN (SELECT id FROM Portofele_Puncte)), 99999999),
    100, SYSDATE + 1
);

-- 19.5.2 CK data la UPDATE (mutarea unui portofel existent in viitor, trigger trg_portofele_puncte_briu)
-- Eroare: ORA-20001: Data invalida: data_creare nu poate fi mai mare decat data curenta.
UPDATE Portofele_Puncte
SET data_creare = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM Portofele_Puncte);


-- ============================================================
-- #20 - Optiuni_Rascumparare
-- ============================================================

-- 20.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.OPTIUNI_RASCUMPARARE_PK) violated
INSERT INTO Optiuni_Rascumparare (id, denumire, cost, stoc_disponibil)
VALUES ((SELECT MIN(id) FROM Optiuni_Rascumparare), 'Test PK', 100, 10);

-- 20.2.1 NN (denumire nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."OPTIUNI_RASCUMPARARE"."DENUMIRE")
INSERT INTO Optiuni_Rascumparare (denumire, cost, stoc_disponibil)
VALUES (NULL, 100, 10);

-- 20.2.2 NN (cost nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."OPTIUNI_RASCUMPARARE"."COST")
INSERT INTO Optiuni_Rascumparare (denumire, cost, stoc_disponibil)
VALUES ('Test cost nul', NULL, 10);

-- 20.2.3 NN (stoc_disponibil nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."OPTIUNI_RASCUMPARARE"."STOC_DISPONIBIL")
INSERT INTO Optiuni_Rascumparare (denumire, cost, stoc_disponibil)
VALUES ('Test stoc nul', 100, NULL);

-- 20.3 UK (denumire duplicata)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.OPTIUNI_RASC_DENUMIRE_UK) violated
INSERT INTO Optiuni_Rascumparare (denumire, cost, stoc_disponibil)
VALUES ('Cafea gratuita', 900, 10);

-- 20.4.1 CK (cost = 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.OPTIUNI_RASCUMPARARE_COST_CK) violated
INSERT INTO Optiuni_Rascumparare (denumire, cost, stoc_disponibil)
VALUES ('Test cost zero', 0, 10);

-- 20.4.2 CK (stoc negativ)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.STOC_DISPONIBIL_CK) violated
INSERT INTO Optiuni_Rascumparare (denumire, cost, stoc_disponibil)
VALUES ('Test stoc negativ', 100, -1);

-- 20.5 FK la DELETE (optiune rascumparata, referita de Tranzactii_Puncte)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.OPTIUNI_RAS_T_P_FK) violated - child record found
DELETE FROM Optiuni_Rascumparare
WHERE denumire = 'Cafea gratuita';


-- ============================================================
-- #21 - Tranzactii_Puncte
-- ============================================================

-- 21.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.TRANZACTII_PUNCTE_PK) violated
INSERT INTO Tranzactii_Puncte
    (id, suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES ((SELECT MIN(id) FROM Tranzactii_Puncte),
        50, 'CASTIGARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.2.1 NN (suma nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANZACTII_PUNCTE"."SUMA")
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (NULL, 'CASTIGARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.2.2 NN (tip_operatiune nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANZACTII_PUNCTE"."TIP_OPERATIUNE")
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, NULL, DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.2.3 NN (data_tranzactie nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANZACTII_PUNCTE"."DATA_TRANZACTIE")
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', NULL,
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.2.4 NN (portofel_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."TRANZACTII_PUNCTE"."PORTOFEL_ID")
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', DATE '2026-02-01',
        NULL, (SELECT MIN(id) FROM Plati), NULL);

-- 21.3 CK (suma = 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TRANZACTII_PUNCTE_SUMA_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (0, 'CASTIGARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.4.1 CK (tip_operatiune invalid, constrangerile active)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TRANZACTII_PUNCTE_TIP_REF_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'BONUS', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.4.2 CK (tip_operatiune invalid, doar tip_operatiune_ck activ)
ALTER TABLE Tranzactii_Puncte DISABLE CONSTRAINT Tranzactii_Puncte_tip_ref_ck;

-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TIP_OPERATIUNE_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'BONUS', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

ALTER TABLE Tranzactii_Puncte ENABLE CONSTRAINT Tranzactii_Puncte_tip_ref_ck;

-- 21.5.1 CK nivel de tabel (CASTIGARE fara plata)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TRANZACTII_PUNCTE_TIP_REF_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), NULL, NULL);

-- 21.5.2 CK nivel de tabel (CASTIGARE cu plata si optiune)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TRANZACTII_PUNCTE_TIP_REF_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati),
        (SELECT MIN(id) FROM Optiuni_Rascumparare));

-- 21.5.3 CK nivel de tabel (RASCUMPARARE fara optiune)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TRANZACTII_PUNCTE_TIP_REF_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (-50, 'RASCUMPARARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), NULL, NULL);

-- 21.5.4 CK nivel de tabel (RASCUMPARARE cu plata si optiune)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.TRANZACTII_PUNCTE_TIP_REF_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (-50, 'RASCUMPARARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati),
        (SELECT MIN(id) FROM Optiuni_Rascumparare));

-- 21.6.1 FK la INSERT (portofel inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.PORTOFELE_PCT_T_P_FK) violated - parent key not found
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', DATE '2026-02-01',
        99999999, (SELECT MIN(id) FROM Plati), NULL);

-- 21.6.2 FK la INSERT (plata inexistenta)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.PLATI_TRANZACTII_PUNCTE_FK) violated - parent key not found
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), 99999999999, NULL);

-- 21.6.3 FK la INSERT (optiune inexistenta)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.OPTIUNI_RAS_T_P_FK) violated - parent key not found
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (-50, 'RASCUMPARARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), NULL, 9999999999);

-- 21.6.4 FK la DELETE (portofel cu tranzactii)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.PORTOFELE_PCT_T_P_FK) violated - child record found
DELETE FROM Portofele_Puncte
WHERE id = (SELECT MIN(portofel_id) FROM Tranzactii_Puncte);

-- 21.6.5 FK la DELETE (optiune rascumparata)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.OPTIUNI_RAS_T_P_FK) violated - child record found
DELETE FROM Optiuni_Rascumparare
WHERE id = (SELECT MIN(optiune_rascumparare_id) FROM Tranzactii_Puncte);

-- 21.7.1 CK data la INSERT (tranzactie in viitor, trigger trg_tranzactii_puncte_briu)
-- Eroare: ORA-20001: Data invalida: data_tranzactie nu poate fi mai mare decat data curenta.
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', SYSDATE + 1,
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.7.2 CK data la UPDATE (mutarea unei tranzactii existente in viitor, trigger trg_tranzactii_puncte_briu)
-- Eroare: ORA-20001: Data invalida: data_tranzactie nu poate fi mai mare decat data curenta.
UPDATE Tranzactii_Puncte
SET data_tranzactie = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM Tranzactii_Puncte);


-- ============================================================
-- #22 - Campanii_Referral
-- ============================================================

-- 22.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.CAMPANII_REFERRAL_PK) violated
INSERT INTO Campanii_Referral (id, denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ((SELECT MIN(id) FROM Campanii_Referral), 'Campanie test', DATE '2026-09-01', DATE '2026-09-30', 3, 30, 'INACTIVE');

-- 22.2.1 NN (denumire nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CAMPANII_REFERRAL"."DENUMIRE")
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES (NULL, DATE '2026-09-01', DATE '2026-09-30', 3, 30, 'INACTIVE');

-- 22.2.2 NN (data_inceput nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CAMPANII_REFERRAL"."DATA_INCEPUT")
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', NULL, DATE '2026-09-30', 3, 30, 'INACTIVE');

-- 22.2.3 NN (data_sfarsit nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CAMPANII_REFERRAL"."DATA_SFARSIT")
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', NULL, 3, 30, 'INACTIVE');

-- 22.2.4 NN (min_tranzactii nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CAMPANII_REFERRAL"."MIN_TRANZACTII")
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', DATE '2026-09-30', NULL, 30, 'INACTIVE');

-- 22.2.5 NN (min_suma_ron nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CAMPANII_REFERRAL"."MIN_SUMA_RON")
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', DATE '2026-09-30', 3, NULL, 'INACTIVE');

-- 22.2.6 NN (status nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CAMPANII_REFERRAL"."STATUS")
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', DATE '2026-09-30', 3, 30, NULL);

-- 22.3 UK (aceeasi campanie cu aceeasi data de inceput)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.CAMPANII_REF_DEN_DATA_UK) violated
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Invita un prieten', DATE '2026-10-01', DATE '2026-10-15', 2, 35, 'INACTIVE');

-- 22.4.1 CK (denumire de un caracter)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.SYS_C0013766) violated
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('A', DATE '2026-09-01', DATE '2026-09-30', 3, 30, 'INACTIVE');

-- 22.4.2 CK nivel de tabel (se termina inainte sa inceapa)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.CAMPANII_REFL_DATA_SFARSIT_CK) violated
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-30', DATE '2026-09-01', 3, 30, 'INACTIVE');

-- 22.4.3 CK nivel de tabel (dureaza mai mult de o luna)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.CAMPANII_REFL_DATA_SFARSIT_CK) violated
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', DATE '2026-10-15', 3, 30, 'INACTIVE');

-- 22.4.4 CK (zero plati minime)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.CAMPANII_REF_MIN_TRANZACTII_CK) violated
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', DATE '2026-09-30', 0, 30, 'INACTIVE');

-- 22.4.5 CK (prag sub 30 RON)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.CAMPANII_REFL_MIN_SUMA_RON_CK) violated
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', DATE '2026-09-30', 3, 25, 'INACTIVE');

-- 22.4.6 CK (status invalid)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.CAMPANII_REFERRAL_STATUS_CK) violated
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', DATE '2026-09-30', 3, 30, 'PAUSED');

-- 22.5.1 FK la DELETE (campanie cu invitatii)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.CAMPANII_INV_FK) violated - child record found
DELETE FROM Campanii_Referral
WHERE id = (SELECT MIN(campanie_id) FROM Invitatii_Referral);

-- 22.5.2 FK la DELETE (campanie cu recompense)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.CAMPANII_RECOMPENSE_FK) violated - child record found
DELETE FROM Campanii_Referral
WHERE id = (SELECT MIN(id_campanie) FROM Recompense_Referral_NM);


-- ============================================================
-- #23 - Recompense_Referral_NM
-- ============================================================

-- 23.1 CK (suma negativa)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.SUMA_POZITIVA_CK) violated
INSERT INTO Recompense_Referral_NM (id_recompensa, id_abonament, id_campanie, suma)
VALUES (100000001, 100, (SELECT MIN(id) FROM Campanii_Referral), -500);

-- 23.2 FK (id_abonament inexistent - id_recompensa unic 100000002 pentru a evita PK)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.ABONAMENTE_RECOMPENSE_FK) violated - parent key not found
INSERT INTO Recompense_Referral_NM (id_recompensa, id_abonament, id_campanie, suma)
VALUES (100000002, 999, (SELECT MIN(id) FROM Campanii_Referral), 700);


-- ============================================================
-- #24 - Invitatii_Referral
-- ============================================================

-- 24.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.INVITATII_REFERRAL_PK) violated
INSERT INTO Invitatii_Referral (id, client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT MIN(id) FROM Invitatii_Referral),
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Clienti WHERE nume = 'Vasilache' AND prenume = 'Elena'),
    (SELECT MIN(id) FROM Campanii_Referral),
    'PENDING', DATE '2026-11-01'
);

-- 24.2 NN (client_nou_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."INVITATII_REFERRAL"."CLIENT_NOU_ID")
INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    NULL,
    (SELECT MIN(id) FROM Campanii_Referral),
    'PENDING', DATE '2026-11-01'
);

-- 24.3.1 CK nivel de tabel (clientul se invita pe sine)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.INVITATII_REFERRAL_CLIENTI_CK) violated
INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT MIN(id) FROM Campanii_Referral),
    'PENDING', DATE '2026-11-01'
);

-- 24.3.2 CK (status invalid)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.INVITATII_REFERRAL_STATUS_CK) violated
INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Clienti WHERE nume = 'Vasilache' AND prenume = 'Elena'),
    (SELECT MIN(id) FROM Campanii_Referral),
    'ACCEPTED', DATE '2026-11-01'
);

-- 24.3.3 CK date la adaugare (data_invitatie in viitor, trigger trg_invitatii_ref_briu)
-- Eroare: ORA-20001: Data invalida: data_invitatie nu poate fi mai mare decat data curenta.
INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Clienti WHERE nume = 'Vasilache' AND prenume = 'Elena'),
    (SELECT MIN(id) FROM Campanii_Referral),
    'PENDING', DATE '2030-01-01'
);

-- 24.3.4 CK date la modificare (data_invitatie in viitor, trigger trg_invitatii_ref_briu)
-- Eroare: ORA-20001: Data invalida: data_invitatie nu poate fi mai mare decat data curenta.
UPDATE Invitatii_Referral
SET data_invitatie = DATE '2030-01-01'
WHERE id = (SELECT MIN(id) FROM Invitatii_Referral);

-- 24.4.1 FK (client_invita_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CLIENTI_INV_INVITA_FK) violated - parent key not found
INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    99999999,
    (SELECT id FROM Clienti WHERE nume = 'Vasilache' AND prenume = 'Elena'),
    (SELECT MIN(id) FROM Campanii_Referral),
    'PENDING', DATE '2026-11-01'
);

-- 24.4.2 FK (client_nou_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CLIENTI_INV_NOU_FK) violated - parent key not found
INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    99999999,
    (SELECT MIN(id) FROM Campanii_Referral),
    'PENDING', DATE '2026-11-01'
);

-- 24.4.3 FK (campanie_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CAMPANII_INV_FK) violated - parent key not found
INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Clienti WHERE nume = 'Vasilache' AND prenume = 'Elena'),
    9999,
    'PENDING', DATE '2026-11-01'
);

-- 24.4.4 FK la stergere (invitatie referita in Istoric_Referral)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.ISTORIC_REFERRAL_INV_R_FK) violated - child record found
DELETE FROM Invitatii_Referral
WHERE id = (SELECT MIN(invitatie_id) FROM Istoric_Referral);


-- ============================================================
-- #25 - Istoric_Referral
-- ============================================================

-- 25.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.ISTORIC_REFERRAL_PK) violated
INSERT INTO Istoric_Referral (id, suma, data_tranzactie, depozit_referinta_id, invitatie_id)
VALUES (
    (SELECT MIN(id) FROM Istoric_Referral),
    50, DATE '2026-12-01',
    (SELECT MIN(id) FROM Depozite WHERE nume_sursa = 'Revolut Referral'),
    (SELECT MIN(id) FROM Invitatii_Referral WHERE status = 'COMPLETED')
);

-- 25.2.1 NN (suma nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_REFERRAL"."SUMA")
INSERT INTO Istoric_Referral (id, suma, data_tranzactie, depozit_referinta_id, invitatie_id)
VALUES (
    Istoric_Referral_id_SEQ.NEXTVAL,
    NULL, DATE '2026-12-01',
    (SELECT MIN(id) FROM Depozite WHERE nume_sursa = 'Revolut Referral'),
    (SELECT MIN(id) FROM Invitatii_Referral WHERE status = 'COMPLETED')
);

-- 25.2.2 NN (data_tranzactie nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_REFERRAL"."DATA_TRANZACTIE")
INSERT INTO Istoric_Referral (id, suma, data_tranzactie, depozit_referinta_id, invitatie_id)
VALUES (
    Istoric_Referral_id_SEQ.NEXTVAL,
    50, NULL,
    (SELECT MIN(id) FROM Depozite WHERE nume_sursa = 'Revolut Referral'),
    (SELECT MIN(id) FROM Invitatii_Referral WHERE status = 'COMPLETED')
);

-- 25.2.3 NN (depozit_referinta_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_REFERRAL"."DEPOZIT_REFERINTA_ID")
INSERT INTO Istoric_Referral (id, suma, data_tranzactie, depozit_referinta_id, invitatie_id)
VALUES (
    Istoric_Referral_id_SEQ.NEXTVAL,
    50, DATE '2026-12-01',
    NULL,
    (SELECT MIN(id) FROM Invitatii_Referral WHERE status = 'COMPLETED')
);

-- 25.3 CK (suma = 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.ISTORIC_REFERRAL_SUMA_CK) violated
INSERT INTO Istoric_Referral (id, suma, data_tranzactie, depozit_referinta_id, invitatie_id)
VALUES (
    Istoric_Referral_id_SEQ.NEXTVAL,
    0, DATE '2026-12-01',
    (SELECT MIN(id) FROM Depozite WHERE nume_sursa = 'Revolut Referral'),
    (SELECT MIN(id) FROM Invitatii_Referral WHERE status = 'COMPLETED')
);