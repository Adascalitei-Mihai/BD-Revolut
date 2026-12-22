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
