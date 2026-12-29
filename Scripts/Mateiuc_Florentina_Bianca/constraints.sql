-- ============================================================
-- #5 - rate_conversie
-- ============================================================

-- 5.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.ISTORIC_DOBANZI_PKV1) violated
--Încercăm să inserăm un rând folosind un ID care există deja în tabelă (cel mai mic ID existent). Cheia primară obligă ca fiecare înregistrare să aibă un ID unic.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    (SELECT MIN(id) FROM rate_conversie),
    4.980000, DATE '2026-12-01',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.2.1 NN (rata_schimb nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."RATE_CONVERSIE"."RATA_SCHIMB")
--Coloana rata_schimb este setată ca obligatorie (NOT NULL), deci nu putem salva o rată de conversie fără a specifica cursul valutar.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999901, NULL, DATE '2026-12-01',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.2.2 NN (data_actualizare nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."RATE_CONVERSIE"."DATA_ACTUALIZARE")
--Coloana data_actualizare este obligatorie (NOT NULL). Orice curs valutar trebuie să aibă o dată la care este valabil.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999902, 4.980000, NULL,
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.2.3 NN (valuta_sursa_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."RATE_CONVERSIE"."VALUTA_SURSA_ID")
--Coloana valuta_sursa_id este obligatorie (NOT NULL). Nu putem defini o conversie fără să știm din ce monedă pornim.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999903, 4.980000, DATE '2026-12-01',
    NULL,
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.2.4 NN (valuta_destinatie_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."RATE_CONVERSIE"."VALUTA_DESTINATIE_ID")
--Coloana valuta_destinatie_id este obligatorie (NOT NULL). Nu putem defini o conversie fără să știm în ce monedă transformăm suma.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999904, 4.980000, DATE '2026-12-01',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    NULL
);

-- 5.3 CK (rata_schimb = 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.RATE_C_RATA_SCHIMB_CK) violated
--Tabela are o regulă care impune ca rata de schimb să fie strict mai mare decât 0 (rata_schimb > 0). Valoarea 0 este respinsă deoarece este invalidă financiar.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999905, 0, DATE '2026-12-01',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.4.1 CK date la INSERT (data_actualizare in viitor, trigger trg_rate_conversie_briu)
-- Eroare: ORA-20001: Data invalida: data_actualizare nu poate fi mai mare decat data curenta.
--La inserare (INSERT), trigger-ul trg_rate_conversie_briu verifică data și respinge operațiunea deoarece s-a pus SYSDATE + 1 (ziua de mâine), iar un curs valutar nu poate fi înregistrat în avans.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999909, 4.980000, SYSDATE + 1,
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.4.2 CK date la UPDATE (mutarea unei rate existente in viitor, trigger trg_rate_conversie_briu)
-- Eroare: ORA-20001: Data invalida: data_actualizare nu poate fi mai mare decat data curenta.
--Același trigger (trg_rate_conversie_briu) se declanșează și la actualizare (UPDATE), blocând modificarea unui curs existent cu o dată de peste 30 de zile (SYSDATE + 30).
UPDATE rate_conversie
SET data_actualizare = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM rate_conversie);

-- 5.5.1 FK la INSERT (valuta_sursa_id inexistenta)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.VALUTE_RATE_CONVERSIE_SURSA_FK) violated - parent key not found
--Încercăm să inserăm ID-ul 999 ca valută sursă, dar în tabela părinte Valute nu există nicio monedă cu ID-ul 999.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999907, 4.980000, DATE '2026-12-01',
    999,
    (SELECT Id FROM Valute WHERE Cod = 'RON')
);

-- 5.5.2 FK la INSERT (valuta_destinatie_id inexistenta)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.VALUTE_RATE_C_DEST_FK) violated - parent key not found
--Încercăm să inserăm ID-ul 999 ca valută destinație, dar în tabela părinte Valute nu există nicio monedă cu ID-ul 999.
INSERT INTO rate_conversie (id, rata_schimb, data_actualizare, valuta_sursa_id, valuta_destinatie_id)
VALUES (
    999908, 4.980000, DATE '2026-12-01',
    (SELECT Id FROM Valute WHERE Cod = 'EUR'),
    999
);

-- 5.5.3 FK la DELETE (valuta EUR referita in rate_conversie)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.VALUTE_RATE_CONVERSIE_SURSA_FK) violated - child record found
--Baza de date nu permite ștergerea monedei 'EUR' din tabela Valute deoarece există deja înregistrări în tabela rate_conversie care folosesc această monedă.
DELETE FROM Valute
WHERE Cod = 'EUR';


-- ============================================================
-- #14 - istoric_plati_abonamente
-- ============================================================

-- 14.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.ISTORIC_PLATI_ABONAMENTE_PK) violated
--Încercăm să inserăm o plată folosind un ID care există deja în tabela istoric_plati_abonamente (cel mai mic ID existent). ID-ul trebuie să fie unic.
INSERT INTO istoric_plati_abonamente (id, client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (
    (SELECT MIN(id) FROM istoric_plati_abonamente),
    (SELECT MIN(id) FROM Clienti),
    (SELECT MIN(id) FROM Conturi_Curente),
    (SELECT MIN(id) FROM Abonamente),
    10, DATE '2026-12-01', 'SUCCES', NULL
);

-- 14.2.1 NN (client_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_PLATI_ABONAMENTE"."CLIENT_ID")
--Coloana client_id este obligatorie (NOT NULL). Orice plată de abonament trebuie să fie asociată unui client.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (NULL, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), 10, DATE '2026-12-01', 'SUCCES', NULL);

-- 14.2.2 NN (cont_RON_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_PLATI_ABONAMENTE"."CONT_RON_ID")
--Coloana cont_RON_id este obligatorie (NOT NULL). Trebuie specificat contul din care s-a efectuat plata abonamentului.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), NULL, (SELECT MIN(id) FROM Abonamente), 10, DATE '2026-12-01', 'SUCCES', NULL);

-- 14.2.3 NN (abonament_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_PLATI_ABONAMENTE"."ABONAMENT_ID")
--Coloana abonament_id este obligatorie (NOT NULL). Trebuie precizat tipul de abonament pentru care s-a făcut plata.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), NULL, 10, DATE '2026-12-01', 'SUCCES', NULL);

-- 14.2.4 NN (suma nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_PLATI_ABONAMENTE"."SUMA")
--Coloana suma este obligatorie (NOT NULL). Nu se poate înregistra o plată fără valoarea sumei achitate.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), NULL, DATE '2026-12-01', 'SUCCES', NULL);

-- 14.2.5 NN (data_tranzactiei nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_PLATI_ABONAMENTE"."DATA_TRANZACTIEI")
--Coloana data_tranzactiei este obligatorie (NOT NULL). Trebuie înregistrat momentul în care a avut loc tranzacția.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), 10, NULL, 'SUCCES', NULL);

-- 14.2.6 NN (status nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_PLATI_ABONAMENTE"."STATUS")
--Coloana status este obligatorie (NOT NULL), fiind necesară pentru a ști dacă plata a reușit sau a eșuat.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), 10, DATE '2026-12-01', NULL, NULL);

-- 14.3.1 CK (suma <= 0)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.IST_PLATI_ABON_SUMA_CK) violated
--Regula impune ca suma plătită pentru abonament să fie strict pozitivă (suma > 0). Valoarea negativă (-10) este invalidă și respinsă.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), -10, DATE '2026-12-01', 'SUCCES', NULL);

-- 14.3.2 CK (status invalid)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.SYS_C0013864) violated
--Coloana status acceptă doar valorile predefinite în constrângere (ex: 'SUCCES', 'ESUAT'). Valoarea 'ANULATA' nu este permisă.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), 10, DATE '2026-12-01', 'ANULATA', NULL);

-- 14.4.1 CK date la INSERT (data_tranzactiei in viitor, trigger trg_ist_plati_abon_briu)
-- Eroare: ORA-20001: Data invalida: data_tranzactiei nu poate fi mai mare decat data curenta.
--La inserare (INSERT), trigger-ul trg_ist_plati_abon_briu verifică data tranzacției și respinge operațiunea deoarece SYSDATE + 1 este în viitor (mâine).
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), 10, SYSDATE + 1, 'SUCCES', NULL);

-- 14.4.2 CK date la UPDATE (data_tranzactiei in viitor, trigger trg_ist_plati_abon_briu)
-- Eroare: ORA-20001: Data invalida: data_tranzactiei nu poate fi mai mare decat data curenta.
--Același trigger (trg_ist_plati_abon_briu) intervine la actualizare (UPDATE) și interzice setarea datei tranzacției peste 30 de zile (SYSDATE + 30).
UPDATE istoric_plati_abonamente
SET data_tranzactiei = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM istoric_plati_abonamente);

-- 14.5.1 FK la INSERT (client_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CLIENTI_ISTORIC_P_A_FK) violated - parent key not found
--Încercăm să inserăm o plată pentru clientul cu ID-ul 99999999, dar acest client nu există în tabela părinte Clienti.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES (99999999, (SELECT MIN(id) FROM Conturi_Curente), (SELECT MIN(id) FROM Abonamente), 10, DATE '2026-12-01', 'SUCCES', NULL);

-- 14.5.2 FK la INSERT (cont_RON_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CONTURI_CURENTE_I_P_A_FK) violated - parent key not found
--Încercăm să debităm contul curent cu ID-ul 999999999, dar acest ID nu există în tabela părinte Conturi_Curente.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), 999999999, (SELECT MIN(id) FROM Abonamente), 10, DATE '2026-12-01', 'SUCCES', NULL);

-- 14.5.3 FK la INSERT (abonament_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.ABONAMENTE_ISTORIC_PA_FK) violated - parent key not found
--Încercăm să înregistrăm plata pentru abonamentul cu ID-ul 999, dar acest tip de abonament nu există în tabela părinte Abonamente.
INSERT INTO istoric_plati_abonamente (client_id, cont_RON_id, abonament_id, suma, data_tranzactiei, status, motiv_esuare)
VALUES ((SELECT MIN(id) FROM Clienti), (SELECT MIN(id) FROM Conturi_Curente), 999, 10, DATE '2026-12-01', 'SUCCES', NULL);

-- 14.5.4 FK la DELETE (abonament Metal referit)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.ABONAMENTE_RECOMPENSE_FK) violated - child record found
--Baza de date blochează ștergerea abonamentului 'Metal' din tabela Abonamente deoarece există înregistrări care depind de el (în acest caz, recompense asociate acestui abonament, conform numelui constrângerii ABONAMENTE_RECOMPENSE_FK).
DELETE FROM Abonamente
WHERE denumire = 'Metal';

-- ============================================================
-- #18 - istoric_dobanzi
-- ============================================================

-- 18.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.ISTORIC_DOBANZI_PK) violated
--Încercăm să inserăm un rând folosind un ID care există deja în tabelă (cel mai mic ID existent). Cheia primară impune ca fiecare înregistrare de dobândă să aibă un ID unic.
INSERT INTO istoric_dobanzi (id, cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (
    (SELECT MIN(id) FROM istoric_dobanzi),
    (SELECT MIN(id) FROM Conturi_Economii),
    1000, 0.000050, 0.05, 'SUCCES', DATE '2026-12-01'
);

-- 18.2.1 NN (cont_economii_id nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_DOBANZI"."CONT_ECONOMII_ID")
--Coloana cont_economii_id este obligatorie (NOT NULL). Nu putem înregistra o dobândă fără a specifica pentru ce cont de economii a fost calculată.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (NULL, 1000, 0.000050, 0.05, 'SUCCES', DATE '2026-12-01');

-- 18.2.2 NN (sold_initial nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_DOBANZI"."SOLD_INITIAL")
--Coloana sold_initial este obligatorie (NOT NULL), deoarece calculul dobânzii depinde de suma existentă inițial în cont.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), NULL, 0.000050, 0.05, 'SUCCES', DATE '2026-12-01');

-- 18.2.3 NN (rata_dobanda_zilnica nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_DOBANZI"."RATA_DOBANDA_ZILNICA")
--Coloana rata_dobanda_zilnica este obligatorie (NOT NULL). Trebuie precizat procentul zilnic aplicat la calcul.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, NULL, 0.05, 'SUCCES', DATE '2026-12-01');

-- 18.2.4 NN (suma_generata nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_DOBANZI"."SUMA_GENERATA")
--Coloana suma_generata este obligatorie (NOT NULL). Trebuie înregistrată suma efectivă de bani rezultată din dobândă.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, 0.000050, NULL, 'SUCCES', DATE '2026-12-01');

-- 18.2.5 NN (status nul)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_DOBANZI"."STATUS")
--Coloana status este obligatorie (NOT NULL). Sistemul trebuie să știe starea operațiunii (ex: 'SUCCES', 'ESUAT').
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, 0.000050, 0.05, NULL, DATE '2026-12-01');

-- 18.2.6 NN (data_acordare nula)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ISTORIC_DOBANZI"."DATA_ACORDARE")
--Coloana data_acordare este obligatorie (NOT NULL). Orice dobândă acordată trebuie să aibă o dată calendaristică.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, 0.000050, 0.05, 'SUCCES', NULL);

-- 18.3.1 CK (sold_initial negativ)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.IST_DOBANZI_SOLD_INIT_CK) violated
--Există o regulă care impune ca soldul inițial să fie pozitiv sau zero (sold_initial >= 0). Valoarea -500 este respinsă.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), -500, 0.000050, 0.05, 'SUCCES', DATE '2026-12-01');

-- 18.3.2 CK (rata_dobanda_zilnica negativa)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.IST_DOBANZI_RATA_DOB_ZIL) violated
-- Rata dobânzii nu poate fi negativă (-0.000050). Constrângerea impune o valoare >= 0 (sau > 0).
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, -0.000050, 0.05, 'SUCCES', DATE '2026-12-01');

-- 18.3.3 CK (suma_generata negativa)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.IST_DOBANZI_SUM_GEN_CK) violated
--Suma generată din dobândă nu poate fi negativă (-0.05). Regula impune ca suma să fie >= 0.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, 0.000050, -0.05, 'SUCCES', DATE '2026-12-01');

-- 18.3.4 CK (status invalid)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.SYS_C0013854) violated
--Coloana status acceptă doar o listă fixă de valori permise (de ex. 'SUCCES', 'ESUAT', 'IN_ASTEPTARE'). Valoarea 'ANULATA' nu se află printre opțiunile valide.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, 0.000050, 0.05, 'ANULATA', DATE '2026-12-01');

-- 18.4.1 CK date la INSERT (data_acordare in viitor, trigger trg_istoric_dobanzi_briu)
-- Eroare: ORA-20001: Data invalida: data_acordare nu poate fi mai mare decat data curenta.
--La inserare (INSERT), trigger-ul trg_istoric_dobanzi_briu verifică data și blochează operațiunea deoarece SYSDATE + 1 reprezintă ziua de mâine, iar o dobândă nu poate fi acordată în avans.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES ((SELECT MIN(id) FROM Conturi_Economii), 1000, 0.000050, 0.05, 'SUCCES', SYSDATE + 1);

-- 18.4.2 CK date la UPDATE (mutarea unei dobanzi existente in viitor, trigger trg_istoric_dobanzi_briu)
-- Eroare: ORA-20001: Data invalida: data_acordare nu poate fi mai mare decat data curenta.
--Același trigger (trg_istoric_dobanzi_briu) se declanșează la actualizare (UPDATE) și respinge mutarea datei de acordare peste 30 de zile (SYSDATE + 30).
UPDATE istoric_dobanzi
SET data_acordare = SYSDATE + 30
WHERE id = (SELECT MIN(id) FROM istoric_dobanzi);

-- 18.5.1 FK la INSERT (cont_economii_id inexistent)
-- Eroare: ORA-02291: integrity constraint (REVOLUT_USER.CONTURI_ECONOMII_I_D_FK) violated - parent key not found
--Încercăm să asociem dobânda cu contul de economii având ID-ul 999999999, dar acest ID nu există în tabela părinte Conturi_Economii.
INSERT INTO istoric_dobanzi (cont_economii_id, sold_initial, rata_dobanda_zilnica, suma_generata, status, data_acordare)
VALUES (999999999, 1000, 0.000050, 0.05, 'SUCCES', DATE '2026-12-01');

-- 18.5.2 FK la DELETE (cont de economii referit in istoric_dobanzi)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.CONTURI_ECONOMII_I_D_FK) violated - child record found
--Baza de date blochează ștergerea contului din tabela Conturi_Economii deoarece există deja înregistrări în istoric_dobanzi care aparțin acestui cont.
DELETE FROM Conturi_Economii
WHERE id = (SELECT MIN(cont_economii_id) FROM istoric_dobanzi);