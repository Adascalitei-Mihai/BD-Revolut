-- #1 - Abonamente

INSERT INTO Abonamente (denumire, taxa_zilnica) VALUES ('Standard', 0);
INSERT INTO Abonamente (denumire, taxa_zilnica) VALUES ('Plus', 1);
INSERT INTO Abonamente (denumire, taxa_zilnica) VALUES ('Metal', 5);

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