-- #5 - Rate_Conversie
-- Cerinta: "Conversia valutara intre conturi foloseste ratele de schimb actualizate zilnic pentru perechile de valute admise."
-- Afiseaza istoricul ratelor de schimb valutar cu codul si denumirea valutelor sursa si destinatie.

SELECT
    vs.Cod                                      AS cod_sursa,
    vs.Denumire                                 AS valuta_sursa,
    vd.Cod                                      AS cod_destinatie,
    vd.Denumire                                 AS valuta_destinatie,
    rc.rata_schimb,
    TO_CHAR(rc.data_actualizare, 'DD.MM.YYYY')  AS data_actualizare
FROM rate_conversie rc, Valute vs, Valute vd
WHERE rc.valuta_sursa_id = vs.Id
  AND rc.valuta_destinatie_id = vd.Id
ORDER BY rc.data_actualizare DESC;

-- #6 - Conturi_Curente
-- Cerinta: "Fiecare client poate detine mai multe conturi curente in diferite valute admise (maxim un cont per valuta), care pot fi active sau dezactivate."
-- Afiseaza conturile curente pe client si valuta, inclusiv conturile inactive.

SELECT c.id AS cont_id, c.client_id,
       cl.nume || ' ' || cl.prenume AS client,
       v.cod AS valuta, c.iban,
       c.sold, c.status, c.data_deschidere
FROM Conturi_Curente c
JOIN Clienti cl ON cl.id = c.client_id
JOIN Valute v ON v.id = c.valuta_id;

-- #14 - Istoric_Plati_Abonamente
-- Cerinta: "Utilizatorii pot alege intre diferite planuri de abonament (Standard, Plus, Metal), taxate periodic din contul principal in RON."
-- Afiseaza istoricul platilor de abonamente pe fiecare client, cu tipul abonamentului, IBAN-ul contului RON debitat, suma si statusul.

SELECT
    cl.nume || ' ' || cl.prenume                AS client,
    a.denumire                                  AS abonament,
    cc.iban                                     AS cont_ron_debitat,
    ipa.suma,
    TO_CHAR(ipa.data_tranzactiei, 'DD.MM.YYYY') AS data_tranzactiei,
    ipa.status,
    NVL(ipa.motiv_esuare, '-')                  AS motiv_esuare
FROM istoric_plati_abonamente ipa, Clienti cl, Abonamente a, Conturi_Curente cc
WHERE ipa.client_id = cl.id
  AND ipa.abonament_id = a.id
  AND ipa.cont_RON_id = cc.id
ORDER BY ipa.data_tranzactiei DESC;

-- #18 - Istoric_Dobanzi
-- Cerinta: "Conturile de economii genereaza dobanda zilnica calculata in functie de soldul initial si rata dobanzii asociate."
-- Afiseaza dobanzile zilnice generate pe conturile de economii ale clientilor, impreuna cu moneda contului si soldul initial.

SELECT
    cl.nume || ' ' || cl.prenume                AS client,
    v.Cod                                       AS valuta,
    idb.sold_initial,
    idb.rata_dobanda_zilnica,
    idb.suma_generata,
    idb.status,
    TO_CHAR(idb.data_acordare, 'DD.MM.YYYY')    AS data_acordare
FROM istoric_dobanzi idb, Conturi_Economii ce, Clienti cl, Valute v
WHERE idb.cont_economii_id = ce.id
  AND ce.client_id = cl.id
  AND ce.valuta_id = v.Id
ORDER BY idb.data_acordare DESC;