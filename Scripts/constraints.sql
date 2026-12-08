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

-- #7 - Tipuri_Carduri
-- (testele presupun tipurile de card si limitele din insert.sql)

-- 7.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (TIPURI_CARDURI_PK) violated
INSERT INTO Tipuri_Carduri (id, denumire, limita_tranzactie)
VALUES ((SELECT MIN(id) FROM Tipuri_Carduri), 'Test PK', 1000);

-- 7.2.1 NN (denumire nula)
-- Eroare: ORA-01400: cannot insert NULL into ("..."."TIPURI_CARDURI"."DENUMIRE")
INSERT INTO Tipuri_Carduri (denumire, limita_tranzactie)
VALUES (NULL, 1000);

-- 7.2.2 NN (limita_tranzactie nula)
-- Eroare: ORA-01400: cannot insert NULL into ("..."."TIPURI_CARDURI"."LIMITA_TRANZACTIE")
INSERT INTO Tipuri_Carduri (denumire, limita_tranzactie)
VALUES ('Test limita nula', NULL);

-- 7.3 UK (denumire duplicata)
-- Eroare: ORA-00001: unique constraint (TIPURI_CARDURI_DENUMIRE_UK) violated
INSERT INTO Tipuri_Carduri (denumire, limita_tranzactie)
VALUES ('Standard', 15000);

-- 7.4 CK (limita_tranzactie = 0)
-- Eroare: ORA-02290: check constraint (TIPURI_CARDURI_LIMITA_CK) violated
INSERT INTO Tipuri_Carduri (denumire, limita_tranzactie)
VALUES ('Test limita zero', 0);

-- 7.5 FK la DELETE (Metal e permis in Posibilitati_Carduri_NM, chiar daca nu exista carduri Metal)
-- Eroare: ORA-02292: integrity constraint (TIPURI_CARDURI_P_C_FK) violated - child record found
DELETE FROM Tipuri_Carduri
WHERE denumire = 'Metal';

-- #8 - Posibilitati_Carduri_NM
-- (testele presupun abonamentele din #1 si limitele din insert.sql; perechea Standard - Metal nu exista)

-- 8.1 PK (perechea Standard - Standard exista deja)
-- Eroare: ORA-00001: unique constraint (POSIBILITATI_CARDURI_NM_PK) violated
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    2
);

-- 8.2.1 NN (abonament_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("..."."POSIBILITATI_CARDURI_NM"."ABONAMENT_ID")
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    NULL,
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Metal'),
    1
);

-- 8.2.2 NN (tip_card_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("..."."POSIBILITATI_CARDURI_NM"."TIP_CARD_ID")
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    NULL,
    1
);

-- 8.2.3 NN (max_carduri_permise nul)
-- Eroare: ORA-01400: cannot insert NULL into ("..."."POSIBILITATI_CARDURI_NM"."MAX_CARDURI_PERMISE")
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Metal'),
    NULL
);

-- 8.3.1 CK (limita 0)
-- Eroare: ORA-02290: check constraint (MAX_CARDURI_PERMISE_CK) violated
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Metal'),
    0
);

-- 8.3.2 CK (limita peste 20)
-- Eroare: ORA-02290: check constraint (MAX_CARDURI_PERMISE_CK) violated
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Metal'),
    21
);

-- 8.4.1 FK la INSERT (abonament inexistent)
-- Eroare: ORA-02291: integrity constraint (ABONAMENTE_P_C_FK) violated - parent key not found
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    999,
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Metal'),
    1
);

-- 8.4.2 FK la INSERT (tip de card inexistent)
-- Eroare: ORA-02291: integrity constraint (TIPURI_CARDURI_P_C_FK) violated - parent key not found
INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    999,
    1
);

-- #9 - Carduri
-- (testele presupun conturile din #6 si cardurile din insert.sql; numerele 4000 0000 0000 0xxx nu exista)

-- 9.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (CARDURI_PK) violated
INSERT INTO Carduri (id, cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Carduri),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000101', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.2.1 NN (cont_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("..."."CARDURI"."CONT_ID")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    NULL,
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000201', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.2.2 NN (tip_card_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("..."."CARDURI"."TIP_CARD_ID")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    NULL,
    '4000000000000202', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.2.3 NN (numar_card nul)
-- Eroare: ORA-01400: cannot insert NULL into ("..."."CARDURI"."NUMAR_CARD")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    NULL, DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.2.4 NN (data_expirare nula)
-- Eroare: ORA-01400: cannot insert NULL into ("..."."CARDURI"."DATA_EXPIRARE")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000204', NULL, '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.2.5 NN (cvv nul)
-- Eroare: ORA-01400: cannot insert NULL into ("..."."CARDURI"."CVV")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000205', DATE '2030-12-31', NULL, '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.2.6 NN (pin nul)
-- Eroare: ORA-01400: cannot insert NULL into ("..."."CARDURI"."PIN")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000206', DATE '2030-12-31', '123', NULL, 'ACTIVE', DATE '2026-11-01'
);

-- 9.2.7 NN (status nul scris explicit; valoarea implicita 'ACTIVE' se aplica doar cand coloana lipseste)
-- Eroare: ORA-01400: cannot insert NULL into ("..."."CARDURI"."STATUS")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000207', DATE '2030-12-31', '123', '1234', NULL, DATE '2026-11-01'
);

-- 9.2.8 NN (data_emitere nula scrisa explicit; SYSDATE se aplica doar cand coloana lipseste)
-- Eroare: ORA-01400: cannot insert NULL into ("..."."CARDURI"."DATA_EMITERE")
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000208', DATE '2030-12-31', '123', '1234', 'ACTIVE', NULL
);

-- 9.3 UK (numar de card deja folosit de cardul 9.1)
-- Eroare: ORA-00001: unique constraint (CARDURI_NUMAR_CARD_UK) violated
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4111222233334444', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.4.1 CK (numar de card cu litere)
-- Eroare: ORA-02290: check constraint (CARDURI_NUMAR_CARD_CK) violated
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000ABCD00000401', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.4.2 CK (numar de card cu 12 cifre: CHAR(16) il completeaza cu spatii, iar spatiile nu sunt cifre)
-- Eroare: ORA-02290: check constraint (CARDURI_NUMAR_CARD_CK) violated
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '400000000402', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.4.3 CK (CVV din doua cifre)
-- Eroare: ORA-02290: check constraint (CARDURI_CVV_CK) violated
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000403', DATE '2030-12-31', '47', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.4.4 CK (PIN cu litere)
-- Eroare: ORA-02290: check constraint (CARDURI_PIN_CK) violated
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000404', DATE '2030-12-31', '123', '12a4', 'ACTIVE', DATE '2026-11-01'
);

-- 9.4.5 CK (status invalid)
-- Eroare: ORA-02290: check constraint (CARDURI_STATUS_CK) violated
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000405', DATE '2030-12-31', '123', '1234', 'BLOCKED', DATE '2026-11-01'
);

-- 9.4.6 CK nivel de tabel (cardul expira inainte sa fie emis)
-- Eroare: ORA-02290: check constraint (CARDURI_EXPIRARE_CK) violated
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
    '4000000000000501', DATE '2030-12-31', '123', '1234', 'ACTIVE', SYSDATE + 1
);

-- 9.5.2 CK data la UPDATE (mutarea emiterii unui card existent in viitor, acelasi trigger)
-- Eroare: ORA-20009: Data invalida: ... nu poate fi in viitor.
UPDATE Carduri
SET data_emitere = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM Carduri);

-- 9.6.1 FK la INSERT (cont curent inexistent)
-- Eroare: ORA-02291: integrity constraint (CONTURI_CURENTE_CARDURI_FK) violated - parent key not found
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    999999999,
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4000000000000601', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.6.2 FK la INSERT (tip de card inexistent)
-- Eroare: ORA-02291: integrity constraint (TIPURI_CARDURI_CARDURI_FK) violated - parent key not found
INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    999,
    '4000000000000602', DATE '2030-12-31', '123', '1234', 'ACTIVE', DATE '2026-11-01'
);

-- 9.6.3 FK la DELETE (card folosit la o plata; presupune platile din #11)
-- Eroare: ORA-02292: integrity constraint (CARDURI_PLATI_FK) violated - child record found
DELETE FROM Carduri
WHERE id = (SELECT MIN(card_id) FROM Plati);

-- #10 - Depozite
-- (testele presupun depozitele din insert.sql si cel putin un cont curent)
-- ============================================================

-- 10.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (DEPOZITE_PK) violated
INSERT INTO Depozite (id, cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Depozite), (SELECT MIN(id) FROM Conturi_Curente), 100, 'BCR - test', DATE '2026-11-01', 'SUCCESS', NULL);

-- 10.2.1 NN (cont_id nul)
-- Eroare: ORA-01400: cannot insert NULL into (DEPOZITE.CONT_ID)
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES (NULL, 100, 'BCR - test', DATE '2026-11-01', 'SUCCESS', NULL);

-- 10.2.2 NN (suma nul)
-- Eroare: ORA-01400: cannot insert NULL into (DEPOZITE.SUMA)
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), NULL, 'BCR - test', DATE '2026-11-01', 'SUCCESS', NULL);

-- 10.2.3 NN (nume_sursa nul)
-- Eroare: ORA-01400: cannot insert NULL into (DEPOZITE.NUME_SURSA)
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, NULL, DATE '2026-11-01', 'SUCCESS', NULL);

-- 10.2.4 NN (data_tranzactie nul)
-- Eroare: ORA-01400: cannot insert NULL into (DEPOZITE.DATA_TRANZACTIE)
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, 'BCR - test', NULL, 'SUCCESS', NULL);

-- 10.2.5 NN (status nul)
-- Eroare: ORA-01400: cannot insert NULL into (DEPOZITE.STATUS)
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, 'BCR - test', DATE '2026-11-01', NULL, NULL);

-- 10.3.1 CK (suma zero)
-- Eroare: ORA-02290: check constraint violated (CHECK (suma > 0))
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 0, 'BCR - test', DATE '2026-11-01', 'SUCCESS', NULL);

-- 10.3.2 CK (nume sursa de un caracter)
-- Eroare: ORA-02290: check constraint (DEPOZITE_NUME_SURSA_CK) violated
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, 'X', DATE '2026-11-01', 'SUCCESS', NULL);

-- 10.3.3 CK (status invalid)
-- Eroare: ORA-02290: check constraint (DEPOZITE_STATUS_CK) violated
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, 'BCR - test', DATE '2026-11-01', 'PENDING', NULL);

-- 10.3.4 CK nivel de tabel (depozit reusit, dar cu motiv de esuare)
-- Eroare: ORA-02290: check constraint (DEPOZITE_MOTIV_ESUARE_CK) violated
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, 'BCR - test', DATE '2026-11-01', 'SUCCESS', 'Fonduri insuficiente');

-- 10.3.5 CK nivel de tabel (depozit esuat, fara motiv)
-- Eroare: ORA-02290: check constraint (DEPOZITE_MOTIV_ESUARE_CK) violated
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, 'BCR - test', DATE '2026-11-01', 'FAIL', NULL);

-- 10.4.1 CK data la INSERT (depozit in viitor, trigger-ul trg_depozite_BRIU)
-- Eroare: ORA-20012: Data invalida: ... nu poate fi in viitor.
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Conturi_Curente), 100, 'BCR - test', SYSDATE + 1, 'SUCCESS', NULL);

-- 10.4.2 CK data la UPDATE (mutarea unui depozit existent in viitor, acelasi trigger)
-- Eroare: ORA-20012: Data invalida: ... nu poate fi in viitor.
UPDATE Depozite
SET data_tranzactie = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM Depozite);

-- 10.5.1 FK la INSERT (cont inexistent)
-- Eroare: ORA-02291: integrity constraint (DEPOZITE_CONT_ID_FK) violated - parent key not found
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
VALUES (999999999, 100, 'BCR - test', DATE '2026-11-01', 'SUCCESS', NULL);

-- 10.5.2 FK la DELETE (depozitul de bonus e referit in Istoric_Referral)
-- Eroare: ORA-02292: integrity constraint (DEPOZITE_ISTORIC_REFERRAL_FK) violated - child record found
DELETE FROM Depozite
WHERE nume_sursa = 'Revolut Referral';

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

-- #17 - Tranzactii_Economii
-- 17.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (TRANZACTII_ECONOMII_PK) violated

INSERT INTO Tranzactii_Economii (id, cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Tranzactii_Economii),
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    100, 'DEPUNERE', 'SUCCESS', DATE '2026-11-01', NULL
);

-- 17.2 NN (suma nula)
-- Eroare: ORA-01400: cannot insert NULL into (TRANZACTII_ECONOMII.SUMA)

INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    NULL, 'DEPUNERE', 'SUCCESS', DATE '2026-11-01', NULL
);

-- 17.3.1 CK (suma = 0)
-- Eroare: ORA-02290: check constraint (TRANZACTII_ECONOMII_SUMA_CK) violated

INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    0, 'DEPUNERE', 'SUCCESS', DATE '2026-11-01', NULL
);

-- 17.3.2 CK (tip_operatiune invalid)
-- Eroare: ORA-02290: check constraint (TRANZACTII_ECONOMII_TIP_CK) violated

INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    100, 'TRANSFER', 'SUCCESS', DATE '2026-11-01', NULL
);

-- 17.3.3 CK (status invalid)
-- Eroare: ORA-02290: check constraint (TRANZACTII_ECONOMII_MOTIV_CK) violated

INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    100, 'DEPUNERE', 'PENDING', DATE '2026-11-01', NULL
);

-- 17.3.4 CK nivel de tabel (status SUCCESS cu motiv_esuare)
-- Eroare: ORA-02290: check constraint (TRANZACTII_ECONOMII_MOTIV_CK) violated

INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    100, 'DEPUNERE', 'SUCCESS', DATE '2026-11-01', 'Fonduri insuficiente'
);

-- 17.3.5 CK nivel de tabel (status FAIL fara motiv_esuare)
-- Eroare: ORA-02290: check constraint (TRANZACTII_ECONOMII_MOTIV_CK) violated

INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    100, 'DEPUNERE', 'FAIL', DATE '2026-11-01', NULL
);

-- 17.3.6 CK date la adaugare (data_tranzactie in viitor)
-- Eroare: ORA-20010: Data invalida: 01.01.2030 00:00:00 nu poate fi mai mare decat data curenta.

INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Conturi_Economii),
    100, 'DEPUNERE', 'SUCCESS', DATE '2030-01-01', NULL
);

-- 17.3.7 CK date la modificare (data_tranzactie in viitor)
-- Eroare: ORA-20010: Data invalida: 01.01.2030 00:00:00 nu poate fi mai mare decat data curenta.

UPDATE Tranzactii_Economii
SET data_tranzactie = DATE '2030-01-01'
WHERE id = (SELECT MIN(id) FROM Tranzactii_Economii);

-- 17.4.1 FK (cont_curent_id inexistent)
-- Eroare: ORA-02291: integrity constraint (CONTURI_CUR_TRANZ_EC_FK) violated - parent key not found

INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    999999999, (SELECT MIN(id) FROM Conturi_Economii),
    100, 'DEPUNERE', 'SUCCESS', DATE '2026-11-01', NULL
);

-- 17.4.2 FK (cont_economii_id inexistent)
-- Eroare: ORA-02291: integrity constraint (CONTURI_ECON_TRANZ_EC_FK) violated - parent key not found

INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente), 999999999,
    100, 'DEPUNERE', 'SUCCESS', DATE '2026-11-01', NULL
);

-- 17.4.3 FK la stergere (cont de economii care are tranzactii)
-- Eroare: ORA-02292: integrity constraint (CONTURI_ECON_TRANZ_EC_FK) violated - child record found

DELETE FROM Conturi_Economii
WHERE id = (SELECT MIN(cont_economii_id) FROM Tranzactii_Economii);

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
        100, DATE '2026-03-01');

-- 19.2.1 NN (client_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("COSTIN_DANIEL_MIH_SCHEMA_P5DB1"."PORTOFELE_PUNCTE"."CLIENT_ID")
INSERT INTO Portofele_Puncte (client_id, sold, data_creare)
VALUES (NULL, 100, DATE '2026-03-01');

-- 19.2.2 NN (sold nul)
-- Eroare: ORA-01400: cannot insert NULL into ("COSTIN_DANIEL_MIH_SCHEMA_P5DB1"."PORTOFELE_PUNCTE"."SOLD")
INSERT INTO Portofele_Puncte (client_id, sold, data_creare)
SELECT cl.id, NULL, DATE '2026-03-01'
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
SELECT cl.id, 100, DATE '2026-03-01'
FROM Clienti cl
WHERE cl.nume = 'Popescu' AND cl.prenume = 'Andrei';

-- 19.4 CK (sold negativ)
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.PORTOFELE_PUNCTE_SOLD_CK) violated
INSERT INTO Portofele_Puncte (client_id, sold, data_creare)
SELECT cl.id, -10, DATE '2026-03-01'
FROM Clienti cl
WHERE cl.nume = 'Georgescu' AND cl.prenume = 'Radu';

-- 19.5.1 FK la INSERT (client inexistent)
-- Eroare: ORA-02291: integrity constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.CLIENTI_PORTOFELE_PUNCTE_FK) violated - parent key not found
INSERT INTO Portofele_Puncte (client_id, sold, data_creare)
VALUES (99999999, 100, DATE '2026-03-01');

-- 19.5.2 FK la DELETE (client cu portofel)
-- Eroare: ORA-02292: integrity constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.CLIENTI_PORTOFELE_PUNCTE_FK) violated - child record found
DELETE FROM Clienti
WHERE nume = 'Popescu' AND prenume = 'Andrei';

-- 19.6.1 CK data la INSERT (portofel creat in viitor, trigger-ul trg_portofele_puncte_BRIU)
-- 19.6.1: -- Eroare: ORA-20001: Data invalida: 09.12.2026 13:43:42 nu poate fi in viitor.
INSERT INTO Portofele_Puncte (client_id, sold, data_creare)
SELECT cl.id, 100, SYSDATE + 1
FROM Clienti cl
WHERE cl.nume = 'Georgescu' AND cl.prenume = 'Radu';

-- 19.6.2 CK data la UPDATE (mutarea unui portofel existent in viitor, acelasi trigger)
-- 19.6.2: -- Eroare: ORA-20001: Data invalida: 07.01.2027 13:43:42 nu poate fi in viitor.
UPDATE Portofele_Puncte
SET data_creare = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM Portofele_Puncte);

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
        50, 'CASTIGARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.2.1 NN (suma nula)
-- Eroare: ORA-01400: cannot insert NULL into ("COSTIN_DANIEL_MIH_SCHEMA_P5DB1"."TRANZACTII_PUNCTE"."SUMA")
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (NULL, 'CASTIGARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.2.2 NN (tip_operatiune nul)
-- Eroare: ORA-01400: cannot insert NULL into ("COSTIN_DANIEL_MIH_SCHEMA_P5DB1"."TRANZACTII_PUNCTE"."TIP_OPERATIUNE")
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, NULL, DATE '2026-02-01',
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
VALUES (50, 'CASTIGARE', DATE '2026-02-01',
        NULL, (SELECT MIN(id) FROM Plati), NULL);

-- 21.3 CK (suma = 0)
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TRANZACTII_PUNCTE_SUMA_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (0, 'CASTIGARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.4.1 CK (tip_operatiune invalid, constrangerile active)
-- Oracle raporteaza constrangerea de nivel de tabel, care acopera si aceasta valoare.
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TRANZACTII_PUNCTE_TIP_REF_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'BONUS', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.4.2 CK (tip_operatiune invalid, doar tip_operatiune_ck activ)
-- Se dezactiveaza temporar constrangerea de nivel de tabel, ca sa se vada cea pe coloana.
ALTER TABLE Tranzactii_Puncte DISABLE CONSTRAINT Tranzactii_Puncte_tip_ref_ck;

-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TIP_OPERATIUNE_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'BONUS', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

ALTER TABLE Tranzactii_Puncte ENABLE CONSTRAINT Tranzactii_Puncte_tip_ref_ck;

-- 21.5.1 CK nivel de tabel (CASTIGARE fara plata)
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TRANZACTII_PUNCTE_TIP_REF_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), NULL, NULL);

-- 21.5.2 CK nivel de tabel (CASTIGARE cu plata si optiune)
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TRANZACTII_PUNCTE_TIP_REF_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati),
        (SELECT MIN(id) FROM Optiuni_Rascumparare));

-- 21.5.3 CK nivel de tabel (RASCUMPARARE fara optiune)
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TRANZACTII_PUNCTE_TIP_REF_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (-50, 'RASCUMPARARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), NULL, NULL);

-- 21.5.4 CK nivel de tabel (RASCUMPARARE cu plata si optiune)
-- Eroare: ORA-02290: check constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.TRANZACTII_PUNCTE_TIP_REF_CK) violated
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (-50, 'RASCUMPARARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati),
        (SELECT MIN(id) FROM Optiuni_Rascumparare));

-- 21.6.1 FK la INSERT (portofel inexistent)
-- Eroare: ORA-02291: integrity constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.PORTOFELE_PCT_T_P_FK) violated - parent key not found
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', DATE '2026-02-01',
        99999999, (SELECT MIN(id) FROM Plati), NULL);

-- 21.6.2 FK la INSERT (plata inexistenta)
-- Eroare: ORA-02291: integrity constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.PLATI_TRANZACTII_PUNCTE_FK) violated - parent key not found
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), 99999999999, NULL);

-- 21.6.3 FK la INSERT (optiune inexistenta)
-- Eroare: ORA-02291: integrity constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.OPTIUNI_RAS_T_P_FK) violated - parent key not found
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (-50, 'RASCUMPARARE', DATE '2026-02-01',
        (SELECT MIN(id) FROM Portofele_Puncte), NULL, 9999999999);

-- 21.6.4 FK la DELETE (portofel cu tranzactii)
-- Eroare: ORA-02292: integrity constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.PORTOFELE_PCT_T_P_FK) violated - child record found
DELETE FROM Portofele_Puncte
WHERE id = (SELECT MIN(portofel_id) FROM Tranzactii_Puncte);

-- 21.6.5 FK la DELETE (optiune rascumparata)
-- Eroare: ORA-02292: integrity constraint (COSTIN_DANIEL_MIH_SCHEMA_P5DB1.OPTIUNI_RAS_T_P_FK) violated - child record found
DELETE FROM Optiuni_Rascumparare
WHERE id = (SELECT MIN(optiune_rascumparare_id) FROM Tranzactii_Puncte);

-- 21.7.1 CK data la INSERT (tranzactie in viitor, trigger-ul trg_tranzactii_puncte_BRIU)
-- 21.7.1: -- Eroare: ORA-20002: Data invalida: 09.12.2026 13:43:42 nu poate fi in viitor.
INSERT INTO Tranzactii_Puncte
    (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
VALUES (50, 'CASTIGARE', SYSDATE + 1,
        (SELECT MIN(id) FROM Portofele_Puncte), (SELECT MIN(id) FROM Plati), NULL);

-- 21.7.2 CK data la UPDATE (mutarea unei tranzactii existente in viitor, acelasi trigger)
-- 21.7.2: -- Eroare: ORA-20002: Data invalida: 07.01.2027 13:43:42 nu poate fi in viitor.
UPDATE Tranzactii_Puncte
SET data_tranzactie = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM Tranzactii_Puncte);

SELECT trigger_name, status FROM user_triggers WHERE trigger_name LIKE '%BRIU%';

-- ============================================================
-- #22 - Campanii_Referral
-- (testele presupun campaniile din insert.sql)
-- ============================================================

-- 22.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (CAMPANII_REFERRAL_PK) violated
INSERT INTO Campanii_Referral (id, denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ((SELECT MIN(id) FROM Campanii_Referral), 'Campanie test', DATE '2026-09-01', DATE '2026-09-30', 3, 30, 'INACTIVE');

-- 22.2.1 NN (denumire nul)
-- Eroare: ORA-01400: cannot insert NULL into (CAMPANII_REFERRAL.DENUMIRE)
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES (NULL, DATE '2026-09-01', DATE '2026-09-30', 3, 30, 'INACTIVE');

-- 22.2.2 NN (data_inceput nul)
-- Eroare: ORA-01400: cannot insert NULL into (CAMPANII_REFERRAL.DATA_INCEPUT)
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', NULL, DATE '2026-09-30', 3, 30, 'INACTIVE');

-- 22.2.3 NN (data_sfarsit nul)
-- Eroare: ORA-01400: cannot insert NULL into (CAMPANII_REFERRAL.DATA_SFARSIT)
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', NULL, 3, 30, 'INACTIVE');

-- 22.2.4 NN (min_tranzactii nul)
-- Eroare: ORA-01400: cannot insert NULL into (CAMPANII_REFERRAL.MIN_TRANZACTII)
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', DATE '2026-09-30', NULL, 30, 'INACTIVE');

-- 22.2.5 NN (min_suma_ron nul)
-- Eroare: ORA-01400: cannot insert NULL into (CAMPANII_REFERRAL.MIN_SUMA_RON)
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', DATE '2026-09-30', 3, NULL, 'INACTIVE');

-- 22.2.6 NN (status nul)
-- Eroare: ORA-01400: cannot insert NULL into (CAMPANII_REFERRAL.STATUS)
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', DATE '2026-09-30', 3, 30, NULL);

-- 22.3 UK (aceeasi campanie cu aceeasi data de inceput)
-- Eroare: ORA-00001: unique constraint (CAMPANII_REF_DEN_DATA_UK) violated
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Invita un prieten', DATE '2026-10-01', DATE '2026-10-15', 2, 35, 'INACTIVE');

-- 22.4.1 CK (denumire de un caracter)
-- Eroare: ORA-02290: check constraint violated (CHECK (length(denumire) > 1))
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('A', DATE '2026-09-01', DATE '2026-09-30', 3, 30, 'INACTIVE');

-- 22.4.2 CK nivel de tabel (se termina inainte sa inceapa)
-- Eroare: ORA-02290: check constraint (CAMPANII_REFL_DATA_SFARSIT_CK) violated
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-30', DATE '2026-09-01', 3, 30, 'INACTIVE');

-- 22.4.3 CK nivel de tabel (dureaza mai mult de o luna)
-- Eroare: ORA-02290: check constraint (CAMPANII_REFL_DATA_SFARSIT_CK) violated
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', DATE '2026-10-15', 3, 30, 'INACTIVE');

-- 22.4.4 CK (zero plati minime)
-- Eroare: ORA-02290: check constraint (CAMPANII_REF_MIN_TRANZACTII_CK) violated
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', DATE '2026-09-30', 0, 30, 'INACTIVE');

-- 22.4.5 CK (prag sub 30 RON)
-- Eroare: ORA-02290: check constraint (CAMPANII_REFL_MIN_SUMA_RON_CK) violated
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', DATE '2026-09-30', 3, 25, 'INACTIVE');

-- 22.4.6 CK (status invalid)
-- Eroare: ORA-02290: check constraint (CAMPANII_REFERRAL_STATUS_CK) violated
INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Campanie test', DATE '2026-09-01', DATE '2026-09-30', 3, 30, 'PAUSED');

-- 22.5.1 FK la DELETE (campanie cu invitatii)
-- Eroare: ORA-02292: integrity constraint (CAMPANII_INV_FK) violated - child record found
DELETE FROM Campanii_Referral
WHERE denumire = 'Invita un prieten' AND data_inceput = DATE '2026-10-01';

-- 22.5.2 FK la DELETE (campanie cu recompense)
-- Eroare: ORA-02292: integrity constraint (CAMPANII_RECOMPENSE_FK) violated - child record found
DELETE FROM Campanii_Referral
WHERE denumire = 'Invita un prieten' AND data_inceput = DATE '2026-12-01';

-- #24 - Invitatii_Referral
-- 24.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (INVITATII_REFERRAL_PK) violated

INSERT INTO Invitatii_Referral (id, client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT MIN(id) FROM Invitatii_Referral),
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Clienti WHERE nume = 'Stan' AND prenume = 'Elena'),
    (SELECT MIN(id) FROM Campanii_Referral),
    'PENDING', DATE '2026-11-01'
);

-- 24.2 NN (client_nou_id nul)
-- Eroare: ORA-01400: cannot insert NULL into (INVITATII_REFERRAL.CLIENT_NOU_ID)

INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    NULL,
    (SELECT MIN(id) FROM Campanii_Referral),
    'PENDING', DATE '2026-11-01'
);

-- 24.3.1 CK nivel de tabel (clientul se invita pe sine)
-- Eroare: ORA-02290: check constraint (INVITATII_REFERRAL_CLIENTI_CK) violated

INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT MIN(id) FROM Campanii_Referral),
    'PENDING', DATE '2026-11-01'
);

-- 24.3.2 CK (status invalid)
-- Eroare: ORA-02290: check constraint (INVITATII_REFERRAL_STATUS_CK) violated

INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Clienti WHERE nume = 'Stan' AND prenume = 'Elena'),
    (SELECT MIN(id) FROM Campanii_Referral),
    'ACCEPTED', DATE '2026-11-01'
);

-- 24.3.3 CK date la adaugare (data_invitatie in viitor)
-- Eroare: ORA-20011: Data invalida: 01.01.2030 00:00:00 nu poate fi mai mare decat data curenta.

INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Clienti WHERE nume = 'Stan' AND prenume = 'Elena'),
    (SELECT MIN(id) FROM Campanii_Referral),
    'PENDING', DATE '2030-01-01'
);

-- 24.3.4 CK date la modificare (data_invitatie in viitor)
-- Eroare: ORA-20011: Data invalida: 01.01.2030 00:00:00 nu poate fi mai mare decat data curenta.

UPDATE Invitatii_Referral
SET data_invitatie = DATE '2030-01-01'
WHERE id = (SELECT MIN(id) FROM Invitatii_Referral);

-- 24.4.1 FK (client_invita_id inexistent)
-- Eroare: ORA-02291: integrity constraint (CLIENTI_INV_INVITA_FK) violated - parent key not found

INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    99999999,
    (SELECT id FROM Clienti WHERE nume = 'Stan' AND prenume = 'Elena'),
    (SELECT MIN(id) FROM Campanii_Referral),
    'PENDING', DATE '2026-11-01'
);

-- 24.4.2 FK (client_nou_id inexistent)
-- Eroare: ORA-02291: integrity constraint (CLIENTI_INV_NOU_FK) violated - parent key not found

INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    99999999,
    (SELECT MIN(id) FROM Campanii_Referral),
    'PENDING', DATE '2026-11-01'
);

-- 24.4.3 FK (campanie_id inexistent)
-- Eroare: ORA-02291: integrity constraint (CAMPANII_INV_FK) violated - parent key not found

INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Clienti WHERE nume = 'Stan' AND prenume = 'Elena'),
    9999,
    'PENDING', DATE '2026-11-01'
);

-- 24.4.4 FK la stergere (invitatie referita in Istoric_Referral)
-- Eroare: ORA-02292: integrity constraint (ISTORIC_REFERRAL_INV_R_FK) violated - child record found

DELETE FROM Invitatii_Referral
WHERE id = (SELECT MIN(invitatie_id) FROM Istoric_Referral);

-- #25 - Istoric_Referral

-- 25.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (ISTORIC_REFERRAL_PK) violated
INSERT INTO Istoric_Referral (id, suma, data_tranzactie, depozit_referinta_id, invitatie_id)
VALUES (
    (SELECT MIN(id) FROM Istoric_Referral),
    50, DATE '2026-12-01',
    (SELECT MIN(id) FROM Depozite WHERE nume_sursa = 'Revolut Referral'),
    (SELECT MIN(id) FROM Invitatii_Referral WHERE status = 'COMPLETED')
);

-- 25.2.1 NN (suma nula)
-- Eroare: ORA-01400: cannot insert NULL into (ISTORIC_REFERRAL.SUMA)
INSERT INTO Istoric_Referral (id, suma, data_tranzactie, depozit_referinta_id, invitatie_id)
VALUES (
    Istoric_Referral_id_SEQ.NEXTVAL,
    NULL, DATE '2026-12-01',
    (SELECT MIN(id) FROM Depozite WHERE nume_sursa = 'Revolut Referral'),
    (SELECT MIN(id) FROM Invitatii_Referral WHERE status = 'COMPLETED')
);

-- 25.2.2 NN (data_tranzactie nula)
-- Eroare: ORA-01400: cannot insert NULL into (ISTORIC_REFERRAL.DATA_TRANZACTIE)
INSERT INTO Istoric_Referral (id, suma, data_tranzactie, depozit_referinta_id, invitatie_id)
VALUES (
    Istoric_Referral_id_SEQ.NEXTVAL,
    50, NULL,
    (SELECT MIN(id) FROM Depozite WHERE nume_sursa = 'Revolut Referral'),
    (SELECT MIN(id) FROM Invitatii_Referral WHERE status = 'COMPLETED')
);

-- 25.2.3 NN (depozit_referinta_id nul)
-- Eroare: ORA-01400: cannot insert NULL into (ISTORIC_REFERRAL.DEPOZIT_REFERINTA_ID)
INSERT INTO Istoric_Referral (id, suma, data_tranzactie, depozit_referinta_id, invitatie_id)
VALUES (
    Istoric_Referral_id_SEQ.NEXTVAL,
    50, DATE '2026-12-01',
    NULL,
    (SELECT MIN(id) FROM Invitatii_Referral WHERE status = 'COMPLETED')
);

-- 25.3 CK (suma = 0)
-- Eroare: ORA-02290: check constraint (ISTORIC_REFERRAL_SUMA_CK) violated
INSERT INTO Istoric_Referral (id, suma, data_tranzactie, depozit_referinta_id, invitatie_id)
VALUES (
    Istoric_Referral_id_SEQ.NEXTVAL,
    0, DATE '2026-12-01',
    (SELECT MIN(id) FROM Depozite WHERE nume_sursa = 'Revolut Referral'),
    (SELECT MIN(id) FROM Invitatii_Referral WHERE status = 'COMPLETED')
);

-- #4 - Valute

-- 4.1 PK (Id duplicat)
-- Eroare: ORA-00001: unique constraint (VALUTE_PK) violated
INSERT INTO Valute (Id, Cod, Denumire)
VALUES ((SELECT MIN(Id) FROM Valute), 'CHF', 'Franc elvetian');

-- 4.2.1 NN (Cod nul)
-- Eroare: ORA-01400: cannot insert NULL into ("...". "VALUTE"."COD")
INSERT INTO Valute (Cod, Denumire)
VALUES (NULL, 'Franc elvetian');

-- 4.2.2 NN (Denumire nula)
-- Eroare: ORA-01400: cannot insert NULL into ("...". "VALUTE"."DENUMIRE")
INSERT INTO Valute (Cod, Denumire)
VALUES ('CHF', NULL);

-- 4.3 UK (Cod duplicat)
-- Eroare: ORA-00001: unique constraint (VALUTE_COD_UK) violated
INSERT INTO Valute (Cod, Denumire)
VALUES ('RON', 'Alt leu');

-- 4.4 FK la DELETE (valuta referita in Conturi_Curente)
-- Eroare: ORA-02292: integrity constraint (VALUTE_CONTURI_CURENTE_FK) violated - child record found
DELETE FROM Valute
WHERE Cod = 'RON';

-- #8 - Beneficii_Abonament_NM

-- 8.1 PK (pereche duplicata abonament_id, valuta_id)
-- Eroare: ORA-00001: unique constraint (BENEFICII_ABONAMENT_NM_PK) violated
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT Id FROM Valute WHERE Cod = 'RON'),
    0.0150, 1.00
);

-- 8.2.1 NN (abonament_id nul)
-- Eroare: ORA-01400: cannot insert NULL into (BENEFICII_ABONAMENT_NM.ABONAMENT_ID)
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (NULL, (SELECT Id FROM Valute WHERE Cod = 'RON'), 0.0200, 1.00);

-- 8.2.2 NN (valuta_id nul)
-- Eroare: ORA-01400: cannot insert NULL into (BENEFICII_ABONAMENT_NM.VALUTA_ID)
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES ((SELECT id FROM Abonamente WHERE denumire = 'Standard'), NULL, 0.0200, 1.00);

-- 8.2.3 NN (rata_dobanda_anuala nula)
-- Eroare: ORA-01400: cannot insert NULL into (BENEFICII_ABONAMENT_NM.RATA_DOBANDA_ANUALA)
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT Id FROM Valute WHERE Cod = 'GBP'),
    NULL, 1.00
);

-- 8.2.4 NN (multiplicator_puncte nul)
-- Eroare: ORA-01400: cannot insert NULL into (BENEFICII_ABONAMENT_NM.MULTIPLICATOR_PUNCTE)
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT Id FROM Valute WHERE Cod = 'GBP'),
    0.0200, NULL
);

-- 8.3 CK (rata_dobanda_anuala negativa)
-- Eroare: ORA-02290: check constraint (RATA_DOBANDA_ANUALA_CK) violated
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT Id FROM Valute WHERE Cod = 'GBP'),
    -0.0100, 1.00
);

-- 8.4.1 FK la INSERT (abonament_id inexistent)
-- Eroare: ORA-02291: integrity constraint (ABONAMENTE_BENEFICII_FK) violated - parent key not found
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (999, (SELECT Id FROM Valute WHERE Cod = 'RON'), 0.0200, 1.00);

-- 8.4.2 FK la INSERT (valuta_id inexistenta)
-- Eroare: ORA-02291: integrity constraint (VALUTE_BEN_A_NM_FK) violated - parent key not found
INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES ((SELECT id FROM Abonamente WHERE denumire = 'Standard'), 999, 0.0200, 1.00);

-- 8.4.3 FK la DELETE (valuta USD referita in Beneficii_Abonament_NM)
-- Eroare: ORA-02292: integrity constraint (VALUTE_BEN_A_NM_FK) violated - child record found
DELETE FROM Valute
WHERE Cod = 'USD';

-- #13 - Transferuri_externe

-- 13.1 PK (Id duplicat)
-- Eroare: ORA-00001: unique constraint (TRANSFERURI_EXTERNE_PK) violated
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
-- Eroare: ORA-01400: cannot insert NULL into ("...". "TRANSFERURI_EXTERNE"."CLIENT_SURSA_VALUTA_ID")
INSERT INTO Transferuri_externe (
    Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    NULL,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.2.2 NN (Client_sursa_RON_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("...". "TRANSFERURI_EXTERNE"."CLIENT_SURSA_RON_ID")
INSERT INTO Transferuri_externe (
    Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    NULL,
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.2.3 NN (Cont_destinatie_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("...". "TRANSFERURI_EXTERNE"."CONT_DESTINATIE_ID")
INSERT INTO Transferuri_externe (
    Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    NULL,
    100, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.2.4 NN (Suma_totala nula)
-- Eroare: ORA-01400: cannot insert NULL into ("...". "TRANSFERURI_EXTERNE"."SUMA_TOTALA")
INSERT INTO Transferuri_externe (
    Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    NULL, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.2.5 NN (Data_tranzactie nula)
-- Eroare: ORA-01400: cannot insert NULL into ("...". "TRANSFERURI_EXTERNE"."DATA_TRANZACTIE")
INSERT INTO Transferuri_externe (
    Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, NULL, 'SUCCESS', NULL
);

-- 13.2.6 NN (Status nul)
-- Eroare: ORA-01400: cannot insert NULL into ("...". "TRANSFERURI_EXTERNE"."STATUS")
INSERT INTO Transferuri_externe (
    Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, DATE '2026-11-10', NULL, NULL
);

-- 13.3.1 CK (Suma_totala = 0)
-- Eroare: ORA-02290: check constraint (TR_EXT_SUMA_T_CK) violated
INSERT INTO Transferuri_externe (
    Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    0, 0, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.3.2 CK (Suma_debitata_valuta negativa)
-- Eroare: ORA-02290: check constraint (TR_EXT_SUMA_D_V_CK) violated
INSERT INTO Transferuri_externe (
    Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, -10, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.3.3 CK (Suma_debitata_RON negativa)
-- Eroare: ORA-02290: check constraint (TR_EXT_SUMA_R_CK) violated
INSERT INTO Transferuri_externe (
    Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, -5, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.3.4 CK (Status invalid)
-- Eroare: ORA-02290: check constraint (TR_EXT_STATUS_CK) violated
INSERT INTO Transferuri_externe (
    Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, DATE '2026-11-10', 'PENDING', NULL
);

-- 13.4.1 CK date la adaugare (Data_tranzactie in viitor, trigger trg_transferuri_externe_BRIU)
-- Eroare: ORA-20013: Data invalida: ... nu poate fi in viitor.
INSERT INTO Transferuri_externe (
    Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, SYSDATE + 1, 'SUCCESS', NULL
);

-- 13.4.2 CK date la modificare (Data_tranzactie in viitor, acelasi trigger)
-- Eroare: ORA-20013: Data invalida: ... nu poate fi in viitor.
UPDATE Transferuri_externe
SET Data_tranzactie = SYSDATE + 30
WHERE Id = (SELECT MIN(Id) FROM Transferuri_externe);

-- 13.5.1 FK (Client_sursa_valuta_id inexistent)
-- Eroare: ORA-02291: integrity constraint (CONT_CURENT_TRANSF_EXT_VAL_FK) violated - parent key not found
INSERT INTO Transferuri_externe (
    Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    999999999,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.5.2 FK (Client_sursa_RON_id inexistent)
-- Eroare: ORA-02291: integrity constraint (CONT_CURENT_TRANSF_EXT_RON_FK) violated - parent key not found
INSERT INTO Transferuri_externe (
    Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    999999999,
    (SELECT MIN(id) FROM Conturi_Curente),
    100, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 13.5.3 FK (Cont_destinatie_id inexistent)
-- Eroare: ORA-02291: integrity constraint (CONT_CURENT_TRANSF_EXT_DEST_FK) violated - parent key not found
INSERT INTO Transferuri_externe (
    Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
VALUES (
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Conturi_Curente),
    999999999,
    100, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- #12 - Transferuri_Interne

-- 12.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (TRANSFERURI_INTERNE_PK) violated
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
VALUES (
    (SELECT MIN(id) FROM Transferuri_Interne),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 12.2.1 NN (cont_sursa_id nul)
-- Eroare: ORA-01400: cannot insert NULL into (TRANSFERURI_INTERNE.CONT_SURSA_ID)
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
VALUES (
    Transferuri_Interne_id_SEQ.NEXTVAL,
    NULL, (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 12.2.2 NN (cont_destinatie_id nul)
-- Eroare: ORA-01400: cannot insert NULL into (TRANSFERURI_INTERNE.CONT_DESTINATIE_ID)
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
VALUES (
    Transferuri_Interne_id_SEQ.NEXTVAL,
    (SELECT MIN(id) FROM Conturi_Curente), NULL,
    100, 0.20, 20, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 12.2.3 NN (suma_trimisa nula)
-- Eroare: ORA-01400: cannot insert NULL into (TRANSFERURI_INTERNE.SUMA_TRIMISA)
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
VALUES (
    Transferuri_Interne_id_SEQ.NEXTVAL,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    NULL, 0.20, 20, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 12.2.4 NN (suma_primita nula)
-- Eroare: ORA-01400: cannot insert NULL into (TRANSFERURI_INTERNE.SUMA_PRIMITA)
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
VALUES (
    Transferuri_Interne_id_SEQ.NEXTVAL,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, NULL, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 12.2.5 NN (data_tranzactie nula)
-- Eroare: ORA-01400: cannot insert NULL into (TRANSFERURI_INTERNE.DATA_TRANZACTIE)
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
VALUES (
    Transferuri_Interne_id_SEQ.NEXTVAL,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, NULL, 'SUCCESS', NULL
);

-- 12.2.6 NN (status nul)
-- Eroare: ORA-01400: cannot insert NULL into (TRANSFERURI_INTERNE.STATUS)
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
VALUES (
    Transferuri_Interne_id_SEQ.NEXTVAL,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, DATE '2026-11-10', NULL, NULL
);

-- 12.3.1 CK (suma_trimisa = 0)
-- Eroare: ORA-02290: check constraint (SUMA_TRIMISA_CK) violated
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
VALUES (
    Transferuri_Interne_id_SEQ.NEXTVAL,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    0, 0.20, 20, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 12.3.2 CK (suma_primita = 0)
-- Eroare: ORA-02290: check constraint (SUMA_PRIMITA_CK) violated
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
VALUES (
    Transferuri_Interne_id_SEQ.NEXTVAL,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 0, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 12.3.3 CK (status invalid)
-- Eroare: ORA-02290: check constraint violated
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
VALUES (
    Transferuri_Interne_id_SEQ.NEXTVAL,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, DATE '2026-11-10', 'PENDING', NULL
);

-- 12.3.4 CK nivel de tabel (status SUCCESS cu motiv_esuare)
-- Eroare: ORA-02290: check constraint violated
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
VALUES (
    Transferuri_Interne_id_SEQ.NEXTVAL,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, DATE '2026-11-10', 'SUCCESS', 'Fonduri insuficiente'
);

-- 12.3.5 CK nivel de tabel (status FAIL fara motiv_esuare)
-- Eroare: ORA-02290: check constraint violated
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
VALUES (
    Transferuri_Interne_id_SEQ.NEXTVAL,
    (SELECT MIN(id) FROM Conturi_Curente), (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, DATE '2026-11-10', 'FAIL', NULL
);

-- 12.4.1 FK (cont_sursa_id inexistent)
-- Eroare: ORA-02291: integrity constraint (CONTURI_CUR_T_I_FK) violated - parent key not found
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
VALUES (
    Transferuri_Interne_id_SEQ.NEXTVAL,
    999999999, (SELECT MAX(id) FROM Conturi_Curente),
    100, 0.20, 20, DATE '2026-11-10', 'SUCCESS', NULL
);

-- 12.4.2 FK (cont_destinatie_id inexistent)
-- Eroare: ORA-02291: integrity constraint (CONTURI_CUR_T_I_FKV2) violated - parent key not found
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
VALUES (
    Transferuri_Interne_id_SEQ.NEXTVAL,
    (SELECT MIN(id) FROM Conturi_Curente), 999999999,
    100, 0.20, 20, DATE '2026-11-10', 'SUCCESS', NULL
);

-- Teste izolate pentru conturi. Dupa DDL si seed, rulati doar blocul de mai jos
-- intr-o schema de test. Fiecare modificare este anulata prin ROLLBACK TO.
-- #6 - Conturi_Curente
-- #16 - Conturi_Economii
/*
SET SERVEROUTPUT ON
DECLARE
    PROCEDURE expect_error(p_sql VARCHAR2, p_code NUMBER, p_constraint VARCHAR2 DEFAULT NULL) IS
    BEGIN
        SAVEPOINT account_check;
        BEGIN
            EXECUTE IMMEDIATE p_sql;
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE <> p_code OR
                   (p_constraint IS NOT NULL AND INSTR(UPPER(SQLERRM), UPPER(p_constraint) || ')') = 0)
                THEN
                    ROLLBACK TO account_check;
                    RAISE;
                END IF;
                ROLLBACK TO account_check;
                RETURN;
        END;
        ROLLBACK TO account_check;
        RAISE_APPLICATION_ERROR(-20901, 'Lipseste eroarea asteptata: ' || p_sql);
    END;

    PROCEDURE check_accounts(p_table VARCHAR2, p_pair_uk VARCHAR2) IS
        l_row VARCHAR2(200);
        l_update VARCHAR2(100);
        l_count NUMBER;
    BEGIN
        EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM ' || p_table INTO l_count;
        IF l_count < 2 THEN
            RAISE_APPLICATION_ERROR(-20902, 'Sunt necesare cel putin doua conturi in ' || p_table);
        END IF;

        l_row := ' WHERE id = (SELECT MIN(id) FROM ' || p_table || ')';
        l_update := 'UPDATE ' || p_table || ' SET ';
        SAVEPOINT account_positive;
        BEGIN
            EXECUTE IMMEDIATE l_update || 'sold = 42.50, status = ''INACTIVE''' || l_row;
            IF SQL%ROWCOUNT <> 1 THEN
                RAISE_APPLICATION_ERROR(-20903, 'Nu s-a actualizat contul de test.');
            END IF;
        EXCEPTION
            WHEN OTHERS THEN
                ROLLBACK TO account_positive;
                RAISE;
        END;
        ROLLBACK TO account_positive;

        expect_error(l_update || 'sold = -1' || l_row, -2290, p_table || '_sold_ck');
        expect_error(l_update || 'status = ''PENDING''' || l_row, -2290, p_table || '_status_ck');
        expect_error(l_update || 'client_id = -1' || l_row, -2291, 'Clienti_' || p_table || '_fk');
        expect_error(l_update || 'valuta_id = -1' || l_row, -2291, 'Valute_' || p_table || '_fk');
        expect_error(l_update || 'client_id = NULL' || l_row, -1407);
        expect_error(l_update || 'valuta_id = NULL' || l_row, -1407);
        expect_error(l_update || 'sold = NULL' || l_row, -1407);
        expect_error(l_update || 'status = NULL' || l_row, -1407);
        expect_error(l_update || 'data_deschidere = NULL' || l_row, -1407);
        expect_error(l_update || '(client_id, valuta_id) = (SELECT client_id, valuta_id FROM ' ||
                     p_table || ' WHERE id = (SELECT MAX(id) FROM ' || p_table || '))' || l_row,
                     -1, p_pair_uk);

        IF p_table = 'Conturi_Curente' THEN
            expect_error(l_update || 'iban = (SELECT iban FROM Conturi_Curente ' ||
                         'WHERE id = (SELECT MAX(id) FROM Conturi_Curente))' || l_row,
                         -1, 'Conturi_Curente_iban_uk');
            expect_error(l_update || 'iban = NULL' || l_row, -1407);
        END IF;
        DBMS_OUTPUT.PUT_LINE(p_table || ': verificari OK');
    END;
BEGIN
    check_accounts('Conturi_Curente', 'CC_client_valuta_uk');
    check_accounts('Conturi_Economii', 'CE_client_valuta_uk');
END;
/
*/
-- 5.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (ISTORIC_DOBANZI_PKV2) violated
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    (SELECT MIN(id) FROM rate_conversie),
    4.980000, DATE '2026-12-01',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.2.1 NN (rata_schimb nula)
-- Eroare: ORA-01400: cannot insert NULL into (RATE_CONVERSIE.RATA_SCHIMB)
INSERT INTO rate_conversie (rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    NULL, DATE '2026-12-01',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.2.2 NN (data_actualizare nula)
-- Eroare: ORA-01400: cannot insert NULL into (RATE_CONVERSIE.DATA_ACTUALIZARE)
INSERT INTO rate_conversie (rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    4.980000, NULL,
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.2.3 NN (valuta_sursa_id nul)
-- Eroare: ORA-01400: cannot insert NULL into (RATE_CONVERSIE.VALUTA_SURSA_ID)
INSERT INTO rate_conversie (rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    4.980000, DATE '2026-12-01',
    NULL,
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.2.4 NN (valuta_destinatie_id nul)
-- Eroare: ORA-01400: cannot insert NULL into (RATE_CONVERSIE.VALUTA_DESTINATIE_ID)
INSERT INTO rate_conversie (rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    4.980000, DATE '2026-12-01',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    NULL
);

-- 5.3 CK (rata_schimb = 0)
-- Eroare: ORA-02290: check constraint violated (CHECK (rata_schimb > 0))
INSERT INTO rate_conversie (rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    0, DATE '2026-12-01',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.4.1 CK date la INSERT (data_actualizare in viitor, trigger trg_rate_conversie_BRIU)
-- Eroare: ORA-20001: Data invalida: ... nu poate fi mai mare decat data curenta.
INSERT INTO rate_conversie (rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    4.980000, SYSDATE + 1,
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.4.2 CK date la UPDATE (mutarea unei rate existente in viitor, acelasi trigger)
-- Eroare: ORA-20001: Data invalida: ... nu poate fi mai mare decat data curenta.
UPDATE rate_conversie
SET data_actualizare = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM rate_conversie);

-- 5.5.1 FK la INSERT (valuta_sursa_id inexistenta)
-- Eroare: ORA-02291: integrity constraint (VALUTE_RATE_CONVERSIE_SURSA_FK) violated - parent key not found
INSERT INTO rate_conversie (rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    4.980000, DATE '2026-12-01',
    999,
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.5.2 FK la INSERT (valuta_destinatie_id inexistenta)
-- Eroare: ORA-02291: integrity constraint (VALUTE_RATE_C_DEST_FK) violated - parent key not found
INSERT INTO rate_conversie (rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    4.980000, DATE '2026-12-01',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    999
);

-- 5.5.3 FK la DELETE (valuta EUR referita in rate_conversie)
-- Eroare: ORA-02292: integrity constraint (VALUTE_RATE_CONVERSIE_SURSA_FK) violated - child record found
DELETE FROM Valute
WHERE Cod = 'EUR';

-- 7.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (ISTORIC_PLATI_ABONAMENTE_PK) violated
INSERT INTO istoric_plati_abonamente (id, client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM istoric_plati_abonamente),
    (SELECT MIN(id) FROM Clienti),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Abonamente),
    0, DATE '2026-12-01', 'SUCCES', NULL
);

-- 7.2.1 NN (client_id nul)
-- Eroare: ORA-01400: cannot insert NULL into (ISTORIC_PLATI_ABONAMENTE.CLIENT_ID)
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (
    NULL,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Abonamente),
    0, DATE '2026-12-01', 'SUCCES', NULL
);

-- 7.2.2 NN (cont_RON_id nul)
-- Eroare: ORA-01400: cannot insert NULL into (ISTORIC_PLATI_ABONAMENTE.CONT_RON_ID)
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Clienti),
    NULL,
    (SELECT MIN(id) FROM Abonamente),
    0, DATE '2026-12-01', 'SUCCES', NULL
);

-- 7.2.3 NN (abonament_id nul)
-- Eroare: ORA-01400: cannot insert NULL into (ISTORIC_PLATI_ABONAMENTE.ABONAMENT_ID)
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Clienti),
    (SELECT MIN(id) FROM Conturi_Curente),
    NULL,
    0, DATE '2026-12-01', 'SUCCES', NULL
);

-- 7.2.4 NN (suma nula)
-- Eroare: ORA-01400: cannot insert NULL into (ISTORIC_PLATI_ABONAMENTE.SUMA)
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Clienti),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Abonamente),
    NULL, DATE '2026-12-01', 'SUCCES', NULL
);

-- 7.2.5 NN (data_tranzactiei nula)
-- Eroare: ORA-01400: cannot insert NULL into (ISTORIC_PLATI_ABONAMENTE.DATA_TRANZACTIEI)
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Clienti),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Abonamente),
    0, NULL, 'SUCCES', NULL
);

-- 7.2.6 NN (status nul)
-- Eroare: ORA-01400: cannot insert NULL into (ISTORIC_PLATI_ABONAMENTE.STATUS)
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Clienti),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Abonamente),
    0, DATE '2026-12-01', NULL, NULL
);

-- 7.3.1 CK (suma negativa)
-- Eroare: ORA-02290: check constraint violated (CHECK (suma >= 0))
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Clienti),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Abonamente),
    -10, DATE '2026-12-01', 'SUCCES', NULL
);

-- 7.3.2 CK (status invalid)
-- Eroare: ORA-02290: check constraint violated (CHECK (status IN ('FAILED', 'PENDING', 'SUCCES')))
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Clienti),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Abonamente),
    0, DATE '2026-12-01', 'ANULATA', NULL
);

-- 7.4.1 CK date la INSERT (data_tranzactiei in viitor, trigger trg_istoric_plati_abonamente_BRIU)
-- Eroare: ORA-20001: Data invalida: ... nu poate fi mai mare decat data curenta.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Clienti),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Abonamente),
    0, SYSDATE + 1, 'SUCCES', NULL
);

-- 7.4.2 CK date la UPDATE (mutarea unei plati existente in viitor, acelasi trigger)
-- Eroare: ORA-20001: Data invalida: ... nu poate fi mai mare decat data curenta.
UPDATE istoric_plati_abonamente
SET data_tranzactiei = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM istoric_plati_abonamente);

-- 7.5.1 FK la INSERT (client_id inexistent)
-- Eroare: ORA-02291: integrity constraint (CLIENTI_ISTORIC_P_A_FK) violated - parent key not found
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (
    99999999,
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Abonamente),
    0, DATE '2026-12-01', 'SUCCES', NULL
);

-- 7.5.2 FK la INSERT (cont_RON_id inexistent)
-- Eroare: ORA-02291: integrity constraint (CONTURI_CURENTE_I_P_A_FK) violated - parent key not found
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Clienti),
    999999999,
    (SELECT MIN(id) FROM Abonamente),
    0, DATE '2026-12-01', 'SUCCES', NULL
);

-- 7.5.3 FK la INSERT (abonament_id inexistent)
-- Eroare: ORA-02291: integrity constraint (ABONAMENTE_ISTORIC_PA_FK) violated - parent key not found
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM Clienti),
    (SELECT MIN(id) FROM Conturi_Curente),
    999,
    0, DATE '2026-12-01', 'SUCCES', NULL
);

-- 7.5.4 FK la DELETE (abonament Metal referit in istoric_plati_abonamente)
-- Eroare: ORA-02292: integrity constraint (ABONAMENTE_ISTORIC_PA_FK) violated - child record found
DELETE FROM Abonamente
WHERE denumire = 'Metal';

-- 18.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (ISTORIC_DOBANZI_PK) violated
INSERT INTO istoric_dobanzi (id, cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (
    (SELECT MIN(id) FROM istoric_dobanzi),
    (SELECT MIN(id) FROM Conturi_Economii),
    1000, 0.000050, 0.05, 'SUCCES', DATE '2026-12-01'
);

-- 18.2.1 NN (cont_economii_id nul)
-- Eroare: ORA-01400: cannot insert NULL into (ISTORIC_DOBANZI.CONT_ECONOMII_ID)
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (
    NULL,
    1000, 0.000050, 0.05, 'SUCCES', DATE '2026-12-01'
);

-- 18.2.2 NN (sold_initial nul)
-- Eroare: ORA-01400: cannot insert NULL into (ISTORIC_DOBANZI.SOLD_INITIAL)
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Economii),
    NULL, 0.000050, 0.05, 'SUCCES', DATE '2026-12-01'
);

-- 18.2.3 NN (rata_dobanda_zilnica nula)
-- Eroare: ORA-01400: cannot insert NULL into (ISTORIC_DOBANZI.RATA_DOBANDA_ZILNICA)
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Economii),
    1000, NULL, 0.05, 'SUCCES', DATE '2026-12-01'
);

-- 18.2.4 NN (suma_generata nula)
-- Eroare: ORA-01400: cannot insert NULL into (ISTORIC_DOBANZI.SUMA_GENERATA)
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Economii),
    1000, 0.000050, NULL, 'SUCCES', DATE '2026-12-01'
);

-- 18.2.5 NN (status nul)
-- Eroare: ORA-01400: cannot insert NULL into (ISTORIC_DOBANZI.STATUS)
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Economii),
    1000, 0.000050, 0.05, NULL, DATE '2026-12-01'
);

-- 18.2.6 NN (data_acordare nula)
-- Eroare: ORA-01400: cannot insert NULL into (ISTORIC_DOBANZI.DATA_ACORDARE)
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Economii),
    1000, 0.000050, 0.05, 'SUCCES', NULL
);

-- 18.3.1 CK (sold_initial negativ)
-- Eroare: ORA-02290: check constraint (ISTORIC_DOBANZI_SOLD_CK) violated
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Economii),
    -500, 0.000050, 0.05, 'SUCCES', DATE '2026-12-01'
);

-- 18.3.2 CK (rata_dobanda_zilnica negativa)
-- Eroare: ORA-02290: check constraint violated (CHECK (rata_dobanda_zilnica >= 0))
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Economii),
    1000, -0.000050, 0.05, 'SUCCES', DATE '2026-12-01'
);

-- 18.3.3 CK (suma_generata negativa)
-- Eroare: ORA-02290: check constraint violated (CHECK (suma_generata >= 0))
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Economii),
    1000, 0.000050, -0.05, 'SUCCES', DATE '2026-12-01'
);

-- 18.3.4 CK (status invalid)
-- Eroare: ORA-02290: check constraint violated (CHECK (status IN ('FAILED', 'PENDING', 'SUCCES')))
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Economii),
    1000, 0.000050, 0.05, 'ANULATA', DATE '2026-12-01'
);

-- 18.4.1 CK date la INSERT (data_acordare in viitor, trigger Trg9)
-- Eroare: ORA-20001: Data invalida: ... nu poate fi mai mare decat data curenta.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (
    (SELECT MIN(id) FROM Conturi_Economii),
    1000, 0.000050, 0.05, 'SUCCES', SYSDATE + 1
);

-- 18.4.2 CK date la UPDATE (mutarea unei dobanzi existente in viitor, acelasi trigger)
-- Eroare: ORA-20001: Data invalida: ... nu poate fi mai mare decat data curenta.
UPDATE istoric_dobanzi
SET data_acordare = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM istoric_dobanzi);

-- 18.5.1 FK la INSERT (cont_economii_id inexistent)
-- Eroare: ORA-02291: integrity constraint (CONTURI_ECONOMII_I_D_FK) violated - parent key not found
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (
    999999999,
    1000, 0.000050, 0.05, 'SUCCES', DATE '2026-12-01'
);

-- 18.5.2 FK la DELETE (cont de economii referit in istoric_dobanzi)
-- Eroare: ORA-02292: integrity constraint (CONTURI_ECONOMII_I_D_FK) violated - child record found
DELETE FROM Conturi_Economii
WHERE id = (SELECT MIN(cont_economii_id) FROM istoric_dobanzi);

-- Clienti
-- verificare nume null
INSERT INTO Clienti (id,id_informatii,id_abonamente,nume,prenume,data_inregistrare)
VALUES (100001,NULL ,NULL ,NULL,'Andrei', DATE '2025-11-02');

-- Recompense_Referral_NM
-- verificare suma negativa
INSERT INTO Recompense_Referral_NM (id_recompensa,id_abonament,id_campanie,suma)
VALUES (100000001,1,2201,-500);
-- verificare fk
INSERT INTO Recompense_Referral_NM (id_recompensa,id_abonament,id_campanie,suma)
VALUES (100000001,7,2201,700);
