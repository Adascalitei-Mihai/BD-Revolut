-- #4 - Valute
-- Cerinta: "Avem cateva valute admise (RON, GBP, EUR, USD), dintre care cea principala este RON."
-- Afiseaza fiecare valuta si cate conturi curente are deschise.

SELECT v.Cod, v.Denumire, COUNT(cc.id) AS nr_conturi
FROM Valute v, Conturi_Curente cc
WHERE cc.valuta_id (+) = v.Id
GROUP BY v.Id, v.Cod, v.Denumire
ORDER BY v.Id;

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

-- #7 - Tipuri_Carduri
-- Cerinta: "Tipul de card limiteaza valoarea maxima a unei plati."
-- Afiseaza fiecare tip de card cu limita pe o plata, abonamentele care il permit (cu numarul maxim
-- de carduri) si cate carduri active / inactive exista din acel tip.

SELECT
    tc.denumire                                              AS tip_card,
    tc.limita_tranzactie                                     AS limita_plata_ron,
    NVL((SELECT LISTAGG(a.denumire || ' (max ' || pc.max_carduri_permise || ')', ', ')
                WITHIN GROUP (ORDER BY a.taxa_zilnica)
         FROM Posibilitati_Carduri_NM pc, Abonamente a
         WHERE pc.tip_card_id = tc.id
           AND pc.abonament_id = a.id), '-')                 AS permis_pentru,
    (SELECT COUNT(*) FROM Carduri c
     WHERE c.tip_card_id = tc.id AND c.status = 'ACTIVE')    AS carduri_active,
    (SELECT COUNT(*) FROM Carduri c
     WHERE c.tip_card_id = tc.id AND c.status = 'INACTIVE')  AS carduri_inactive
FROM Tipuri_Carduri tc
ORDER BY tc.limita_tranzactie DESC;

-- #8 - Posibilitati_Carduri_NM
-- Cerinta: "abonamentul asociat clientului limiteaza numarul si tipul lor
--           (ex: un utilizator Standard nu poate folosi un card Metal)."
-- Afiseaza, pentru fiecare abonament si fiecare tip de card, cate carduri sunt permise;
-- 'nepermis' inseamna ca perechea lipseste din Posibilitati_Carduri_NM.

SELECT
    a.denumire                                        AS abonament,
    tc.denumire                                       AS tip_card,
    NVL(TO_CHAR(pc.max_carduri_permise), 'nepermis')  AS max_carduri_permise
FROM Abonamente a
CROSS JOIN Tipuri_Carduri tc
LEFT JOIN Posibilitati_Carduri_NM pc
       ON pc.abonament_id = a.id
      AND pc.tip_card_id = tc.id
ORDER BY a.taxa_zilnica, tc.limita_tranzactie DESC;

-- #9 - Carduri (1)
-- Cerinta: "Cardurile sunt atasate conturilor, avand propriile date de identificare (numar, data expirarii,
--           CVC si PIN) si pot fi multiple"
-- Afiseaza cardurile fiecarui client, cu contul (IBAN, valuta), tipul si starea lor.
-- Numarul cardului e mascat, iar CVV-ul si PIN-ul nu sunt afisate.

SELECT
    cl.nume || ' ' || cl.prenume                      AS client,
    cc.iban,
    v.Cod                                             AS valuta,
    tc.denumire                                       AS tip_card,
    '**** **** **** ' || SUBSTR(c.numar_card, 13, 4)  AS numar_card,
    TO_CHAR(c.data_expirare, 'MM/YY')                 AS expira,
    TO_CHAR(c.data_emitere, 'DD.MM.YYYY')             AS emis_la,
    c.status,
    CASE
        WHEN c.status = 'INACTIVE' THEN 'dezactivat'
        WHEN cc.status = 'INACTIVE' THEN 'cont inactiv'
        WHEN c.data_expirare < TRUNC(SYSDATE) THEN 'expirat'
        ELSE 'utilizabil'
    END                                               AS stare
FROM Carduri c
JOIN Conturi_Curente cc ON cc.id = c.cont_id
JOIN Clienti cl ON cl.id = cc.client_id
JOIN Valute v ON v.Id = cc.valuta_id
JOIN Tipuri_Carduri tc ON tc.id = c.tip_card_id
ORDER BY client, c.data_emitere;

-- #9 - Carduri (2)
-- Cerinta: "abonamentul asociat clientului limiteaza numarul si tipul lor [...] In cazul in care abonamentul
--           este retrogradat, sunt dezactivate cardurile de tipuri devenite inaccesibile si ultimele carduri
--           create, pana se ajunge la limita permisa."
-- Afiseaza verificarea regulii pentru fiecare client si tip de card: numara cardurile utilizabile (active si neexpirate)
-- si le compara cu limita din Posibilitati_Carduri_NM pentru abonamentul curent al clientului.

SELECT
    cl.nume || ' ' || cl.prenume               AS client,
    NVL(a.denumire, '-')                       AS abonament,
    tc.denumire                                AS tip_card,
    COUNT(*)                                   AS carduri_utilizabile,
    NVL(TO_CHAR(pc.max_carduri_permise), '-')  AS limita,
    CASE
        WHEN cl.id_abonament IS NULL THEN 'fara abonament'
        WHEN pc.max_carduri_permise IS NULL THEN 'tip nepermis'
        WHEN COUNT(*) > pc.max_carduri_permise THEN 'limita depasita'
        ELSE 'OK'
    END                                        AS verificare
FROM Carduri c
JOIN Conturi_Curente cc ON cc.id = c.cont_id
JOIN Clienti cl ON cl.id = cc.client_id
JOIN Tipuri_Carduri tc ON tc.id = c.tip_card_id
LEFT JOIN Abonamente a ON a.id = cl.id_abonament
LEFT JOIN Posibilitati_Carduri_NM pc
       ON pc.abonament_id = cl.id_abonament
      AND pc.tip_card_id = c.tip_card_id
WHERE c.status = 'ACTIVE'
  AND c.data_expirare >= TRUNC(SYSDATE)
GROUP BY cl.id, cl.nume, cl.prenume, cl.id_abonament, a.denumire, tc.denumire, pc.max_carduri_permise
ORDER BY client, tip_card;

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
-- Cerinta: "Platile cu cardul pot fi efectuate in orice valuta admisa, aplicand logica de split-payment din contul principal in RON daca soldul contului in valuta platii este insuficient."
-- Afiseaza istoricul platilor cu cardul, clientul, contul debitat, valuta, impartirea sumei (valuta vs. RON), rata de conversie si statusul.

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

-- #12 - Transferuri_Interne
-- Cerinta: "Utilizatorii isi pot transfera fonduri intre propriile conturi curente in valute diferite, folosind rata de schimb valutar."
-- Afiseaza transferurile interne intre conturile curente (schimburi valutare / mutari intre conturi),
-- verificand ca ambele conturi apartin aceluiasi client.

SELECT
    cl_s.nume || ' ' || cl_s.prenume            AS client,
    cc_s.iban                                   AS iban_sursa,
    v_s.Cod                                     AS valuta_sursa,
    ti.suma_trimisa,
    NVL(TO_CHAR(ti.rata_conversie), '-')        AS rata_conversie,
    cc_d.iban                                   AS iban_destinatie,
    v_d.Cod                                     AS valuta_destinatie,
    ti.suma_primita,
    ti.status,
    NVL(ti.motiv_esuare, '-')                   AS motiv_esuare,
    TO_CHAR(ti.data_tranzactie, 'DD.MM.YYYY')   AS data_tranzactie,
    CASE
        WHEN cc_s.client_id = cc_d.client_id THEN 'DA'
        ELSE 'NU'
    END                                         AS acelasi_client
FROM Transferuri_Interne ti,
     Conturi_Curente cc_s,
     Conturi_Curente cc_d,
     Clienti cl_s,
     Valute v_s,
     Valute v_d
WHERE ti.cont_sursa_id = cc_s.id
  AND ti.cont_destinatie_id = cc_d.id
  AND cc_s.client_id = cl_s.id
  AND cc_s.valuta_id = v_s.Id
  AND cc_d.valuta_id = v_d.Id
ORDER BY ti.data_tranzactie DESC;

-- #13 - Transferuri_externe
-- Cerinta: "Plati intre clienti diferiti ai aplicatiei, aplica logica de split-payment."
-- Afiseaza fiecare transfer cu expeditorul, destinatarul, valuta contului sursa, impartirea sumei
-- intre contul in valuta si cel in RON, rata de conversie, statusul si motivul esecului (daca exista).

SELECT
    cl_s.nume || ' ' || cl_s.prenume            AS client_expeditor,
    cl_d.nume || ' ' || cl_d.prenume            AS client_destinatar,
    v.Cod                                       AS valuta_sursa,
    te.Suma_totala,
    te.Suma_debitata_valuta,
    te.Suma_debitata_RON,
    NVL(TO_CHAR(te.Rata_conversie), '-')        AS rata_conversie,
    cc_dest.iban                                AS iban_destinatie,
    TO_CHAR(te.Data_tranzactie, 'DD.MM.YYYY')   AS data_tranzactie,
    te.Status,
    NVL(te.Motiv_esuare, '-')                   AS motiv_esuare
FROM Transferuri_externe te,
     Conturi_Curente cc_val,
     Conturi_Curente cc_dest,
     Clienti cl_s,
     Clienti cl_d,
     Valute v
WHERE te.Client_sursa_valuta_id = cc_val.id
  AND te.Cont_destinatie_id = cc_dest.id
  AND cc_val.client_id = cl_s.id
  AND cc_dest.client_id = cl_d.id
  AND cc_val.valuta_id = v.Id
ORDER BY te.Data_tranzactie DESC;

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

-- #15 - Beneficii_Abonament_NM
-- Cerinta: "Fiecare tip de abonament ofera rate ale dobanzii si multiplicatori de puncte de loialitate diferiti in functie de valuta."
-- Afiseaza dobanda anuala si multiplicatorul de puncte pentru fiecare pereche abonament - valuta.

SELECT
    a.denumire                                         AS abonament,
    a.taxa_zilnica                                     AS taxa_zilnica_ron,
    v.Cod                                              AS valuta,
    TO_CHAR(b.rata_dobanda_anuala * 100, '0.00') || '%' AS dobanda_anuala,
    b.multiplicator_puncte || 'x'                      AS multiplicator_puncte
FROM Beneficii_Abonament_NM b, Abonamente a, Valute v
WHERE b.abonament_id = a.id
  AND b.valuta_id = v.Id
ORDER BY a.taxa_zilnica, v.Cod;

-- #16 - Conturi_Economii
-- Cerinta: "Orice client poate avea conturi de economii (maxim unul per valuta), care pot fi active sau dezactivate."
-- Afiseaza conturile de economii pe client si valuta, inclusiv conturile inactive.

SELECT c.id AS cont_id, c.client_id,
       cl.nume || ' ' || cl.prenume AS client,
       v.cod AS valuta,
       c.sold, c.status, c.data_deschidere
FROM Conturi_Economii c
JOIN Clienti cl ON cl.id = c.client_id
JOIN Valute v ON v.id = c.valuta_id;

-- #17 - Tranzactii_Economii
-- Cerinta: "orice client poate avea un cont de economii (maxim unul per valuta). Acesta este flexibil,
--           utilizatorul putand adauga sau retrage fonduri oricand [...] tranzactiile se fac doar intre
--           contul curent si cel de economii de acelasi tip, asociate aceluiasi client."
-- Afiseaza fiecare transfer intre contul curent si cel de economii, cu clientul, valuta si sensul banilor.

SELECT
    cl.nume || ' ' || cl.prenume                AS client,
    v.Cod                                       AS valuta,
    t.tip_operatiune                            AS operatiune,
    CASE t.tip_operatiune
        WHEN 'DEPUNERE' THEN 'curent -> economii'
        ELSE 'economii -> curent'
    END                                         AS sens,
    t.suma,
    t.status,
    NVL(t.motiv_esuare, '-')                    AS motiv_esuare,
    TO_CHAR(t.data_tranzactie, 'DD.MM.YYYY')    AS data,
    CASE
        WHEN cc.client_id = ce.client_id AND cc.valuta_id = ce.valuta_id THEN 'DA'
        ELSE 'NU'
    END                                         AS acelasi_client_si_valuta
FROM Tranzactii_Economii t, Conturi_Curente cc, Conturi_Economii ce, Clienti cl, Valute v
WHERE t.cont_curent_id = cc.id
  AND t.cont_economii_id = ce.id
  AND cc.client_id = cl.id
  AND cc.valuta_id = v.Id
ORDER BY t.data_tranzactie;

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

-- #19 - Portofele_Puncte (relatie 1:1 cu Clienti, pp.id = cl.id)
-- Cerinta: "Sistemul atribuie puncte de loialitate fiecarui client, salvate intr-un portofel unic."
-- Afiseaza soldul de puncte al fiecarui client, impreuna cu abonamentul acestuia.

SELECT
    cl.nume || ' ' || cl.prenume AS client,
    a.denumire                   AS abonament,
    pp.sold                      AS sold_puncte,
    pp.data_creare
FROM Clienti cl, Portofele_Puncte pp, Abonamente a
WHERE pp.id = cl.id
  AND cl.id_abonament = a.id (+)
ORDER BY pp.sold DESC;

-- #20 - Optiuni_Rascumparare (pp.id = cl.id)
-- Cerinta: "... [punctele] pot fi folosite pentru diferite optiuni de rascumparare."
-- Afiseaza rascumpararile facute de clienti, cu optiunea aleasa, costul ei si data.

SELECT
    cl.nume || ' ' || cl.prenume AS client,
    o.denumire                   AS optiune,
    o.cost                       AS cost_puncte,
    tp.data_tranzactie
FROM Clienti cl, Portofele_Puncte pp, Tranzactii_Puncte tp, Optiuni_Rascumparare o
WHERE pp.id = cl.id
  AND tp.portofel_id = pp.id
  AND tp.optiune_rascumparare_id = o.id
  AND tp.tip_operatiune = 'RASCUMPARARE'
ORDER BY tp.data_tranzactie DESC;

-- #21 - Tranzactii_Puncte (pp.id = cl.id)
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
  AND pp.id = cl.id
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

-- #24 - Invitatii_Referral
-- Cerinta: "campanii referral, care ofera bonusuri (depozite) daca un client nou, invitat de un utilizator
--           existent, reuseste sa efectueze un numar de plati de minim X RON pana la o anumita data.
--           Valoarea bonusului este data de tipul de abonament al utilizatorului care lanseaza invitatia."
-- Afiseaza fiecare invitatie cu cine invita, pe cine, campania, statusul si bonusul in functie de abonament.

SELECT
    ci.nume || ' ' || ci.prenume                                                AS invita,
    cn.nume || ' ' || cn.prenume                                                AS invitat,
    c.denumire                                                                  AS campanie,
    TO_CHAR(c.data_inceput, 'DD.MM.YYYY') || ' - ' || TO_CHAR(c.data_sfarsit, 'DD.MM.YYYY') AS perioada,
    c.min_tranzactii || ' plati de minim ' || c.min_suma_ron || ' RON'          AS conditie,
    TO_CHAR(i.data_invitatie, 'DD.MM.YYYY')                                     AS data_invitatie,
    i.status,
    NVL(a.denumire, '-')                                                        AS abonament_invitator,
    NVL(TO_CHAR((SELECT MAX(r.suma)
                 FROM Recompense_Referral_NM r
                 WHERE r.id_campanie = c.id
                   AND r.id_abonament = ci.id_abonament)), '-')                 AS bonus_ron
FROM Invitatii_Referral i, Clienti ci, Clienti cn, Campanii_Referral c, Abonamente a
WHERE i.client_invita_id = ci.id
  AND i.client_nou_id = cn.id
  AND i.campanie_id = c.id
  AND ci.id_abonament = a.id (+)
ORDER BY i.data_invitatie;

-- #25 - Istoric_Referral
-- Cerinta: "La indeplinirea conditiilor campaniei referral, sistemul acorda automat bonusul printr-un depozit in contul RON al utilizatorului care a trimis invitatia."
-- Afiseaza bonusurile de referral acordate, depozitul asociat, campania si clientii implicati.

SELECT
    ir.id                                      AS id_istoric,
    cl_dest.nume || ' ' || cl_dest.prenume     AS beneficiar_bonus,
    NVL(cl_nou.nume || ' ' || cl_nou.prenume, '-') AS client_invitat,
    NVL(c.denumire, '-')                       AS campanie,
    ir.suma                                    AS suma_bonus_ron,
    d.nume_sursa                               AS sursa_depozit,
    d.status                                   AS status_depozit,
    TO_CHAR(ir.data_tranzactie, 'DD.MM.YYYY')  AS data_acordare
FROM Istoric_Referral ir,
     Depozite d,
     Conturi_Curente cc,
     Clienti cl_dest,
     Invitatii_Referral inv,
     Clienti cl_nou,
     Campanii_Referral c
WHERE ir.depozit_referinta_id = d.id
  AND d.cont_id = cc.id
  AND cc.client_id = cl_dest.id
  AND ir.invitatie_id = inv.id (+)
  AND inv.client_nou_id = cl_nou.id (+)
  AND inv.campanie_id = c.id (+)
ORDER BY ir.data_tranzactie DESC;