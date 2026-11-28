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
