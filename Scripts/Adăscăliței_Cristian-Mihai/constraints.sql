-- #1 - Abonamente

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


-- #11 - Plati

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