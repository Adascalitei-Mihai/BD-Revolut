-- #11 - Plati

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
    p.data_tranzactie,
    p.status,
    p.motiv_esuare
FROM Plati p
ORDER BY p.data_tranzactie DESC;