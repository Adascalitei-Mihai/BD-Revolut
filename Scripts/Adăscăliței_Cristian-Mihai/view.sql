-- #1 - Abonamente

-- Cerinta: "Stochează nivelurile de cont disponibile în aplicație (Standard, Plus, Metal) și costul zilnic al acestora."
-- Afiseaza numarul de clienti si procentajul de utilizare pentru fiecare tip de abonament.

SELECT
    a.denumire AS abonament,
    a.taxa_zilnica,
    (
        SELECT COUNT(*)
        FROM Clienti cl
        WHERE cl.id_abonament = a.id
    ) AS nr_clienti,
    ROUND(
        (
            SELECT COUNT(*)
            FROM Clienti cl
            WHERE cl.id_abonament = a.id
        ) * 100 / NULLIF((SELECT COUNT(*) FROM Clienti), 0),
        2
    ) AS procent_clienti
FROM Abonamente a
ORDER BY a.taxa_zilnica ASC;

-- #11 - Plati

-- Cerinta: "Sunt pur fictive și implică un card, aplică logica de *split-payment*."
-- Afiseaza istoricul platilor cu cardul, clientul, contul debitat, valuta, impartirea sumei (valuta vs. RON), rata de conversie si status-ul.

SELECT
    (
        SELECT cl.nume || ' ' || cl.prenume
        FROM Clienti cl, Conturi_Curente cc, Carduri c
        WHERE c.id = p.card_id
          AND cc.id = c.cont_id
          AND cl.id = cc.client_id
    ) AS client,
    (
        SELECT cc.id
        FROM Conturi_Curente cc, Carduri c
        WHERE c.id = p.card_id
          AND cc.id = c.cont_id
    ) AS cont,
    (
        SELECT c.numar_card
        FROM Carduri c
        WHERE c.id = p.card_id
    ) AS numar_card,
    p.nume_destinatie,
    (
        SELECT v.cod
        FROM Valute v
        WHERE v.id = p.valuta_id
    ) AS valuta,
    p.suma_totala,
    p.suma_valuta,
    p.suma_split_RON,
    p.rata_conversie,
    p.data,
    p.status,
    p.motiv_esuare
FROM Plati p
ORDER BY p.data DESC;