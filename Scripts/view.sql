-- #10 - Depozite
-- Cerinta: "Depozitele sunt fictive, din surse externe, in contul curent activ asociat clientului,
--           identificat prin valuta aleasa pentru transfer."
-- Afiseaza fiecare depozit cu clientul si contul (IBAN, valuta) in care a intrat, inclusiv cele esuate.

SELECT
    cl.nume || ' ' || cl.prenume              AS client,
    cc.iban,
    v.Cod                                     AS valuta,
    d.suma,
    d.nume_sursa                              AS sursa,
    TO_CHAR(d.data_tranzactie, 'DD.MM.YYYY')  AS data,
    d.status,
    NVL(d.motiv_esuare, '-')                  AS motiv_esuare
FROM Depozite d, Conturi_Curente cc, Clienti cl, Valute v
WHERE d.cont_id = cc.id
  AND cc.client_id = cl.id
  AND cc.valuta_id = v.Id
ORDER BY d.data_tranzactie;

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

-- #22 - Campanii_Referral (1)
-- Cerinta: "campanii referral, care ofera bonusuri daca un client nou, invitat de un utilizator existent,
--           reuseste sa efectueze un numar de plati de minim X RON pana la o anumita data."
-- Afiseaza fiecare campanie cu perioada, conditia de indeplinit si cate invitatii are (si cate s-au completat).

SELECT
    c.denumire,
    TO_CHAR(c.data_inceput, 'DD.MM.YYYY') || ' - ' || TO_CHAR(c.data_sfarsit, 'DD.MM.YYYY') AS perioada,
    c.min_tranzactii || ' plati de minim ' || c.min_suma_ron || ' RON'                      AS conditie,
    c.status,
    COUNT(i.id)                                                                             AS nr_invitatii,
    SUM(CASE WHEN i.status = 'COMPLETED' THEN 1 ELSE 0 END)                                 AS invitatii_completate
FROM Campanii_Referral c, Invitatii_Referral i
WHERE i.campanie_id (+) = c.id
GROUP BY c.id, c.denumire, c.data_inceput, c.data_sfarsit, c.min_tranzactii, c.min_suma_ron, c.status
ORDER BY c.data_inceput;

-- #22 - Campanii_Referral (2)
-- Cerinta: "Valoarea bonusului este data de tipul de abonament al utilizatorului care lanseaza invitatia."
-- Afiseaza, pentru fiecare campanie, bonusul primit de cel care invita, in functie de abonamentul lui.

SELECT
    c.denumire,
    TO_CHAR(c.data_inceput, 'MM.YYYY')  AS luna,
    a.denumire                          AS abonament,
    r.suma                              AS bonus_ron
FROM Campanii_Referral c, Recompense_Referral_NM r, Abonamente a
WHERE r.id_campanie = c.id
  AND r.id_abonament = a.id
ORDER BY c.data_inceput, r.suma;
