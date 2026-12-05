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

-- #19 - Portofele_Puncte
-- Cerinta: "Sistemul atribuie puncte de loialitate fiecarui client, salvate intr-un portofel unic."
-- Afiseaza soldul de puncte al fiecarui client, impreuna cu abonamentul acestuia.

SELECT
    cl.nume || ' ' || cl.prenume AS client,
    a.denumire                   AS abonament,
    pp.sold                      AS sold_puncte,
    pp.data_creare
FROM Clienti cl, Portofele_Puncte pp, Abonamente a
WHERE pp.client_id = cl.id
  AND cl.id_abonament = a.id (+)
ORDER BY pp.sold DESC;

-- #20 - Optiuni_Rascumparare
-- Cerinta: "... [punctele] pot fi folosite pentru diferite optiuni de rascumparare."
-- Afiseaza rascumpararile facute de clienti, cu optiunea aleasa, costul ei si data.

SELECT
    cl.nume || ' ' || cl.prenume AS client,
    o.denumire                   AS optiune,
    o.cost                       AS cost_puncte,
    tp.data_tranzactie
FROM Clienti cl, Portofele_Puncte pp, Tranzactii_Puncte tp, Optiuni_Rascumparare o
WHERE pp.client_id = cl.id
  AND tp.portofel_id = pp.id
  AND tp.optiune_rascumparare_id = o.id
  AND tp.tip_operatiune = 'RASCUMPARARE'
ORDER BY tp.data_tranzactie DESC;

-- #21 - Tranzactii_Puncte
-- Cerinta: "Punctele sunt acumulate la fiecare plata ... Tranzactiile cu puncte sunt legate
-- de o anumita plata reusita si pot fi folosite pentru diferite optiuni de rascumparare."
-- Afiseaza istoricul de puncte al clientilor, cu plata care a generat castigul
-- sau optiunea pe care s-au cheltuit punctele.

SELECT
    cl.nume || ' ' || cl.prenume AS client,
    tp.tip_operatiune,
    tp.suma                      AS puncte,
    tp.data_tranzactie,
    p.nume_destinatie            AS plata_referinta,
    o.denumire                   AS optiune
FROM Tranzactii_Puncte tp, Portofele_Puncte pp, Clienti cl, Plati p, Optiuni_Rascumparare o
WHERE tp.portofel_id = pp.id
  AND pp.client_id = cl.id
  AND tp.plata_referinta_id = p.id (+)
  AND tp.optiune_rascumparare_id = o.id (+)
ORDER BY tp.data_tranzactie DESC;