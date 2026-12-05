-- #1 - Abonamente
-- 1.1 PK (id duplicat)

INSERT INTO Abonamente (id, denumire, taxa_zilnica)
VALUES (100, 'Standard', 0);

-- 1.2 NN (denumire nulla)

INSERT INTO Abonamente (denumire, taxa_zilnica)
VALUES (NULL, 2);

-- 1.3 UK (denumire duplicata)

INSERT INTO Abonamente (denumire, taxa_zilnica)
VALUES ('Standard', 3);

-- 1.4.1 CK (taxa negativa)

INSERT INTO Abonamente (denumire, taxa_zilnica)
VALUES ('Plus', -1.50);

-- 1.4.2 CK (denumire invalida)

INSERT INTO Abonamente (denumire, taxa_zilnica)
VALUES ('Gold', 10);

-- 1.5 FK la DELETE (abonament referit de clienti)

DELETE FROM Abonamente
WHERE denumire = 'Standard';

-- #11 - Plati
-- 11.1 PK (id duplicat)

INSERT INTO Plati (
    id, card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
) VALUES (
    1100, 901, 402, 50, NULL,
    50.00, 0.00, NULL,
    DATE '2027-11-20', 'SUCCES', NULL
);

-- 11.2 NN (nume destinatie null)

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
) VALUES (
    901, 402, 50.00, NULL,
    50.00, 0.00, NULL,
    DATE '2027-11-20', 'SUCCES', NULL
);

-- 11.3.1 CK (suma_totala = 0)

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
) VALUES (
    901, 402, 0.00, 'Mega Image',
    0.00, 0.00, NULL,
    DATE '2027-11-20', 'SUCCES', NULL
);

-- 11.3.2 CK (suma_valuta negativa)

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
) VALUES (
    901, 402, 50.00, 'Mega Image',
    -10.00, 0.00, NULL,
    DATE '2027-11-20', 'SUCCES', NULL
);

-- 11.3.3 CK (suma_split_RON negativa)

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
) VALUES (
    901, 402, 50.00, 'Mega Image',
    50.00, -5.00, NULL,
    DATE '2027-11-20', 'SUCCES', NULL
);

-- 11.3.4 CK (rata_conversie <= 0)

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
) VALUES (
    901, 402, 50.00, 'Amazon EU',
    20.00, 149.40, 0,
    DATE '2027-11-20', 'SUCCES', NULL
);

-- 11.3.5 CK (status invalid)

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
) VALUES (
    901, 402, 50.00, 'Mega Image',
    50.00, 0.00, NULL,
    DATE '2027-11-20', 'PENDING', NULL
);

-- 11.3.6 CK nivel de tabel (status FAIL fara motiv_esuare)

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
) VALUES (
    901, 402, 50.00, 'eMAG',
    0.00, 0.00, NULL,
    DATE '2027-11-20', 'FAIL', NULL
);

-- 11.3.7 CK nivel de tabel (suma_valuta = 0 si suma_split_RON = 0)

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
) VALUES (
    901, 402, 50.00, 'Mega Image',
    0.00, 0.00, NULL,
    DATE '2027-11-20', 'SUCCES', NULL
);

-- 11.3.8 CK nivel de tabel (suma_split_RON > 0 fara rata_conversie)

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
) VALUES (
    901, 402, 50.00, 'Amazon EU',
    20.00, 149.40, NULL,
    DATE '2027-11-20', 'SUCCES', NULL
);

-- 11.3.9 CK date (data <= SYSDATE)

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
) VALUES (
    901, 402, 50.00, 'Amazon EU',
    20.00, 149.40, 2.4,
    DATE '2026-11-20', 'SUCCES', NULL
);

-- 11.4.1 FK (card_id inexistent)

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
) VALUES (
    9999999999, 402, 50.00, 'Mega Image',
    50.00, 0.00, NULL,
    DATE '2027-11-20', 'SUCCES', NULL
);

-- 11.4.2 FK (valuta_id inexistenta)

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
) VALUES (
    901, 9, 50.00, 'Mega Image',
    50.00, 0.00, NULL,
    DATE '2027-11-20', 'SUCCES', NULL
);

-- ============================================================
-- #19 - Portofele_Puncte
-- (testele presupun un client 'Georgescu Radu' FARA portofel si
--  clientul 'Popescu Andrei' CU portofel)
-- ============================================================

-- 19.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.PORTOFELE_PUNCTE_PK) violated on table COSTIN_DANIEL_MIH_SCHEMA_P5DB1.PORTOFELE_PUNCTE columns (ID)
INSERT INTO Portofele_Puncte (id, client_id, sold, data_creare)
VALUES ((SELECT MIN(id) FROM Portofele_Puncte),
        (SELECT id FROM Clienti WHERE nume = 'Georgescu' AND prenume = 'Radu'),
        100, DATE '2027-03-01');

-- 19.2.1 NN (client_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("COSTIN_DANIEL_MIH_SCHEMA_P5DB1"."PORTOFELE_PUNCTE"."CLIENT_ID")
INSERT INTO Portofele_Puncte (client_id, sold, data_creare)
VALUES (NULL, 100, DATE '2027-03-01');

-- 19.2.2 NN (sold nul)
-- Eroare: ORA-01400: cannot insert NULL into ("COSTIN_DANIEL_MIH_SCHEMA_P5DB1"."PORTOFELE_PUNCTE"."SOLD")
INSERT INTO Portofele_Puncte (client_id, sold, data_creare)
SELECT cl.id, NULL, DATE '2027-03-01'
FROM Clienti cl
WHERE cl.nume = 'Georgescu' AND cl.prenume = 'Radu';

-- 19.2.3 NN (data_creare nula)
-- Eroare: ORA-01400: cannot insert NULL into ("COSTIN_DANIEL_MIH_SCHEMA_P5DB1"."PORTOFELE_PUNCTE"."DATA_CREARE")
INSERT INTO Portofele_Puncte (client_id, sold, data_creare)
SELECT cl.id, 100, NULL
FROM Clienti cl
WHERE cl.nume = 'Georgescu' AND cl.prenume = 'Radu';

-- 19.3 UK (client cu portofel deja existent)
-- Eroare: ORA-00001: unique constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.PORTOFELE_PUNCTE_CLIENT_ID_UK) violated on table COSTIN_DANIEL_MIH_SCHEMA_P5DB1.PORTOFELE_PUNCTE columns (CLIENT_ID)
INSERT INTO Portofele_Puncte (client_id, sold, data_creare)
SELECT cl.id, 100, DATE '2027-03-01'
FROM Clienti cl
WHERE cl.nume = 'Popescu' AND cl.prenume = 'Andrei';

-- 19.4 CK (sold negativ)
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.PORTOFELE_PUNCTE_SOLD_CK) violated
INSERT INTO Portofele_Puncte (client_id, sold, data_creare)
SELECT cl.id, -10, DATE '2027-03-01'
FROM Clienti cl
WHERE cl.nume = 'Georgescu' AND cl.prenume = 'Radu';

-- 19.5.1 FK la INSERT (client inexistent)
-- Eroare: ORA-02291: integrity constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.CLIENTI_PORTOFELE_PUNCTE_FK) violated - parent key not found
INSERT INTO Portofele_Puncte (client_id, sold, data_creare)
VALUES (99999999, 100, DATE '2027-03-01');

-- 19.5.2 FK la DELETE (client cu portofel)
-- Eroare: ORA-02292: integrity constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.CLIENTI_PORTOFELE_PUNCTE_FK) violated - child record found
DELETE FROM Clienti
WHERE nume = 'Popescu' AND prenume = 'Andrei';

-- ============================================================
-- #20 - Optiuni_Rascumparare
-- ============================================================

-- 20.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.OPTIUNI_RASCUMPARARE_PK) violated on table COSTIN_DANIEL_MIH_SCHEMA_P5DB1.OPTIUNI_RASCUMPARARE columns (ID)
INSERT INTO Optiuni_Rascumparare (id, denumire, cost, stoc_disponibil)
VALUES ((SELECT MIN(id) FROM Optiuni_Rascumparare), 'Test PK', 100, 10);

-- 20.2.1 NN (denumire nula)
-- Eroare: ORA-01400: cannot insert NULL into ("COSTIN_DANIEL_MIH_SCHEMA_P5DB1"."OPTIUNI_RASCUMPARARE"."DENUMIRE")
INSERT INTO Optiuni_Rascumparare (denumire, cost, stoc_disponibil)
VALUES (NULL, 100, 10);

-- 20.2.2 NN (cost nul)
-- Eroare: ORA-01400: cannot insert NULL into ("COSTIN_DANIEL_MIH_SCHEMA_P5DB1"."OPTIUNI_RASCUMPARARE"."COST")
INSERT INTO Optiuni_Rascumparare (denumire, cost, stoc_disponibil)
VALUES ('Test cost nul', NULL, 10);

-- 20.2.3 NN (stoc_disponibil nul)
-- Eroare: ORA-01400: cannot insert NULL into ("COSTIN_DANIEL_MIH_SCHEMA_P5DB1"."OPTIUNI_RASCUMPARARE"."STOC_DISPONIBIL")
INSERT INTO Optiuni_Rascumparare (denumire, cost, stoc_disponibil)
VALUES ('Test stoc nul', 100, NULL);

-- 20.3 UK (denumire duplicata)
-- Eroare: ORA-00001: unique constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.OPTIUNI_RASC_DENUMIRE_UK) violated on table COSTIN_DANIEL_MIH_SCHEMA_P5DB1.OPTIUNI_RASCUMPARARE columns (DENUMIRE)
INSERT INTO Optiuni_Rascumparare (denumire, cost, stoc_disponibil)
VALUES ('Cafea gratuita', 900, 10);

-- 20.4.1 CK (cost = 0)
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.OPTIUNI_RASCUMPARARE_COST_CK) violated
INSERT INTO Optiuni_Rascumparare (denumire, cost, stoc_disponibil)
VALUES ('Test cost zero', 0, 10);

-- 20.4.2 CK (stoc negativ)
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.STOC_DISPONIBIL_CK) violated
INSERT INTO Optiuni_Rascumparare (denumire, cost, stoc_disponibil)
VALUES ('Test stoc negativ', 100, -1);

-- 20.5 FK la DELETE (optiune rascumparata, referita de Tranzactii_Puncte)
-- Eroare: ORA-02292: integrity constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.OPTIUNI_RAS_T_P_FK) violated - child record found
DELETE FROM Optiuni_Rascumparare
WHERE denumire = 'Cafea gratuita';

-- ============================================================
-- #21 - Tranzactii_Puncte
-- ============================================================

-- 21.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TRANZACTII_PUNCTE_PK) violated on table COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TRANZACTII_PUNCTE columns (ID)
INSERT INTO Tranzactii_Puncte
    (id, suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES ((SELECT MIN(id) FROM Tranzactii_Puncte),
        50, 'CASTIGARE', DATE '2027-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.2.1 NN (suma nula)
-- Eroare: ORA-01400: cannot insert NULL into ("COSTIN_DANIEL_MIH_SCHEMA_P5DB1"."TRANZACTII_PUNCTE"."SUMA")
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (NULL, 'CASTIGARE', DATE '2027-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.2.2 NN (tip_operatiune nul)
-- Eroare: ORA-01400: cannot insert NULL into ("COSTIN_DANIEL_MIH_SCHEMA_P5DB1"."TRANZACTII_PUNCTE"."TIP_OPERATIUNE")
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, NULL, DATE '2027-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.2.3 NN (data_tranzactie nula)
-- Eroare: ORA-01400: cannot insert NULL into ("COSTIN_DANIEL_MIH_SCHEMA_P5DB1"."TRANZACTII_PUNCTE"."DATA_TRANZACTIE")
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', NULL,
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.2.4 NN (portofel_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("COSTIN_DANIEL_MIH_SCHEMA_P5DB1"."TRANZACTII_PUNCTE"."PORTOFEL_ID")
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', DATE '2027-02-01',
        NULL, (SELECT MIN(id) FROM Plati), NULL);

-- 21.3 CK (suma = 0)
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TRANZACTII_PUNCTE_SUMA_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (0, 'CASTIGARE', DATE '2027-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.4.1 CK (tip_operatiune invalid, constrangerile active)
-- Oracle raporteaza constrangerea de nivel de tabel, care acopera si aceasta valoare.
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TRANZACTII_PUNCTE_TIP_REF_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'BONUS', DATE '2027-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.4.2 CK (tip_operatiune invalid, doar tip_operatiune_ck activ)
-- Se dezactiveaza temporar constrangerea de nivel de tabel, ca sa se vada cea pe coloana.
ALTER TABLE Tranzactii_Puncte DISABLE CONSTRAINT Tranzactii_Puncte_tip_ref_ck;

-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TIP_OPERATIUNE_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'BONUS', DATE '2027-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

ALTER TABLE Tranzactii_Puncte ENABLE CONSTRAINT Tranzactii_Puncte_tip_ref_ck;

-- 21.5.1 CK nivel de tabel (CASTIGARE fara plata)
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TRANZACTII_PUNCTE_TIP_REF_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', DATE '2027-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), NULL, NULL);

-- 21.5.2 CK nivel de tabel (CASTIGARE cu plata si optiune)
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TRANZACTII_PUNCTE_TIP_REF_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', DATE '2027-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati),
        (SELECT MIN(id) FROM Optiuni_Rascumparare));

-- 21.5.3 CK nivel de tabel (RASCUMPARARE fara optiune)
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TRANZACTII_PUNCTE_TIP_REF_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (-50, 'RASCUMPARARE', DATE '2027-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), NULL, NULL);

-- 21.5.4 CK nivel de tabel (RASCUMPARARE cu plata si optiune)
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TRANZACTII_PUNCTE_TIP_REF_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (-50, 'RASCUMPARARE', DATE '2027-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati),
        (SELECT MIN(id) FROM Optiuni_Rascumparare));

-- 21.6.1 FK la INSERT (portofel inexistent)
-- Eroare: ORA-02291: integrity constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.PORTOFELE_PCT_T_P_FK) violated - parent key not found
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', DATE '2027-02-01',
        99999999, (SELECT MIN(id) FROM Plati), NULL);

-- 21.6.2 FK la INSERT (plata inexistenta)
-- Eroare: ORA-02291: integrity constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.PLATI_TRANZACTII_PUNCTE_FK) violated - parent key not found
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', DATE '2027-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), 99999999999, NULL);

-- 21.6.3 FK la INSERT (optiune inexistenta)
-- Eroare: ORA-02291: integrity constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.OPTIUNI_RAS_T_P_FK) violated - parent key not found
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (-50, 'RASCUMPARARE', DATE '2027-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), NULL, 9999999999);

-- 21.6.4 FK la DELETE (portofel cu tranzactii)
-- Eroare: ORA-02292: integrity constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.PORTOFELE_PCT_T_P_FK) violated - child record found
DELETE FROM Portofele_Puncte
WHERE id = (SELECT MIN(portofel_id) FROM Tranzactii_Puncte);

-- 21.6.5 FK la DELETE (optiune rascumparata)
-- Eroare: ORA-02292: integrity constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.OPTIUNI_RAS_T_P_FK) violated - child record found
DELETE FROM Optiuni_Rascumparare
WHERE id = (SELECT MIN(optiune_rascumparare_id) FROM Tranzactii_Puncte);