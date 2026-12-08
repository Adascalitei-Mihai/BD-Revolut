-- #1 - Abonamente

INSERT INTO Abonamente (denumire, taxa_zilnica) VALUES ('Standard', 0);
INSERT INTO Abonamente (denumire, taxa_zilnica) VALUES ('Plus', 1);
INSERT INTO Abonamente (denumire, taxa_zilnica) VALUES ('Metal', 5);

-- Ordine de rulare pentru datele de test: #1, seed-ul Clienti_Informatii si Clienti,
-- apoi #4 Valute (mai jos), #6 si #16. Rulati #9 Carduri si #5 Rate_Conversie
-- inainte de #11 Plati. Executati fiecare sectiune o singura data.
-- Numele complete trebuie sa identifice cate un singur client. O subinterogare
-- scalara cu mai multi clienti esueaza, iar un client lipsa incalca NOT NULL.

-- #6 - Conturi_Curente

INSERT INTO Conturi_Curente (client_id, valuta_id, iban, sold, status, data_deschidere)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Valute WHERE cod = 'RON'),
    'RO08TEST0000000000000001',
    6850, 'ACTIVE', DATE '2026-10-01'
);

INSERT INTO Conturi_Curente (client_id, valuta_id, iban, sold, status, data_deschidere)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Valute WHERE cod = 'EUR'),
    'RO78TEST0000000000000002',
    150, 'ACTIVE', DATE '2026-10-01'
);

INSERT INTO Conturi_Curente (client_id, valuta_id, iban, sold, status, data_deschidere)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Ionescu' AND prenume = 'Maria'),
    (SELECT id FROM Valute WHERE cod = 'RON'),
    'RO51TEST0000000000000003',
    1250, 'ACTIVE', DATE '2026-10-04'
);

INSERT INTO Conturi_Curente (client_id, valuta_id, iban, sold, status, data_deschidere)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Ionescu' AND prenume = 'Maria'),
    (SELECT id FROM Valute WHERE cod = 'EUR'),
    'RO24TEST0000000000000004',
    320, 'ACTIVE', DATE '2026-10-04'
);

INSERT INTO Conturi_Curente (client_id, valuta_id, iban, sold, status, data_deschidere)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Ionescu' AND prenume = 'Maria'),
    (SELECT id FROM Valute WHERE cod = 'GBP'),
    'RO94TEST0000000000000005',
    0, 'INACTIVE', DATE '2026-11-01'
);

-- #7 - Tipuri_Carduri
-- (nu depinde de alte tabele; id-urile pornesc de la 700: Standard = 700, Plus = 701, ...)
-- limita_tranzactie = valoarea maxima a unei singure plati, in RON

INSERT INTO Tipuri_Carduri (denumire, limita_tranzactie) VALUES ('Standard', 10000);
INSERT INTO Tipuri_Carduri (denumire, limita_tranzactie) VALUES ('Plus', 20000);
INSERT INTO Tipuri_Carduri (denumire, limita_tranzactie) VALUES ('Metal', 50000);
INSERT INTO Tipuri_Carduri (denumire, limita_tranzactie) VALUES ('Virtual', 5000);
INSERT INTO Tipuri_Carduri (denumire, limita_tranzactie) VALUES ('Virtual unic', 2000);

-- #8 - Posibilitati_Carduri_NM
-- (depinde de #1 Abonamente si #7 Tipuri_Carduri)
-- o pereche (abonament, tip de card) care lipseste inseamna ca tipul nu e permis pentru acel abonament;
-- abonamentele mai scumpe permit tot ce permit cele ieftine, cu limite cel putin la fel de mari

-- 8.1 Standard: un card fizic Standard si cel mult 3 carduri virtuale

INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    1
);

INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Virtual'),
    3
);

-- 8.2 Plus: apar cardul Plus si cardurile virtuale de unica folosinta

INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Plus'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    2
);

INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Plus'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Plus'),
    1
);

INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Plus'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Virtual'),
    5
);

INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Plus'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Virtual unic'),
    5
);

-- 8.3 Metal: toate tipurile; cardul Plus ramane valabil dupa upgrade, maxim 20 de carduri virtuale

INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Metal'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    3
);

INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Metal'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Plus'),
    2
);

INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Metal'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Metal'),
    1
);

INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Metal'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Virtual'),
    20
);

INSERT INTO Posibilitati_Carduri_NM (abonament_id, tip_card_id, max_carduri_permise)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Metal'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Virtual unic'),
    20
);

-- #9 - Carduri
-- (depinde de #6 Conturi_Curente si #7 Tipuri_Carduri; contul e gasit dupa client + valuta)
-- id-urile pornesc de la 900, in ordinea inserarii: 9.1 = 900, 9.2 = 901 (folosit in constraints.sql #11), ...
-- Cardurile 4111..., 5200..., 4539... si 4916... sunt cele cautate de platile din #11 Plati.
-- Datele respecta limitele oricarui abonament (se numara doar cardurile active si neexpirate):
-- fiecare client are un singur card Standard utilizabil (9.3 e expirat) si cel mult doua virtuale,
-- iar cardul Plus (9.4) si cel de pe contul GBP (9.7) sunt inactive.

-- 9.1 card fizic Standard pe contul in RON al lui Popescu Andrei; PIN 0815 (platile 11.1 - 11.3)

INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4111222233334444', DATE '2031-10-31', '529', '0815', 'ACTIVE', DATE '2026-10-01'
);

-- 9.2 card virtual pe contul in EUR al lui Popescu Andrei, pentru plati online; CVV 047 (plata 11.4)

INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'EUR'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Virtual'),
    '5200111122223333', DATE '2028-12-31', '047', '3091', 'ACTIVE', DATE '2026-10-02'
);

-- 9.3 card Standard vechi al Mariei Ionescu, expirat la 31.05.2025, dar nedezactivat (plata 11.5 -> 'Card expirat')

INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'RON'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4539111122223333', DATE '2025-05-31', '312', '7364', 'ACTIVE', DATE '2021-05-20'
);

-- 9.4 card Plus pe contul in EUR al Mariei Ionescu, dezactivat la retrogradarea abonamentului (plata 11.6 -> 'Card inactiv')

INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'EUR'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Plus'),
    '4916111122223333', DATE '2028-09-30', '704', '1593', 'INACTIVE', DATE '2026-10-04'
);

-- 9.5 cardul Standard nou al Mariei Ionescu, emis la deschiderea contului in RON

INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'RON'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Standard'),
    '4532015112830366', DATE '2031-10-31', '206', '4827', 'ACTIVE', DATE '2026-10-04'
);

-- 9.6 al doilea card virtual al lui Popescu Andrei, pe contul in RON;
--     status si data_emitere lipsesc, deci primesc valorile implicite 'ACTIVE' si SYSDATE

INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin)
VALUES (
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Virtual'),
    '5425233430109903', DATE '2029-11-30', '881', '6150'
);

-- 9.7 card virtual pe contul in GBP al Mariei Ionescu; contul e inactiv, deci si cardul e inactiv

INSERT INTO Carduri (cont_id, tip_card_id, numar_card, data_expirare, cvv, pin, status, data_emitere)
VALUES (
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'GBP'),
    (SELECT id FROM Tipuri_Carduri WHERE denumire = 'Virtual'),
    '4000056655665556', DATE '2029-10-31', '418', '2740', 'INACTIVE', DATE '2026-11-01'
);

-- #10 - Depozite
-- (depozitele intra in conturile curente ale clientilor; contul e gasit dupa client + valuta,
--  deci depinde de inserarile din #2 Clienti, #4 Valute si #6 Conturi_Curente)

-- depozit reusit: salariu in contul RON
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
SELECT cc.id, 5200, 'Salariu - Endava Romania SRL', DATE '2026-10-05', 'SUCCESS', NULL
FROM Conturi_Curente cc, Clienti cl, Valute v
WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
  AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON';

-- depozit reusit: bani de la familie, din alta banca
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
SELECT cc.id, 750, 'BCR - Ionescu Elena', DATE '2026-11-02', 'SUCCESS', NULL
FROM Conturi_Curente cc, Clienti cl, Valute v
WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
  AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'RON';

-- depozit reusit: transfer din contul propriu de la ING
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
SELECT cc.id, 1200.50, 'ING Bank - Popescu Andrei', DATE '2026-11-15', 'SUCCESS', NULL
FROM Conturi_Curente cc, Clienti cl, Valute v
WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
  AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON';

-- depozit esuat: banca sursa a respins transferul (motivul e obligatoriu)
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
SELECT cc.id, 300, 'Banca Transilvania - Ionescu Elena', DATE '2026-11-28', 'FAIL', 'Transfer respins de banca sursa'
FROM Conturi_Curente cc, Clienti cl, Valute v
WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
  AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'RON';

-- bonus referral: intra tot ca depozit, cu sursa 'Revolut Referral' (folosit in #25 Istoric_Referral)
INSERT INTO Depozite (cont_id, suma, nume_sursa, data_tranzactie, status, motiv_esuare)
SELECT cc.id, 50, 'Revolut Referral', DATE '2026-12-01', 'SUCCESS', NULL
FROM Conturi_Curente cc, Clienti cl, Valute v
WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
  AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON';

-- #11 - Plati
-- 11.1

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
)
WITH params AS (
    SELECT
        '4111222233334444' AS numar_card,
        '0815'             AS pin_introdus,
        NULL               AS cvv_introdus,
        NULL               AS data_exp_introdusa,
        85.00              AS suma_totala,
        'Mega Image'       AS nume_destinatie,
        DATE '2027-11-20'  AS data_tranzactie
    FROM dual
),
card_info AS (
    SELECT
        p.numar_card,
        p.pin_introdus,
        p.cvv_introdus,
        p.data_exp_introdusa,
        p.suma_totala,
        p.nume_destinatie,
        p.data_tranzactie,
        (SELECT c.id FROM Carduri c WHERE c.numar_card = p.numar_card) AS card_id,
        (SELECT c.pin FROM Carduri c WHERE c.numar_card = p.numar_card) AS pin_real,
        (SELECT c.cvv FROM Carduri c WHERE c.numar_card = p.numar_card) AS cvv_real,
        (SELECT c.data_expirare FROM Carduri c WHERE c.numar_card = p.numar_card) AS data_exp_reala,
        (SELECT c.status FROM Carduri c WHERE c.numar_card = p.numar_card) AS card_status,
        (
            SELECT cc.status
            FROM Conturi_Curente cc, Carduri c
            WHERE c.numar_card = p.numar_card
              AND cc.id = c.cont_id
        ) AS cont_status,
        (
            SELECT cc.client_id
            FROM Conturi_Curente cc, Carduri c
            WHERE c.numar_card = p.numar_card
              AND cc.id = c.cont_id
        ) AS client_id,
        (
            SELECT cc.valuta_id
            FROM Conturi_Curente cc, Carduri c
            WHERE c.numar_card = p.numar_card
              AND cc.id = c.cont_id
        ) AS valuta_id,
        (
            SELECT v.cod
            FROM Valute v, Conturi_Curente cc, Carduri c
            WHERE c.numar_card = p.numar_card
              AND cc.id = c.cont_id
              AND v.id = cc.valuta_id
        ) AS cod_valuta,
        (
            SELECT cc.sold
            FROM Conturi_Curente cc, Carduri c
            WHERE c.numar_card = p.numar_card
              AND cc.id = c.cont_id
        ) AS sold_valuta
    FROM params p
),
calc AS (
    SELECT
        ci.card_id,
        ci.pin_introdus,
        ci.pin_real,
        ci.cvv_introdus,
        ci.cvv_real,
        ci.data_exp_introdusa,
        ci.data_exp_reala,
        ci.card_status,
        ci.cont_status,
        ci.valuta_id,
        ci.cod_valuta,
        ci.suma_totala,
        ci.nume_destinatie,
        ci.data_tranzactie,
        NVL(ci.sold_valuta, 0) AS sold_valuta,
        (
            SELECT cc_ron.sold
            FROM Conturi_Curente cc_ron, Valute v_ron
            WHERE cc_ron.client_id = ci.client_id
              AND v_ron.cod = 'RON'
              AND cc_ron.valuta_id = v_ron.id
        ) AS sold_ron,
        (
            SELECT rc.rata_schimb
            FROM Rate_Conversie rc, Valute v_ron
            WHERE rc.valuta_sursa_id = ci.valuta_id
              AND v_ron.cod = 'RON'
              AND rc.valuta_destinatie_id = v_ron.id
              AND TRUNC(rc.data_actualizare) = ci.data_tranzactie
        ) AS rata_schimb
    FROM card_info ci
),
verificare AS (
    SELECT
        card_id,
        valuta_id,
        cod_valuta,
        suma_totala,
        nume_destinatie,
        data_tranzactie,
        sold_valuta,
        NVL(sold_ron, 0) AS sold_ron,
        rata_schimb,
        CASE
            WHEN card_id IS NULL THEN 'Numar de card invalid'
            WHEN card_status <> 'ACTIVE' THEN 'Card inactiv'
            WHEN pin_introdus IS NOT NULL AND pin_introdus <> pin_real THEN 'PIN incorect'
            WHEN pin_introdus IS NULL
                 AND (cvv_introdus IS NULL OR cvv_introdus <> cvv_real)
                THEN 'CVV incorect'
            WHEN pin_introdus IS NULL
                 AND (data_exp_introdusa IS NULL OR TRUNC(data_exp_introdusa) <> TRUNC(data_exp_reala))
                THEN 'Data expirare incorecta'
            WHEN TRUNC(data_exp_reala) < TRUNC(data_tranzactie) THEN 'Card expirat'
            WHEN cont_status <> 'ACTIVE' THEN 'Cont curent inactiv'
            WHEN cod_valuta = 'RON' AND sold_valuta < suma_totala THEN 'Fonduri insuficiente'
            WHEN cod_valuta <> 'RON' AND sold_valuta < suma_totala AND rata_schimb IS NULL
                THEN 'Lipsa rata de conversie pentru data tranzactiei'
            WHEN cod_valuta <> 'RON' AND sold_valuta < suma_totala
                 AND NVL(sold_ron, 0) < ROUND((suma_totala - sold_valuta) * rata_schimb, 2)
                THEN 'Fonduri insuficiente pentru split-payment'
            ELSE NULL
        END AS motiv_esuare
    FROM calc
)
SELECT
    card_id,
    valuta_id,
    suma_totala,
    nume_destinatie,
    CASE
        WHEN motiv_esuare IS NOT NULL THEN 0.00
        WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN suma_totala
        ELSE sold_valuta
    END AS suma_valuta,
    CASE
        WHEN motiv_esuare IS NOT NULL THEN 0.00
        WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN 0.00
        ELSE ROUND((suma_totala - sold_valuta) * rata_schimb, 2)
    END AS suma_split_RON,
    CASE
        WHEN motiv_esuare IS NOT NULL THEN NULL
        WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN NULL
        ELSE rata_schimb
    END AS rata_conversie,
    data_tranzactie,
    CASE
        WHEN motiv_esuare IS NULL THEN 'SUCCES'
        ELSE 'FAILED'
    END AS status,
    motiv_esuare
FROM verificare;

--11.2

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
)
WITH params AS (
    SELECT
        '4111222233334444' AS numar_card,
        '0815'             AS pin_introdus,
        NULL               AS cvv_introdus,
        NULL               AS data_exp_introdusa,
        45.00              AS suma_totala,
        'Kaufland'         AS nume_destinatie,
        DATE '2027-11-21'  AS data_tranzactie
    FROM dual
),
card_info AS (
    SELECT
        p.numar_card, p.pin_introdus, p.cvv_introdus, p.data_exp_introdusa,
        p.suma_totala, p.nume_destinatie, p.data_tranzactie,
        (SELECT c.id FROM Carduri c WHERE c.numar_card = p.numar_card) AS card_id,
        (SELECT c.pin FROM Carduri c WHERE c.numar_card = p.numar_card) AS pin_real,
        (SELECT c.cvv FROM Carduri c WHERE c.numar_card = p.numar_card) AS cvv_real,
        (SELECT c.data_expirare FROM Carduri c WHERE c.numar_card = p.numar_card) AS data_exp_reala,
        (SELECT c.status FROM Carduri c WHERE c.numar_card = p.numar_card) AS card_status,
        (SELECT cc.status FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS cont_status,
        (SELECT cc.client_id FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS client_id,
        (SELECT cc.valuta_id FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS valuta_id,
        (SELECT v.cod FROM Valute v, Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id AND v.id = cc.valuta_id) AS cod_valuta,
        (SELECT cc.sold FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS sold_valuta
    FROM params p
),
calc AS (
    SELECT
        ci.card_id, ci.pin_introdus, ci.pin_real, ci.cvv_introdus, ci.cvv_real,
        ci.data_exp_introdusa, ci.data_exp_reala, ci.card_status, ci.cont_status,
        ci.valuta_id, ci.cod_valuta, ci.suma_totala, ci.nume_destinatie, ci.data_tranzactie,
        NVL(ci.sold_valuta, 0) AS sold_valuta,
        (SELECT cc_ron.sold FROM Conturi_Curente cc_ron, Valute v_ron WHERE cc_ron.client_id = ci.client_id AND v_ron.cod = 'RON' AND cc_ron.valuta_id = v_ron.id) AS sold_ron,
        (SELECT rc.rata_schimb FROM Rate_Conversie rc, Valute v_ron WHERE rc.valuta_sursa_id = ci.valuta_id AND v_ron.cod = 'RON' AND rc.valuta_destinatie_id = v_ron.id AND TRUNC(rc.data_actualizare) = ci.data_tranzactie) AS rata_schimb
    FROM card_info ci
),
verificare AS (
    SELECT
        card_id, valuta_id, cod_valuta, suma_totala, nume_destinatie, data_tranzactie,
        sold_valuta, NVL(sold_ron, 0) AS sold_ron, rata_schimb,
        CASE
            WHEN card_id IS NULL THEN 'Numar de card invalid'
            WHEN card_status <> 'ACTIVE' THEN 'Card inactiv'
            WHEN pin_introdus IS NOT NULL AND pin_introdus <> pin_real THEN 'PIN incorect'
            WHEN pin_introdus IS NULL AND (cvv_introdus IS NULL OR cvv_introdus <> cvv_real) THEN 'CVV incorect'
            WHEN pin_introdus IS NULL AND (data_exp_introdusa IS NULL OR TRUNC(data_exp_introdusa) <> TRUNC(data_exp_reala)) THEN 'Data expirare incorecta'
            WHEN TRUNC(data_exp_reala) < TRUNC(data_tranzactie) THEN 'Card expirat'
            WHEN cont_status <> 'ACTIVE' THEN 'Cont curent inactiv'
            WHEN cod_valuta = 'RON' AND sold_valuta < suma_totala THEN 'Fonduri insuficiente'
            WHEN cod_valuta <> 'RON' AND sold_valuta < suma_totala AND rata_schimb IS NULL THEN 'Lipsa rata de conversie pentru data tranzactiei'
            WHEN cod_valuta <> 'RON' AND sold_valuta < suma_totala AND NVL(sold_ron, 0) < ROUND((suma_totala - sold_valuta) * rata_schimb, 2) THEN 'Fonduri insuficiente pentru split-payment'
            ELSE NULL
        END AS motiv_esuare
    FROM calc
)
SELECT
    card_id, valuta_id, suma_totala, nume_destinatie,
    CASE WHEN motiv_esuare IS NOT NULL THEN 0.00 WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN suma_totala ELSE sold_valuta END AS suma_valuta,
    CASE WHEN motiv_esuare IS NOT NULL THEN 0.00 WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN 0.00 ELSE ROUND((suma_totala - sold_valuta) * rata_schimb, 2) END AS suma_split_RON,
    CASE WHEN motiv_esuare IS NOT NULL THEN NULL WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN NULL ELSE rata_schimb END AS rata_conversie,
    data_tranzactie,
    CASE WHEN motiv_esuare IS NULL THEN 'SUCCES' ELSE 'FAILED' END AS status,
    motiv_esuare
FROM verificare;

-- 11.3

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
)
WITH params AS (
    SELECT
        '4111222233334444' AS numar_card,
        '9999'             AS pin_introdus,
        NULL               AS cvv_introdus,
        NULL               AS data_exp_introdusa,
        60.00              AS suma_totala,
        'Lidl'             AS nume_destinatie,
        DATE '2027-11-21'  AS data_tranzactie
    FROM dual
),
card_info AS (
    SELECT
        p.numar_card, p.pin_introdus, p.cvv_introdus, p.data_exp_introdusa,
        p.suma_totala, p.nume_destinatie, p.data_tranzactie,
        (SELECT c.id FROM Carduri c WHERE c.numar_card = p.numar_card) AS card_id,
        (SELECT c.pin FROM Carduri c WHERE c.numar_card = p.numar_card) AS pin_real,
        (SELECT c.cvv FROM Carduri c WHERE c.numar_card = p.numar_card) AS cvv_real,
        (SELECT c.data_expirare FROM Carduri c WHERE c.numar_card = p.numar_card) AS data_exp_reala,
        (SELECT c.status FROM Carduri c WHERE c.numar_card = p.numar_card) AS card_status,
        (SELECT cc.status FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS cont_status,
        (SELECT cc.client_id FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS client_id,
        (SELECT cc.valuta_id FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS valuta_id,
        (SELECT v.cod FROM Valute v, Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id AND v.id = cc.valuta_id) AS cod_valuta,
        (SELECT cc.sold FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS sold_valuta
    FROM params p
),
calc AS (
    SELECT
        ci.card_id, ci.pin_introdus, ci.pin_real, ci.cvv_introdus, ci.cvv_real,
        ci.data_exp_introdusa, ci.data_exp_reala, ci.card_status, ci.cont_status,
        ci.valuta_id, ci.cod_valuta, ci.suma_totala, ci.nume_destinatie, ci.data_tranzactie,
        NVL(ci.sold_valuta, 0) AS sold_valuta,
        (SELECT cc_ron.sold FROM Conturi_Curente cc_ron, Valute v_ron WHERE cc_ron.client_id = ci.client_id AND v_ron.cod = 'RON' AND cc_ron.valuta_id = v_ron.id) AS sold_ron,
        (SELECT rc.rata_schimb FROM Rate_Conversie rc, Valute v_ron WHERE rc.valuta_sursa_id = ci.valuta_id AND v_ron.cod = 'RON' AND rc.valuta_destinatie_id = v_ron.id AND TRUNC(rc.data_actualizare) = ci.data_tranzactie) AS rata_schimb
    FROM card_info ci
),
verificare AS (
    SELECT
        card_id, valuta_id, cod_valuta, suma_totala, nume_destinatie, data_tranzactie,
        sold_valuta, NVL(sold_ron, 0) AS sold_ron, rata_schimb,
        CASE
            WHEN card_id IS NULL THEN 'Numar de card invalid'
            WHEN card_status <> 'ACTIVE' THEN 'Card inactiv'
            WHEN pin_introdus IS NOT NULL AND pin_introdus <> pin_real THEN 'PIN incorect'
            WHEN pin_introdus IS NULL AND (cvv_introdus IS NULL OR cvv_introdus <> cvv_real) THEN 'CVV incorect'
            WHEN pin_introdus IS NULL AND (data_exp_introdusa IS NULL OR TRUNC(data_exp_introdusa) <> TRUNC(data_exp_reala)) THEN 'Data expirare incorecta'
            WHEN TRUNC(data_exp_reala) < TRUNC(data_tranzactie) THEN 'Card expirat'
            WHEN cont_status <> 'ACTIVE' THEN 'Cont curent inactiv'
            WHEN cod_valuta = 'RON' AND sold_valuta < suma_totala THEN 'Fonduri insuficiente'
            WHEN cod_valuta <> 'RON' AND sold_valuta < suma_totala AND rata_schimb IS NULL THEN 'Lipsa rata de conversie pentru data tranzactiei'
            WHEN cod_valuta <> 'RON' AND sold_valuta < suma_totala AND NVL(sold_ron, 0) < ROUND((suma_totala - sold_valuta) * rata_schimb, 2) THEN 'Fonduri insuficiente pentru split-payment'
            ELSE NULL
        END AS motiv_esuare
    FROM calc
)
SELECT
    card_id, valuta_id, suma_totala, nume_destinatie,
    CASE WHEN motiv_esuare IS NOT NULL THEN 0.00 WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN suma_totala ELSE sold_valuta END AS suma_valuta,
    CASE WHEN motiv_esuare IS NOT NULL THEN 0.00 WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN 0.00 ELSE ROUND((suma_totala - sold_valuta) * rata_schimb, 2) END AS suma_split_RON,
    CASE WHEN motiv_esuare IS NOT NULL THEN NULL WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN NULL ELSE rata_schimb END AS rata_conversie,
    data_tranzactie,
    CASE WHEN motiv_esuare IS NULL THEN 'SUCCES' ELSE 'FAILED' END AS status,
    motiv_esuare
FROM verificare;

-- 11.4

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
)
WITH params AS (
    SELECT
        '5200111122223333' AS numar_card,
        NULL               AS pin_introdus,
        '047'              AS cvv_introdus,
        DATE '2028-12-31'  AS data_exp_introdusa,
        50.00              AS suma_totala,
        'Amazon EU'        AS nume_destinatie,
        DATE '2027-11-22'  AS data_tranzactie
    FROM dual
),
card_info AS (
    SELECT
        p.numar_card, p.pin_introdus, p.cvv_introdus, p.data_exp_introdusa,
        p.suma_totala, p.nume_destinatie, p.data_tranzactie,
        (SELECT c.id FROM Carduri c WHERE c.numar_card = p.numar_card) AS card_id,
        (SELECT c.pin FROM Carduri c WHERE c.numar_card = p.numar_card) AS pin_real,
        (SELECT c.cvv FROM Carduri c WHERE c.numar_card = p.numar_card) AS cvv_real,
        (SELECT c.data_expirare FROM Carduri c WHERE c.numar_card = p.numar_card) AS data_exp_reala,
        (SELECT c.status FROM Carduri c WHERE c.numar_card = p.numar_card) AS card_status,
        (SELECT cc.status FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS cont_status,
        (SELECT cc.client_id FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS client_id,
        (SELECT cc.valuta_id FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS valuta_id,
        (SELECT v.cod FROM Valute v, Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id AND v.id = cc.valuta_id) AS cod_valuta,
        (SELECT cc.sold FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS sold_valuta
    FROM params p
),
calc AS (
    SELECT
        ci.card_id, ci.pin_introdus, ci.pin_real, ci.cvv_introdus, ci.cvv_real,
        ci.data_exp_introdusa, ci.data_exp_reala, ci.card_status, ci.cont_status,
        ci.valuta_id, ci.cod_valuta, ci.suma_totala, ci.nume_destinatie, ci.data_tranzactie,
        NVL(ci.sold_valuta, 0) AS sold_valuta,
        (SELECT cc_ron.sold FROM Conturi_Curente cc_ron, Valute v_ron WHERE cc_ron.client_id = ci.client_id AND v_ron.cod = 'RON' AND cc_ron.valuta_id = v_ron.id) AS sold_ron,
        (SELECT rc.rata_schimb FROM Rate_Conversie rc, Valute v_ron WHERE rc.valuta_sursa_id = ci.valuta_id AND v_ron.cod = 'RON' AND rc.valuta_destinatie_id = v_ron.id AND TRUNC(rc.data_actualizare) = ci.data_tranzactie) AS rata_schimb
    FROM card_info ci
),
verificare AS (
    SELECT
        card_id, valuta_id, cod_valuta, suma_totala, nume_destinatie, data_tranzactie,
        sold_valuta, NVL(sold_ron, 0) AS sold_ron, rata_schimb,
        CASE
            WHEN card_id IS NULL THEN 'Numar de card invalid'
            WHEN card_status <> 'ACTIVE' THEN 'Card inactiv'
            WHEN pin_introdus IS NOT NULL AND pin_introdus <> pin_real THEN 'PIN incorect'
            WHEN pin_introdus IS NULL AND (cvv_introdus IS NULL OR cvv_introdus <> cvv_real) THEN 'CVV incorect'
            WHEN pin_introdus IS NULL AND (data_exp_introdusa IS NULL OR TRUNC(data_exp_introdusa) <> TRUNC(data_exp_reala)) THEN 'Data expirare incorecta'
            WHEN TRUNC(data_exp_reala) < TRUNC(data_tranzactie) THEN 'Card expirat'
            WHEN cont_status <> 'ACTIVE' THEN 'Cont curent inactiv'
            WHEN cod_valuta = 'RON' AND sold_valuta < suma_totala THEN 'Fonduri insuficiente'
            WHEN cod_valuta <> 'RON' AND sold_valuta < suma_totala AND rata_schimb IS NULL THEN 'Lipsa rata de conversie pentru data tranzactiei'
            WHEN cod_valuta <> 'RON' AND sold_valuta < suma_totala AND NVL(sold_ron, 0) < ROUND((suma_totala - sold_valuta) * rata_schimb, 2) THEN 'Fonduri insuficiente pentru split-payment'
            ELSE NULL
        END AS motiv_esuare
    FROM calc
)
SELECT
    card_id, valuta_id, suma_totala, nume_destinatie,
    CASE WHEN motiv_esuare IS NOT NULL THEN 0.00 WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN suma_totala ELSE sold_valuta END AS suma_valuta,
    CASE WHEN motiv_esuare IS NOT NULL THEN 0.00 WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN 0.00 ELSE ROUND((suma_totala - sold_valuta) * rata_schimb, 2) END AS suma_split_RON,
    CASE WHEN motiv_esuare IS NOT NULL THEN NULL WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN NULL ELSE rata_schimb END AS rata_conversie,
    data_tranzactie,
    CASE WHEN motiv_esuare IS NULL THEN 'SUCCES' ELSE 'FAILED' END AS status,
    motiv_esuare
FROM verificare;

-- 11.5

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
)
WITH params AS (
    SELECT
        '4539111122223333' AS numar_card,
        NULL               AS pin_introdus,
        '312'              AS cvv_introdus,
        DATE '2025-05-31'  AS data_exp_introdusa,
        30.00              AS suma_totala,
        'Netflix'          AS nume_destinatie,
        DATE '2027-11-23'  AS data_tranzactie
    FROM dual
),
card_info AS (
    SELECT
        p.numar_card, p.pin_introdus, p.cvv_introdus, p.data_exp_introdusa,
        p.suma_totala, p.nume_destinatie, p.data_tranzactie,
        (SELECT c.id FROM Carduri c WHERE c.numar_card = p.numar_card) AS card_id,
        (SELECT c.pin FROM Carduri c WHERE c.numar_card = p.numar_card) AS pin_real,
        (SELECT c.cvv FROM Carduri c WHERE c.numar_card = p.numar_card) AS cvv_real,
        (SELECT c.data_expirare FROM Carduri c WHERE c.numar_card = p.numar_card) AS data_exp_reala,
        (SELECT c.status FROM Carduri c WHERE c.numar_card = p.numar_card) AS card_status,
        (SELECT cc.status FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS cont_status,
        (SELECT cc.client_id FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS client_id,
        (SELECT cc.valuta_id FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS valuta_id,
        (SELECT v.cod FROM Valute v, Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id AND v.id = cc.valuta_id) AS cod_valuta,
        (SELECT cc.sold FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS sold_valuta
    FROM params p
),
calc AS (
    SELECT
        ci.card_id, ci.pin_introdus, ci.pin_real, ci.cvv_introdus, ci.cvv_real,
        ci.data_exp_introdusa, ci.data_exp_reala, ci.card_status, ci.cont_status,
        ci.valuta_id, ci.cod_valuta, ci.suma_totala, ci.nume_destinatie, ci.data_tranzactie,
        NVL(ci.sold_valuta, 0) AS sold_valuta,
        (SELECT cc_ron.sold FROM Conturi_Curente cc_ron, Valute v_ron WHERE cc_ron.client_id = ci.client_id AND v_ron.cod = 'RON' AND cc_ron.valuta_id = v_ron.id) AS sold_ron,
        (SELECT rc.rata_schimb FROM Rate_Conversie rc, Valute v_ron WHERE rc.valuta_sursa_id = ci.valuta_id AND v_ron.cod = 'RON' AND rc.valuta_destinatie_id = v_ron.id AND TRUNC(rc.data_actualizare) = ci.data_tranzactie) AS rata_schimb
    FROM card_info ci
),
verificare AS (
    SELECT
        card_id, valuta_id, cod_valuta, suma_totala, nume_destinatie, data_tranzactie,
        sold_valuta, NVL(sold_ron, 0) AS sold_ron, rata_schimb,
        CASE
            WHEN card_id IS NULL THEN 'Numar de card invalid'
            WHEN card_status <> 'ACTIVE' THEN 'Card inactiv'
            WHEN pin_introdus IS NOT NULL AND pin_introdus <> pin_real THEN 'PIN incorect'
            WHEN pin_introdus IS NULL AND (cvv_introdus IS NULL OR cvv_introdus <> cvv_real) THEN 'CVV incorect'
            WHEN pin_introdus IS NULL AND (data_exp_introdusa IS NULL OR TRUNC(data_exp_introdusa) <> TRUNC(data_exp_reala)) THEN 'Data expirare incorecta'
            WHEN TRUNC(data_exp_reala) < TRUNC(data_tranzactie) THEN 'Card expirat'
            WHEN cont_status <> 'ACTIVE' THEN 'Cont curent inactiv'
            WHEN cod_valuta = 'RON' AND sold_valuta < suma_totala THEN 'Fonduri insuficiente'
            WHEN cod_valuta <> 'RON' AND sold_valuta < suma_totala AND rata_schimb IS NULL THEN 'Lipsa rata de conversie pentru data tranzactiei'
            WHEN cod_valuta <> 'RON' AND sold_valuta < suma_totala AND NVL(sold_ron, 0) < ROUND((suma_totala - sold_valuta) * rata_schimb, 2) THEN 'Fonduri insuficiente pentru split-payment'
            ELSE NULL
        END AS motiv_esuare
    FROM calc
)
SELECT
    card_id, valuta_id, suma_totala, nume_destinatie,
    CASE WHEN motiv_esuare IS NOT NULL THEN 0.00 WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN suma_totala ELSE sold_valuta END AS suma_valuta,
    CASE WHEN motiv_esuare IS NOT NULL THEN 0.00 WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN 0.00 ELSE ROUND((suma_totala - sold_valuta) * rata_schimb, 2) END AS suma_split_RON,
    CASE WHEN motiv_esuare IS NOT NULL THEN NULL WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN NULL ELSE rata_schimb END AS rata_conversie,
    data_tranzactie,
    CASE WHEN motiv_esuare IS NULL THEN 'SUCCES' ELSE 'FAILED' END AS status,
    motiv_esuare
FROM verificare;

-- 11.6

INSERT INTO Plati (
    card_id, valuta_id, suma_totala, nume_destinatie,
    suma_valuta, suma_split_RON, rata_conversie,
    data_tranzactie, status, motiv_esuare
)
WITH params AS (
    SELECT
        '4916111122223333' AS numar_card,
        NULL               AS pin_introdus,
        '704'              AS cvv_introdus,
        DATE '2028-09-30'  AS data_exp_introdusa,
        120.00             AS suma_totala,
        'Apple Services'   AS nume_destinatie,
        DATE '2027-11-24'  AS data_tranzactie
    FROM dual
),
card_info AS (
    SELECT
        p.numar_card, p.pin_introdus, p.cvv_introdus, p.data_exp_introdusa,
        p.suma_totala, p.nume_destinatie, p.data_tranzactie,
        (SELECT c.id FROM Carduri c WHERE c.numar_card = p.numar_card) AS card_id,
        (SELECT c.pin FROM Carduri c WHERE c.numar_card = p.numar_card) AS pin_real,
        (SELECT c.cvv FROM Carduri c WHERE c.numar_card = p.numar_card) AS cvv_real,
        (SELECT c.data_expirare FROM Carduri c WHERE c.numar_card = p.numar_card) AS data_exp_reala,
        (SELECT c.status FROM Carduri c WHERE c.numar_card = p.numar_card) AS card_status,
        (SELECT cc.status FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS cont_status,
        (SELECT cc.client_id FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS client_id,
        (SELECT cc.valuta_id FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS valuta_id,
        (SELECT v.cod FROM Valute v, Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id AND v.id = cc.valuta_id) AS cod_valuta,
        (SELECT cc.sold FROM Conturi_Curente cc, Carduri c WHERE c.numar_card = p.numar_card AND cc.id = c.cont_id) AS sold_valuta
    FROM params p
),
calc AS (
    SELECT
        ci.card_id, ci.pin_introdus, ci.pin_real, ci.cvv_introdus, ci.cvv_real,
        ci.data_exp_introdusa, ci.data_exp_reala, ci.card_status, ci.cont_status,
        ci.valuta_id, ci.cod_valuta, ci.suma_totala, ci.nume_destinatie, ci.data_tranzactie,
        NVL(ci.sold_valuta, 0) AS sold_valuta,
        (SELECT cc_ron.sold FROM Conturi_Curente cc_ron, Valute v_ron WHERE cc_ron.client_id = ci.client_id AND v_ron.cod = 'RON' AND cc_ron.valuta_id = v_ron.id) AS sold_ron,
        (SELECT rc.rata_schimb FROM Rate_Conversie rc, Valute v_ron WHERE rc.valuta_sursa_id = ci.valuta_id AND v_ron.cod = 'RON' AND rc.valuta_destinatie_id = v_ron.id AND TRUNC(rc.data_actualizare) = ci.data_tranzactie) AS rata_schimb
    FROM card_info ci
),
verificare AS (
    SELECT
        card_id, valuta_id, cod_valuta, suma_totala, nume_destinatie, data_tranzactie,
        sold_valuta, NVL(sold_ron, 0) AS sold_ron, rata_schimb,
        CASE
            WHEN card_id IS NULL THEN 'Numar de card invalid'
            WHEN card_status <> 'ACTIVE' THEN 'Card inactiv'
            WHEN pin_introdus IS NOT NULL AND pin_introdus <> pin_real THEN 'PIN incorect'
            WHEN pin_introdus IS NULL AND (cvv_introdus IS NULL OR cvv_introdus <> cvv_real) THEN 'CVV incorect'
            WHEN pin_introdus IS NULL AND (data_exp_introdusa IS NULL OR TRUNC(data_exp_introdusa) <> TRUNC(data_exp_reala)) THEN 'Data expirare incorecta'
            WHEN TRUNC(data_exp_reala) < TRUNC(data_tranzactie) THEN 'Card expirat'
            WHEN cont_status <> 'ACTIVE' THEN 'Cont curent inactiv'
            WHEN cod_valuta = 'RON' AND sold_valuta < suma_totala THEN 'Fonduri insuficiente'
            WHEN cod_valuta <> 'RON' AND sold_valuta < suma_totala AND rata_schimb IS NULL THEN 'Lipsa rata de conversie pentru data tranzactiei'
            WHEN cod_valuta <> 'RON' AND sold_valuta < suma_totala AND NVL(sold_ron, 0) < ROUND((suma_totala - sold_valuta) * rata_schimb, 2) THEN 'Fonduri insuficiente pentru split-payment'
            ELSE NULL
        END AS motiv_esuare
    FROM calc
)
SELECT
    card_id, valuta_id, suma_totala, nume_destinatie,
    CASE WHEN motiv_esuare IS NOT NULL THEN 0.00 WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN suma_totala ELSE sold_valuta END AS suma_valuta,
    CASE WHEN motiv_esuare IS NOT NULL THEN 0.00 WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN 0.00 ELSE ROUND((suma_totala - sold_valuta) * rata_schimb, 2) END AS suma_split_RON,
    CASE WHEN motiv_esuare IS NOT NULL THEN NULL WHEN cod_valuta = 'RON' OR sold_valuta >= suma_totala THEN NULL ELSE rata_schimb END AS rata_conversie,
    data_tranzactie,
    CASE WHEN motiv_esuare IS NULL THEN 'SUCCES' ELSE 'FAILED' END AS status,
    motiv_esuare
FROM verificare;

-- #16 - Conturi_Economii

INSERT INTO Conturi_Economii (client_id, valuta_id, sold, status, data_deschidere)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Valute WHERE cod = 'RON'),
    1000, 'ACTIVE', DATE '2026-10-06'
);

INSERT INTO Conturi_Economii (client_id, valuta_id, sold, status, data_deschidere)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Valute WHERE cod = 'EUR'),
    200, 'ACTIVE', DATE '2026-11-30'
);

INSERT INTO Conturi_Economii (client_id, valuta_id, sold, status, data_deschidere)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Ionescu' AND prenume = 'Maria'),
    (SELECT id FROM Valute WHERE cod = 'RON'),
    350, 'ACTIVE', DATE '2026-11-03'
);

INSERT INTO Conturi_Economii (client_id, valuta_id, sold, status, data_deschidere)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Ionescu' AND prenume = 'Maria'),
    (SELECT id FROM Valute WHERE cod = 'EUR'),
    0, 'INACTIVE', DATE '2026-11-16'
);

-- #17 - Tranzactii_Economii

-- 17.1 depunere reusita (RON)

INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON'),
    (SELECT ce.id FROM Conturi_Economii ce, Clienti cl, Valute v
     WHERE ce.client_id = cl.id AND ce.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON'),
    1000, 'DEPUNERE', 'SUCCESS', DATE '2026-10-10', NULL
);

-- 17.2 retragere reusita (RON)

INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON'),
    (SELECT ce.id FROM Conturi_Economii ce, Clienti cl, Valute v
     WHERE ce.client_id = cl.id AND ce.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON'),
    200, 'RETRAGERE', 'SUCCESS', DATE '2026-11-03', NULL
);

-- 17.3 depunere reusita (RON)

INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'RON'),
    (SELECT ce.id FROM Conturi_Economii ce, Clienti cl, Valute v
     WHERE ce.client_id = cl.id AND ce.valuta_id = v.Id
       AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'RON'),
    300, 'DEPUNERE', 'SUCCESS', DATE '2026-11-15', NULL
);

-- 17.4 depunere esuata (RON)

INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'RON'),
    (SELECT ce.id FROM Conturi_Economii ce, Clienti cl, Valute v
     WHERE ce.client_id = cl.id AND ce.valuta_id = v.Id
       AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'RON'),
    5000, 'DEPUNERE', 'FAIL', DATE '2026-11-29', 'Fonduri insuficiente in contul curent'
);

-- 17.5 depunere reusita (EUR)

INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'EUR'),
    (SELECT ce.id FROM Conturi_Economii ce, Clienti cl, Valute v
     WHERE ce.client_id = cl.id AND ce.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'EUR'),
    150, 'DEPUNERE', 'SUCCESS', DATE '2026-12-01', NULL
);

-- 17.6 retragere esuata (EUR)

INSERT INTO Tranzactii_Economii (cont_curent_id, cont_economii_id, suma, tip_operatiune, status, data_tranzactie, motiv_esuare)
VALUES (
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'EUR'),
    (SELECT ce.id FROM Conturi_Economii ce, Clienti cl, Valute v
     WHERE ce.client_id = cl.id AND ce.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'EUR'),
    400, 'RETRAGERE', 'FAIL', DATE '2026-12-04', 'Fonduri insuficiente in contul de economii'
);

-- #19 - Portofele_Puncte

INSERT INTO Portofele_Puncte (client_id, sold, data_creare)
SELECT cl.id, 1500, DATE '2026-01-10'
FROM Clienti cl
WHERE cl.nume = 'Popescu' AND cl.prenume = 'Andrei';

INSERT INTO Portofele_Puncte (client_id, sold, data_creare)
SELECT cl.id, 0, DATE '2026-02-03'
FROM Clienti cl
WHERE cl.nume = 'Ionescu' AND cl.prenume = 'Maria';

-- #20 - Optiuni_Rascumparare

INSERT INTO Optiuni_Rascumparare (denumire, descriere, cost, stoc_disponibil)
VALUES ('Voucher eMAG 50 RON', 'Voucher valabil 6 luni la emag.ro', 5000, 120);

INSERT INTO Optiuni_Rascumparare (denumire, descriere, cost, stoc_disponibil)
VALUES ('Cafea gratuita', 'O cafea la partenerii Revolut', 800, 500);

INSERT INTO Optiuni_Rascumparare (denumire, descriere, cost, stoc_disponibil)
VALUES ('Reducere abonament Plus', NULL, 2500, 50);

INSERT INTO Optiuni_Rascumparare (denumire, descriere, cost, stoc_disponibil)
VALUES ('Casti wireless', 'Casti Bluetooth cu stoc limitat', 25000, 0);

    -- #21 - Tranzactii_Puncte

    -- CASTIGARE: puncte primite pentru o plata (suma pozitiva)
    INSERT INTO Tranzactii_Puncte
        (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
    VALUES (
        85, 'CASTIGARE', DATE '2026-11-20',
        (SELECT pp.id FROM Portofele_Puncte pp, Clienti cl
        WHERE pp.client_id = cl.id AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei'),
        (SELECT MIN(p.id) FROM Plati p WHERE p.nume_destinatie = 'Mega Image'),
        NULL
    );

    -- RASCUMPARARE: puncte cheltuite pe o optiune (suma negativa)
    INSERT INTO Tranzactii_Puncte
        (suma, tip_operatiune, data_tranzactie, portofel_id, plata_referinta_id, optiune_rascumparare_id)
    VALUES (
        -800, 'RASCUMPARARE', DATE '2026-11-25',
        (SELECT pp.id FROM Portofele_Puncte pp, Clienti cl
        WHERE pp.client_id = cl.id AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei'),
        NULL,
        (SELECT o.id FROM Optiuni_Rascumparare o WHERE o.denumire = 'Cafea gratuita')
    );

SELECT 'Portofele_Puncte' AS tabel, COUNT(*) AS randuri FROM Portofele_Puncte
UNION ALL
SELECT 'Optiuni_Rascumparare', COUNT(*) FROM Optiuni_Rascumparare
UNION ALL
SELECT 'Tranzactii_Puncte', COUNT(*) FROM Tranzactii_Puncte;

-- #22 - Campanii_Referral
-- (aceeasi campanie se repeta lunar; fiecare dureaza cel mult o luna)

INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Invita un prieten', DATE '2026-10-01', DATE '2026-10-31', 3, 30, 'INACTIVE');

INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Invita un prieten', DATE '2026-11-01', DATE '2026-11-30', 3, 40, 'INACTIVE');

INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Black Friday Referral', DATE '2026-11-20', DATE '2026-12-20', 5, 50, 'ACTIVE');

INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Invita un prieten', DATE '2026-12-01', DATE '2026-12-31', 3, 30, 'ACTIVE');

INSERT INTO Campanii_Referral (denumire, data_inceput, data_sfarsit, min_tranzactii, min_suma_ron, status)
VALUES ('Invita un prieten', DATE '2027-01-01', DATE '2027-01-31', 3, 30, 'INACTIVE');

-- #24 - Invitatii_Referral

-- 24.1 invitatie completata (campania din octombrie)

INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Clienti WHERE nume = 'Ionescu' AND prenume = 'Maria'),
    (SELECT id FROM Campanii_Referral WHERE denumire = 'Invita un prieten' AND data_inceput = DATE '2026-10-01'),
    'COMPLETED', DATE '2026-10-03'
);

-- 24.2 invitatie expirata (campania din octombrie)

INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Clienti WHERE nume = 'Georgescu' AND prenume = 'Radu'),
    (SELECT id FROM Campanii_Referral WHERE denumire = 'Invita un prieten' AND data_inceput = DATE '2026-10-01'),
    'EXPIRED', DATE '2026-10-20'
);

-- 24.3 invitatie completata (campania din noiembrie)

INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Ionescu' AND prenume = 'Maria'),
    (SELECT id FROM Clienti WHERE nume = 'Stan' AND prenume = 'Elena'),
    (SELECT id FROM Campanii_Referral WHERE denumire = 'Invita un prieten' AND data_inceput = DATE '2026-11-01'),
    'COMPLETED', DATE '2026-11-10'
);

-- 24.4 invitatie expirata (campania din noiembrie)

INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Ionescu' AND prenume = 'Maria'),
    (SELECT id FROM Clienti WHERE nume = 'Moldovan' AND prenume = 'Victor'),
    (SELECT id FROM Campanii_Referral WHERE denumire = 'Invita un prieten' AND data_inceput = DATE '2026-11-01'),
    'EXPIRED', DATE '2026-11-18'
);

-- 24.5 invitatie in asteptare (Black Friday)

INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Popescu' AND prenume = 'Andrei'),
    (SELECT id FROM Clienti WHERE nume = 'Dumitrescu' AND prenume = 'Ana'),
    (SELECT id FROM Campanii_Referral WHERE denumire = 'Black Friday Referral' AND data_inceput = DATE '2026-11-20'),
    'PENDING', DATE '2026-11-25'
);

-- 24.6 invitatie in asteptare (campania din decembrie)

INSERT INTO Invitatii_Referral (client_invita_id, client_nou_id, campanie_id, status, data_invitatie)
VALUES (
    (SELECT id FROM Clienti WHERE nume = 'Ionescu' AND prenume = 'Maria'),
    (SELECT id FROM Clienti WHERE nume = 'Ilie' AND prenume = 'Sorina'),
    (SELECT id FROM Campanii_Referral WHERE denumire = 'Invita un prieten' AND data_inceput = DATE '2026-12-01'),
    'PENDING', DATE '2026-12-04'
);

-- #25 - Istoric_Referral

INSERT INTO Istoric_Referral (id, suma, data_tranzactie, depozit_referinta_id, invitatie_id)
VALUES (
    Istoric_Referral_id_SEQ.NEXTVAL,
    50,
    DATE '2026-12-01',
    (SELECT id FROM Depozite WHERE nume_sursa = 'Revolut Referral'),
    (SELECT i.id FROM Invitatii_Referral i, Clienti ci, Clienti cn
     WHERE i.client_invita_id = ci.id AND i.client_nou_id = cn.id
       AND ci.nume = 'Popescu' AND ci.prenume = 'Andrei'
       AND cn.nume = 'Ionescu' AND cn.prenume = 'Maria'
       AND i.status = 'COMPLETED')
);

-- #4 - Valute

INSERT INTO Valute (Id, Cod, Denumire) VALUES (Valute_Id_SEQ.NEXTVAL, 'RON', 'Leu romanesc');
INSERT INTO Valute (Id, Cod, Denumire) VALUES (Valute_Id_SEQ.NEXTVAL, 'EUR', 'Euro');
INSERT INTO Valute (Id, Cod, Denumire) VALUES (Valute_Id_SEQ.NEXTVAL, 'GBP', 'Lira sterlina');
INSERT INTO Valute (Id, Cod, Denumire) VALUES (Valute_Id_SEQ.NEXTVAL, 'USD', 'Dolar american');

-- #8 - Beneficii_Abonament_NM

INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT Id FROM Valute WHERE Cod = 'RON'),
    0.0200, 1.00
);

INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    0.0100, 1.00
);

INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Plus'),
    (SELECT Id FROM Valute WHERE Cod = 'RON'),
    0.0325, 1.50
);

INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Plus'),
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    0.0175, 1.50
);

INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Metal'),
    (SELECT Id FROM Valute WHERE Cod = 'RON'),
    0.0450, 2.00
);

INSERT INTO Beneficii_Abonament_NM (abonament_id, valuta_id, rata_dobanda_anuala, multiplicator_puncte)
VALUES (
    (SELECT id FROM Abonamente WHERE denumire = 'Metal'),
    (SELECT Id FROM Valute WHERE Cod = 'USD'),
    0.0350, 2.00
);

-- #13 - Transferuri_externe
-- 13.1 transfer reusit, integral din contul in valuta (fara split / conversie)
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
SELECT
    Transferuri_externe_Id_SEQ.NEXTVAL,
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'EUR'),
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON'),
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'EUR'),
    100, 100, 0, NULL, DATE '2026-11-10', 'SUCCESS', NULL
FROM dual;

-- 13.2 transfer reusit cu split (partial din valuta, restul convertit din RON)
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
SELECT
    Transferuri_externe_Id_SEQ.NEXTVAL,
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'EUR'),
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON'),
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'EUR'),
    250, 150, 500, 5.00, DATE '2026-11-12', 'SUCCESS', NULL
FROM dual;

-- 13.3 transfer esuat (status FAIL si motiv_esuare completat)
INSERT INTO Transferuri_externe (
    Id, Client_sursa_valuta_id, Client_sursa_RON_id, Cont_destinatie_id,
    Suma_totala, Suma_debitata_valuta, Suma_debitata_RON, Rata_conversie,
    Data_tranzactie, Status, Motiv_esuare
)
SELECT
    Transferuri_externe_Id_SEQ.NEXTVAL,
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'EUR'),
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON'),
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'EUR'),
    50, 0, 0, NULL, DATE '2026-11-15', 'FAIL', 'Fonduri insuficiente'
FROM dual;

-- #12 - Transferuri_Interne

-- 12.1 schimb valutar reusit RON -> EUR (Popescu Andrei)
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
SELECT
    Transferuri_Interne_id_SEQ.NEXTVAL,
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON'),
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'EUR'),
    500, 0.200000, 100, DATE '2026-11-08', 'SUCCESS', NULL
FROM dual;

-- 12.2 schimb valutar reusit EUR -> RON (Ionescu Maria)
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
SELECT
    Transferuri_Interne_id_SEQ.NEXTVAL,
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'EUR'),
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'RON'),
    50, 4.980000, 249, DATE '2026-11-14', 'SUCCESS', NULL
FROM dual;

-- 12.3 transfer intern esuat catre contul inactiv GBP (Ionescu Maria)
INSERT INTO Transferuri_Interne (
    id, cont_sursa_id, cont_destinatie_id, suma_trimisa, rata_conversie,
    suma_primita, data_tranzactie, status, motiv_esuare
)
SELECT
    Transferuri_Interne_id_SEQ.NEXTVAL,
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'RON'),
    (SELECT cc.id FROM Conturi_Curente cc, Clienti cl, Valute v
     WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
       AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'GBP'),
    200, 0.170000, 34, DATE '2026-11-19', 'FAIL', 'Cont destinatie inactiv'
FROM dual;
-- #5 - Rate_Conversie

INSERT INTO rate_conversie (rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    4.976500, DATE '2026-12-05',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

INSERT INTO rate_conversie (rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    4.652000, DATE '2026-12-06',
    (SELECT Id FROM Valute WHERE Cod = 'USD'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

INSERT INTO rate_conversie (rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    0.854000, DATE '2026-12-07',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'GBP')
);

INSERT INTO rate_conversie (rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    0.200900, DATE '2026-12-08',
    (SELECT Id FROM Valute WHERE Cod = 'RON'),
    (SELECT Id FROM Valute WHERE Cod = 'EUR')
);

-- #7 - Istoric_Plati_Abonamente

INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
SELECT
    cl.id,
    cc.id,
    (SELECT id FROM Abonamente WHERE denumire = 'Standard'),
    0.00,
    DATE '2026-11-01',
    'SUCCES',
    NULL
FROM Clienti cl, Conturi_Curente cc, Valute v
WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
  AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON';

INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
SELECT
    cl.id,
    cc.id,
    (SELECT id FROM Abonamente WHERE denumire = 'Metal'),
    54.99,
    DATE '2026-11-05',
    'SUCCES',
    NULL
FROM Clienti cl, Conturi_Curente cc, Valute v
WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
  AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'RON';

INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
SELECT
    cl.id,
    cc.id,
    (SELECT id FROM Abonamente WHERE denumire = 'Plus'),
    29.99,
    DATE '2026-12-02',
    'FAILED',
    'Fonduri insuficiente in contul RON'
FROM Clienti cl, Conturi_Curente cc, Valute v
WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
  AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'RON';

INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
SELECT
    cl.id,
    cc.id,
    (SELECT id FROM Abonamente WHERE denumire = 'Metal'),
    54.99,
    DATE '2026-12-08',
    'PENDING',
    NULL
FROM Clienti cl, Conturi_Curente cc, Valute v
WHERE cc.client_id = cl.id AND cc.valuta_id = v.Id
  AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON';

-- #18 - Istoric_Dobanzi

INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
SELECT
    ce.id,
    1000.00,
    0.000055,
    0.06,
    'SUCCES',
    DATE '2026-11-10'
FROM Conturi_Economii ce, Clienti cl, Valute v
WHERE ce.client_id = cl.id AND ce.valuta_id = v.Id
  AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON';

INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
SELECT
    ce.id,
    200.00,
    0.000027,
    0.01,
    'SUCCES',
    DATE '2026-12-01'
FROM Conturi_Economii ce, Clienti cl, Valute v
WHERE ce.client_id = cl.id AND ce.valuta_id = v.Id
  AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'EUR';

INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
SELECT
    ce.id,
    350.00,
    0.000089,
    0.03,
    'FAILED',
    DATE '2026-12-05'
FROM Conturi_Economii ce, Clienti cl, Valute v
WHERE ce.client_id = cl.id AND ce.valuta_id = v.Id
  AND cl.nume = 'Ionescu' AND cl.prenume = 'Maria' AND v.Cod = 'RON';

INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
SELECT
    ce.id,
    1000.06,
    0.000055,
    0.06,
    'PENDING',
    DATE '2026-12-08'
FROM Conturi_Economii ce, Clienti cl, Valute v
WHERE ce.client_id = cl.id AND ce.valuta_id = v.Id
  AND cl.nume = 'Popescu' AND cl.prenume = 'Andrei' AND v.Cod = 'RON';
  
  
-- Clienti
INSERT INTO Clienti (id,id_informatii,id_abonamente,nume,prenume,data_inregistrare)
VALUES (100001,NULL ,NULL ,'Popescu','Andrei', DATE '2025-11-02');
INSERT INTO Clienti (id,id_informatii,id_abonamente,nume,prenume,data_inregistrare)
VALUES (100002,NULL ,NULL ,'Ionescu','Maria', DATE '2026-03-01');
INSERT INTO Clienti (id,id_informatii,id_abonamente,nume,prenume,data_inregistrare)
VALUES (100003,NULL ,NULL ,'Vasilache','Elena', DATE '2025-12-12');
INSERT INTO Clienti (id,id_informatii,id_abonamente,nume,prenume,data_inregistrare)
VALUES (100004,NULL ,NULL ,'Tudorache','Ioana', DATE '2025-11-02');
INSERT INTO Clienti (id,id_informatii,id_abonamente,nume,prenume,data_inregistrare)
VALUES (100005,NULL ,NULL ,'Pop','Vasile', DATE '2025-11-02');
-- Recompense_referral_nm

INSERT INTO Recompense_Referral_NM (id_recompensa,id_abonament,id_campanie,suma)
VALUES (100000001,1,2201,500);
INSERT INTO Recompense_Referral_NM (id_recompensa,id_abonament,id_campanie,suma)
VALUES (100000002,2,2202,700);
