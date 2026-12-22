-- #7 - Tipuri_Carduri
-- (testele presupun tipurile de card si limitele din insert.sql)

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

-- 7.5 FK la DELETE (Metal e permis in Posibilitati_Carduri_NM, chiar daca nu exista carduri Metal)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.TIPURI_CARDURI_P_C_FK) violated - child record found
DELETE FROM Tipuri_Carduri
WHERE denumire = 'Metal';

-- #8 - Posibilitati_Carduri_NM
-- (testele presupun abonamentele din #1 si limitele din insert.sql; perechea Standard - Metal nu exista)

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

-- #9 - Carduri
-- (testele presupun conturile din #6 si cardurile din insert.sql; numerele 4000 0000 0000 0xxx nu exista)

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

-- 9.2.7 NN (status nul scris explicit; valoarea implicita 'ACTIVE' se aplica doar cand coloana lipseste)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CARDURI"."STATUS")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000207', DATE '2030-12-31', '123', '1234', NULL, DATE '2026-11-01'
);

-- 9.2.8 NN (data_emitere nula scrisa explicit; SYSDATE se aplica doar cand coloana lipseste)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."CARDURI"."DATA_EMITERE")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000208', DATE '2030-12-31', '123', '1234', 'ACTIVE', NULL
);

-- 9.3 UK (numar de card deja folosit de cardul 9.1)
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

-- 9.4.2 CK (numar de card cu 12 cifre: CHAR(16) il completeaza cu spatii, iar spatiile nu sunt cifre)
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

-- 9.5.1 CK data la INSERT (card emis in viitor, trigger-ul trg_carduri_BRIU)
-- Eroare: ORA-20009: Data invalida: ... nu poate fi in viitor.
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000509', DATE '2030-12-31', '123', '1234', 'ACTIVE', SYSDATE + 1
);

-- 9.5.2 CK data la UPDATE (mutarea emiterii unui card existent in viitor, acelasi trigger)
-- Eroare: ORA-20009: Data invalida: ... nu poate fi in viitor.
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

-- 9.6.3 FK la DELETE (card folosit la o plata; presupune platile din #11)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.CARDURI_PLATI_FK) violated - child record found
DELETE FROM Carduri
WHERE id = (SELECT MIN(card_id) FROM Plati);
