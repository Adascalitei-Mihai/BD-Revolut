# Revolut
### Baze de date - proiect

---

## Componența echipei

| **Nume**                       | **Grupă** | **Email**                                    |                                                                    Task-uri                                                                     |
|:-------------------------------|:---------:|:---------------------------------------------|:-----------------------------------------------------------------------------------------------------------------------------------------------:|
| **Adăscăliței Cristian-Mihai** |   1307A   | cristian-mihai.adascalitei@student.tuiasi.ro |[Abonamente](#1-Abonamente) + [Plati](#11-Plati) & Design|
| **Brumă Cristian**             |   1306B   | cristian.bruma3@student.tuiasi.ro            |[Tipuri carduri](#7-tipuri_carduri) + [Posibilitati carduri](#8-posibilitati_carduri_nm) + [Carduri](#9-carduri)|
| **Enache Teodora-Iasmina**     |   1309B   | teodora-iasmina.enache@student.tuiasi.ro     |[Conturi curente](#6-Conturi_Curente) + [Conturi de economii](#16-Conturi_Economii)|
| **Ferariu Ioan-Andrei**        |   1306A   | ioan-andrei.ferariu@student.tuiasi.ro        |[Clienti](#2-clienti) + [Clienti Informatii](#3-clienti_informatii) + [Recompense_referral](#23-recompense_referral_nm)|
| **Marinkaș Ioana-Alexandra**   |   1307A   | ioana-alexandra.marinkas@student.tuiasi.ro   |[Transferuri Externe](#13-transferuri_externe) + [Valute](#4-valute)|
| **Mateiuc Florentina-Bianca**  |   1306A   | florentina-bianca.mateiuc@student.tuiasi.ro  |[Istoric dobanzi](#18-istoric_dobanzi) + [Istoric plati abonamente](#14-istoric_plati_abonamente) + [Rate conversie](#5-rate_conversie)|
| **Mihalache Costin-Daniel**    |   1309B   | costin-daniel.mihalache@student.tuiasi.ro    |[Portofele puncte](#19-Portofele_Puncte) + [Optiuni răscumpărare](#20-Optiuni_Rascumparare) + [Tranzacții puncte](#21-Tranzactii_Puncte)|
| **Pâslaru Luiza-Maria**        |   1309B   | luiza-maria.paslaru@student.tuiasi.ro        |[Invitatii referral](#24-Invitatii_Referral) + [Tranzactii economii](#17-Tranzactii_Economii)|                                             
| **Pâslaru Robert-Mihai**       |   1309B   | robert-mihai.paslaru@student.tuiasi.ro       |[Campanii referral](#22-campanii_referral) + [Depozite](#10-depozite)|
| **Sava Teofan**                |   1307A   | teofan.sava@student.tuiasi.ro                |[Transferuri interne](#12-transferuri_interne) + [Beneficii abonamente](#15-beneficii_abonamente_nm) + [Istoric referral](#25-Istoric_Referral)|

---

# Tema proiectului

Scopul proiectului este să simulăm sistemul bancar Revolut, împreună cu multiple alte facilități. Clienții noștri se pot înregistra după ce datele personale le sunt validate și își pot alege oricând tipul de abonament (Standard, Plus, Metal). Aceste abonamente dictează multiple beneficii sau limitări, fiind modalitatea de clasificare a utilizatorilor.

Avem câteva valute admise (RON, GBP, EUR, USD), dintre care cea principală este RON, contul în această monedă fiind deschis automat. Ratele de conversie se modifică zilnic, deci vom monitoriza constant aceste modificări. Pe lângă contul în RON, pot fi deschise conturi curente și în alte valute, care însă sunt unice pentru fiecare client (maxim un cont curent per valută) și pot fi închise din motive justificate. Cardurile sunt atașate conturilor, având propriile date de identificare (număr, data expirării, CVC și PIN) și pot fi multiple, dar abonamentul asociat clientului limitează numărul și tipul lor (ex: un utilizator Standard nu poate folosi un card Metal). 

Plata abonamentelor este în RON, efectuată zilnic, fiind salvată într-un istoric. În cazul eșuării plății, clientul redevine automat unul Standard. Depozitele sunt fictive, din surse externe, în contul curent activ asociat clientului, identificat prin valuta aleasă pentru transfer. Plățile folosesc carduri active asociate conturilor curente. În cazul în care plata se face într-o altă valută decât RON și fondurile din acel cont sunt insuficiente, vom folosi compensarea split-payment: se utilizează întregul sold disponibil din contul în valuta respectivă, iar diferența este convertită și dedusă din contul principal în RON. Utilizatorii își pot transfera fonduri între propriile conturi curente, folosind ratele de conversie zilnică. Transferurile către alți clienți (peer-to-peer) folosesc aceeași logică de split-payment ca în cazul plăților. Deoarece orice formă de tranzacție implică posibilitatea unei eșuări, reținem statusul acesteia și, eventual, motivul eșuării.

Analog contului curent, orice client poate avea un cont de economii (maxim unul per valută). Acesta este flexibil, utilizatorul putând adăuga sau retrage fonduri oricând, iar dobânzile sunt calculate zilnic și reținute într-un istoric. Ratele de dobândă sunt stabilite în funcție de abonament și valută, iar tranzacțiile se fac doar între contul curent și cel de economii de același tip, asociate aceluiași client.

Sistemul atribuie puncte de loialitate fiecărui client, salvate într-un portofel unic. Punctele sunt acumulate la fiecare plată, rata de conversie fiind dictată de valută și abonament. Tranzacțiile cu puncte sunt legate de o anumită plată reușită și pot fi folosite pentru diferite opțiuni de răscumpărare.

Introducem și conceptul de campanii referral, care oferă bonusuri (depozite) dacă un client nou, invitat de un utilizator existent, reușește să efectueze un număr de plăți de minim X RON până la o anumită dată. Valoarea bonusului este dată de tipul de abonament al utilizatorului care lansează invitația. Logica este separată între campanii, invitații și recompense (acestea din urmă fiind legate direct de un anumit depozit efectuat).

---

## Descrierea tehnică

---

### 1. Abonamente

> Stochează nivelurile de cont disponibile în aplicație (Standard, Plus, Metal) și costul zilnic al acestora.

| **Câmp**     |   **Tip Date** | **Constrângeri**                   | **Notă / Motivație**          |
|:-------------|---------------:|:-------------------------------------------------------------------|:------------------------------|
| id           |     NUMERIC(3) | PRIMARY KEY, AUTO_INCREMENT(start: 100, pas: 1) |                               | 
| denumire     |    VARCHAR(20) | NOT NULL, UNIQUE, CHECK| sunt admise doar `Standard`, `Plus` sau `Metal` | 
| taxa_zilnica | NUMERIC(10, 2) | NOT NULL| nu putem avea o taxă negativă |

> Vom avea doar 3 inserări unice, specifice fiecărui tip și afișăm procentul de clienți care folosesc un anumit tip.

### 2. Clienti

> Reține numele clienților și care este abonamentul lor actual.

| **Câmp**          |            **Tip Date** | **Constrângeri** | **Notă / Motivație**                 |
|:------------------|--------------------------:|:-----------------|:-------------------------------------|
| id                |              NUMERIC(8) | PRIMARY KEY      | 7*10<sup>7</sup> utilizatori globali |
| nume              |             VARCHAR(30) | NOT NULL         |                                      |
| prenume           |            VARCHAR(100) | NOT NULL         |                                      |
| id_abonament|              NUMERIC(3) | FOREIGN KEY      |                                      |
| data_inregistrare|                    DATE | NOT NULL         |                                      |

### 3. Clienti_Informatii

> Gestionează identitatea clienților.

| **Câmp**          |            **Tip Date** | **Constrângeri** | **Notă / Motivație**                 |
|:------------------|------------------------:|:-----------------|:-------------------------------------|
| id                |              NUMERIC(8) | PRIMARY KEY, FOREIGN KEY REFERENCES Clienti(id) ||
| cnp               |                CHAR(13) | NOT NULL, UNIQUE |                                      |
| telefon           |             VARCHAR(16) | NOT NULL, UNIQUE |                                      |
| email             |            VARCHAR(254) | NOT NULL, UNIQUE |                                      |


### 4. Valute

> Nomenclatorul monedelor cu care sistemul poate lucra. Baza este RON.

| **Câmp** | **Tip Date** | **Constrângeri** | **Notă / Motivație** |
|:---------|-------------:|:----------------|:---------------------|
| id       |   NUMERIC(3) | PRIMARY KEY, AUTO_INCREMENT     | RON, GBP, EUR, USD   |
| cod      |   VARCHAR(3) | NOT NULL,UNIQUE |                      |
| denumire |  VARCHAR(30) | NOT NULL        |                      | 

### 5. Rate_Conversie

> Monitorizează modificările zilnice ale cursurilor de schimb.

| **Câmp**              |   **Tip Date** |      **Constrângeri**          | **Notă / Motivație** |
|:----------------------|---------------:|:-------------------------------|:---------------------|
| id                    |     NUMERIC(9) | PRIMARY KEY                    |                      |
| valuta_sursa_id       |     NUMERIC(1) | NOT NULL                       |                      |
| valuta_destinatie_id  |     NUMERIC(1) | NOT NULL                       |                      |
| rata_schimb           | NUMERIC(15, 6) | NOT NULL,CHECK (rata_schimb>0) |                      |
| data_actualizare      |           DATE | NOT NULL, DEFAULT SYSDATE      |                      |

---

### 6. Conturi_Curente

> Fiecare client primește un cont curent în RON și poate deschide conturi în alte valute. Contul curent este folosit pentru carduri, depozite, transferuri și plata abonamentelor.

| Câmp | Tip Oracle | Chei, constrângeri și valori implicite |
| --- | --- | --- |
| `id` | `NUMBER(9)` | Cheie primară. Generare automată de la `600` |
| `client_id` | `NUMBER(8)` | `NOT NULL`, FK către `Clienti(id)` |
| `valuta_id` | `NUMBER(3)` | `NOT NULL`, FK către `Valute(id)` |
| `iban` | `VARCHAR2(34)` | `NOT NULL`, `UNIQUE` |
| `sold` | `NUMBER(15,2)` | `NOT NULL`, `DEFAULT 0`, `CHECK (sold >= 0)` |
| `status` | `VARCHAR2(8)` | `NOT NULL`, `DEFAULT 'ACTIVE'`, `CHECK (status IN ('ACTIVE', 'INACTIVE'))` |
| `data_deschidere` | `DATE` | `NOT NULL`, `DEFAULT SYSDATE` |

- `CC_client_valuta_uk` permite cel mult un cont curent pentru fiecare pereche `(client_id, valuta_id)`, indiferent de status.
- Fiecare cont are exact un client și o valută. Un client sau o valută poate avea zero, unul sau mai multe conturi curente.
- `Carduri`, `Depozite`, `Transferuri_Interne`, `Transferuri_Externe`, `istoric_plati_abonamente` și `Tranzactii_Economii` referă cheia primară a contului. Plățile cu cardul sunt legate de cont prin `Carduri`.
- În Oracle 11g, o secvență cu `START WITH 600` și un trigger de inserare generează ID-ul când acesta lipsește.

### 7. Tipuri_Carduri

> Nomenclatorul formelor pe care le poate lua un card: fizic (`Standard`, `Plus`, `Metal`) sau virtual (`Virtual`, `Virtual unic` – de unică folosință). Tipul cardului limitează valoarea maximă a unei singure plăți.

| **Câmp**          |   **Tip Date** | **Constrângeri**                                | **Notă / Motivație**                                      |
|:------------------|---------------:|:------------------------------------------------|:----------------------------------------------------------|
| id                |     NUMERIC(3) | PRIMARY KEY, AUTO_INCREMENT(start: 700, pas: 1) | numerotarea pornește de la 700 (100 × #7), deci 3 cifre   |
| denumire          |    VARCHAR(20) | NOT NULL, UNIQUE                                | ex: `Standard`, `Metal`, `Virtual unic`                   |
| limita_tranzactie | NUMERIC(10, 2) | NOT NULL, CHECK(limita_tranzactie > 0)          | în RON, pentru o singură plată                            |

- Un tip de card poate fi folosit de zero, unul sau mai multe `Carduri` și apare în `Posibilitati_Carduri_NM` pentru fiecare abonament care îl permite.

### 8. Posibilitati_Carduri_NM

> Tabela de legătură N:M dintre `Abonamente` și `Tipuri_Carduri`, care rezolvă logica de limitare și retrogradare: pentru fiecare abonament spune ce tipuri de card sunt permise și câte carduri utilizabile din fiecare tip poate avea un client. Dacă perechea lipsește, tipul nu este permis (ex: un client `Standard` nu poate avea card `Metal`).

| **Câmp**            | **Tip Date** | **Constrângeri**                                      | **Notă / Motivație**                                   |
|:--------------------|-------------:|:------------------------------------------------------|:-------------------------------------------------------|
| abonament_id        |   NUMERIC(3) | NOT NULL, FOREIGN KEY REFERENCES Abonamente(id)       | același tip ca `Abonamente.id`, care pornește de la 100 |
| tip_card_id         |   NUMERIC(3) | NOT NULL, FOREIGN KEY REFERENCES Tipuri_Carduri(id)   | același tip ca `Tipuri_Carduri.id`                     |
| max_carduri_permise |   NUMERIC(2) | NOT NULL, CHECK(max_carduri_permise BETWEEN 1 AND 20) | max 20 pentru cel mai scump abonament                  |

> **Constrângere la nivel de tabel:** `PRIMARY KEY (abonament_id, tip_card_id)` – un abonament are o singură limită pentru fiecare tip de card

- Relațiile cu `Abonamente` și `Tipuri_Carduri` sunt identificatoare: cele două chei străine formează împreună cheia primară.
- La limită se numără doar cardurile utilizabile (`ACTIVE` și neexpirate). La retrogradarea abonamentului, cardurile de tipuri nepermise și cele peste limită trec pe `INACTIVE`. Regula se verifică cu interogarea `#9 - Carduri (2)` din `Scripts/view.sql`.

### 9. Carduri

> Datele de identificare și starea fiecărui card. Un card este atașat unui singur cont curent (`Conturi_Curente`), iar plățile cu el se fac în valuta acelui cont.

| **Câmp**      | **Tip Date** | **Constrângeri**                                                    | **Notă / Motivație**                                                                  |
|:--------------|-------------:|:--------------------------------------------------------------------|:--------------------------------------------------------------------------------------|
| id            |  NUMERIC(10) | PRIMARY KEY, AUTO_INCREMENT(start: 900, pas: 1)                     | 7*10<sup>7</sup> utilizatori globali * 20 carduri max; pornește de la 900 (100 × #9) |
| cont_id       |   NUMERIC(9) | NOT NULL, FOREIGN KEY REFERENCES Conturi_Curente(id)                | contul curent de care este atașat cardul                                              |
| tip_card_id   |   NUMERIC(3) | NOT NULL, FOREIGN KEY REFERENCES Tipuri_Carduri(id)                 | același tip ca `Tipuri_Carduri.id`                                                    |
| numar_card    |     CHAR(16) | NOT NULL, UNIQUE, CHECK(REGEXP_LIKE(numar_card, '^[0-9]{16}$'))     | exact 16 cifre; text, nu facem calcule pe el                                          |
| data_expirare |         DATE | NOT NULL                                                            | pe card apare doar luna (`MM/YY`), așa că salvăm ultima zi a lunii                    |
| cvv           |      CHAR(3) | NOT NULL, CHECK(REGEXP_LIKE(cvv, '^[0-9]{3}$'))                     | exact 3 cifre; text ca să păstrăm zerourile din față (`047`)                          |
| pin           |      CHAR(4) | NOT NULL, CHECK(REGEXP_LIKE(pin, '^[0-9]{4}$'))                     | exact 4 cifre; text ca să păstrăm zerourile din față (`0815`)                         |
| status        |   VARCHAR(8) | NOT NULL, DEFAULT 'ACTIVE', CHECK(status IN ('ACTIVE', 'INACTIVE')) | `INACTIVE` = card dezactivat (ex: după retrogradarea abonamentului)                   |
| data_emitere  |         DATE | NOT NULL, DEFAULT SYSDATE                                           | nu poate fi în viitor; verificat prin trigger-ul `trg_carduri_BRIU`                   |

> **Constrângere la nivel de tabel:** `CHECK (data_expirare > data_emitere)` (`Carduri_expirare_CK`) – cardul nu poate expira înainte să fie emis (compară două coloane, deci nu poate fi constrângere de coloană)

- Un cont curent poate avea zero, unul sau mai multe carduri; fiecare card are exact un cont și un tip.
- `Plati` referă cardul prin `card_id`, deci un card folosit la o plată nu mai poate fi șters, doar dezactivat.

### 10. Depozite

> Sunt intrările de fonduri din exterior. Aici ne interesează doar contul în care intră banii (fără să implice un card).

| **Câmp**        |   **Tip Date** | **Constrângeri**                                     | **Notă / Motivație**                                                                     |
|:----------------|---------------:|:-----------------------------------------------------|:-----------------------------------------------------------------------------------------|
| id              |    NUMERIC(10) | PRIMARY KEY, AUTO_INCREMENT(start: 1000, pas: 1)     | 7*10<sup>7</sup> utilizatori globali * 3 luni perioadă simulare * 10 depozite / lună     |
| cont_id         |     NUMERIC(9) | NOT NULL, FOREIGN KEY REFERENCES Conturi_Curente(id) | contul curent în care intră banii; valuta depozitului este cea a contului                |
| suma            | NUMERIC(10, 2) | NOT NULL, CHECK(suma > 0)                            | Revolut permite până la 10<sup>5</sup> EUR per tranzacție (SEPA instant); mereu pozitivă |
| nume_sursa      |   VARCHAR(100) | NOT NULL, CHECK(length(nume_sursa) > 1)              | banca / expeditorul extern; bonusurile referral au sursa `Revolut Referral`              |
| data_tranzactie |           DATE | NOT NULL                                             | nu poate fi în viitor; verificat prin trigger-ul `trg_depozite_BRIU`                     |
| status          |     VARCHAR(8) | NOT NULL, CHECK(status IN ('SUCCESS', 'FAIL'))       | `SUCCESS` \ `FAIL`                                                                       |
| motiv_esuare    |    VARCHAR(64) | NULL                                                 | `NULL` dacă depozitul a reușit; vezi constrângerea la nivel de tabel                     |

> **Constrângere la nivel de tabel:** `CHECK ((status = 'SUCCESS' AND motiv_esuare IS NULL) OR (status = 'FAIL' AND motiv_esuare IS NOT NULL))` – motivul e obligatoriu doar dacă depozitul a eșuat

### 11. Plati

> Sunt pur fictive și implică un card, aplică logica de *split-payment*.

| **Câmp**        |   **Tip Date** | **Constrângeri**                     | **Notă / Motivație**                                                                      |
|:----------------|---------------:|:-------------------------------------------------|:------------------------------------------------------------------------------------------|
| id              |    NUMERIC(11) | PRIMARY KEY, AUTO_INCREMENT(start: 1100, pas: 1) | 7*10<sup>7</sup> utilizatori globali * 3 luni perioadă simulare * 30 zile * 10 plați / zi |
| card_id         |    NUMERIC(10) | NOT NULL, FOREIGN KEY -> Carduri(id)|                                                                                           |
| valuta_id       |     NUMERIC(1) | NOT NULL, FOREIGN KEY -> Valute(id)|                                                                                           |
| suma_totala     | NUMERIC(10, 2) | NOT NULL, CHECK| Revolut permite până la 10<sup>5</sup> EUR per tranzacție (SEPA instant), trebuie să fie pozitiv nenulă                |
| nume_destinatie |   VARCHAR(100) | NOT NULL|                                                                                           |
| suma_valuta     | NUMERIC(10, 2) | NOT NULL, CHECK| sumă pozitivă                                                                                      |
| suma_split_RON  | NUMERIC(10, 2) | NOT NULL, CHECK| sumă pozitivă                                                                    |
| rata_conversie  |  NUMERIC(10,6) | NULL, CHECK| `NULL` dacă s-a făcut într-o singură valută, strict pozitivă dacă există                                               |
| data_tranzactie |           DATE | NOT NULL| admitem doar plăți efectuate la o dată viitoare                                                                                  |
| status          |     VARCHAR(8) | NOT NULL, CHECK | `SUCCESS` \ `FAIL`                                                                 |
| motiv_esuare    |    VARCHAR(64) | NULL| `NULL` dacă tranzacția a reușit                                                           |

> **Constrângeri la nivel de tabel:**
> - Dacă status-ul este `SUCCESS`, atunci motiv_esuare este `NULL`, altfel trebuie neapărat sa fie `NOT NULL`
> - Minim una dintre suma_valuta și suma_split_ron trebuie să fie strict pozitivă pentru a achita suma
> - Dacă folosim *split-payment*, atunci rata_conversie este `NOT NULL`

> Simulăm o plată online sau la fața locului prin 2 tipuri de inserări: nr.card, cvv și dată de expirare sau nr. card și pin, ambele modalități fiind mai întâi validate înainte de deducerea cheilor străine.

> Inserările testează diferite tipuri de eșecuri dar și succese, prin split-payment dacă este necesar.
> Afișăm mai detaliat clientul, contul și cardul folosit.
> Ca metodă de testare, încercăm să introducem date care încalcă unicitatea primary-key, forțarea la `NOT NULL`, constrângerile menționate (inclusiv trigger-ul pentru validarea datei calendaristice) și chei străine către părinți inexistenți.

### 12. Transferuri_Interne

> Sunt operațiunile de schimb valutar pe care clientul le face între propriile conturi.

| **Câmp**           |    **Tip Date** | **Constrângeri**                                     | **Notă / Motivație**                                                     |
|:-------------------|----------------:|:-----------------------------------------------------|:-------------------------------------------------------------------------|
| id                 |      NUMERIC(9) | PRIMARY KEY, AUTO_INCREMENT                          | 4*10<sup>8</sup> tranzacții interne pe lună * 3 luni perioadă simulare   |
| suma_trimisa       |  NUMERIC(10, 2) | NOT NULL, CHECK(suma_trimisa > 0)                    | Revolut permite până la 10<sup>5</sup> EUR per tranzacție (SEPA instant) |
| cont_sursa_id      |      NUMERIC(9) | NOT NULL                                             |                                                                          |
| cont_destinatie_id |      NUMERIC(9) | NOT NULL, CHECK(cont_sursa_id <> cont_destinatie_id) |                                                                          |
| rata_conversie     |  NUMERIC(10, 6) | NULL                                                 | `NULL` dacă s-a făcut într-o singură valută                              |
| suma_primita       |  NUMERIC(10, 2) | NOT NULL, CHECK(suma_primita > 0)                    |                                                                          |
| data_tranzactie    |            DATE | NOT NULL                                             |                                                                          |
| status             |      VARCHAR(8) | NOT NULL, CHECK(status IN ('SUCCES', 'FAIL'))        | `SUCCESS` \ `FAIL`                                                       |
| motiv_esuare       |     VARCHAR(64) | NULL                                                 | `NULL` dacă tranzacția a reușit                                          |

>**Constrângeri la nivel de tabel :**
> - `CHECK((status ='SUCCESS' AND motiv_esuare IS NULL) OR (status ='FAIL' AND motiv_esuare IS NOT NULL))`

### 13. Transferuri_Externe

> Plăți între clienți diferiți ai aplicației, aplică logica de *split-payment*.

| **Câmp**               |           **Tip Date** | **Constrângeri**                          | **Notă / Motivație**                                                       |
|:-----------------------|-----------------------:|:------------------------------------------|:---------------------------------------------------------------------------|
| id                     |            NUMERIC(10) | PRIMARY KEY, AUTO_INCREMENT                              |                                                                            |
| client_sursa_valuta_id |             NUMERIC(9) | NOT NULL                                  |                                                                            |
| client_sursa_RON_id    |             NUMERIC(9) | NOT NULL                                  |                                                                            |
| cont_destinatie_id     |             NUMERIC(9) | NOT NULL                                  |                                                                            |
| suma_totala            |          NUMERIC(10,2) | NOT NULL,CHECK(suma_totala>0)             |                                                                            |
| suma_debitata_valuta   |          NUMERIC(10,2) | NOT NULL,CHECK(suma_debitata_valuta>=0)   | Poate fi 0 dacǎ totul se ia din RON                                        |
| suma_debitata_RON      |          NUMERIC(10,2) | NOT NULL,CHECK(suma_debitata_RON>=0)      |                                                                            |
| rata_conversie         |          NUMERIC(10,6) | NULL                                      | `NULL` dacǎ s-a făcut direct în RON sau dacǎ nu a fost nevoie de conversie |
| data_tranzactie        |                   DATE | NOT NULL                                  |                                                                            |
| status                 |             VARCHAR(8) | NOT NULL                                  | SUCCES/FAIL                                                                |
| motiv_esuare           |            VARCHAR(64) | NULL                                      | `NULL` daca tranzacția  a reușit                                           |

>**Constrângeri la nivel de tabel :**
> - `CHECK((status ='SUCCESS' AND motiv_esuare IS NULL) OR (status ='FAIL' AND motiv_esuare IS NOT NULL))`
> - `CHECK ((suma_debitata_RON > 0 AND rata_conversie IS NOT NULL) OR (suma_debitata_RON = 0 AND rata_conversie IS NULL))`

### 14. Istoric_Plati_Abonamente

> Plată care se declanșează recurent și debitează doar contul de RON.

| **Câmp**        |   **Tip Date** | **Constrângeri**                                          | **Notă / Motivație**                    |
|:----------------|---------------:|:----------------------------------------------------------|:----------------------------------------|
| id              |    NUMERIC(10) | PRIMARY KEY                                               |                                         |
| client_id       |     NUMERIC(8) | NOT NULL                                                  |                                         |
| cont_RON_id     |     NUMERIC(9) | NOT NULL                                                  |                                         |
| abonament_id    |     NUMERIC(1) | NOT NULL                                                  |                                         |
| suma            | NUMERIC(10, 2) | NOT NULL, CHECK(suma > 0)                                 |                                         |
| data_tranzactie |           DATE | NOT NULL                                                  |                                         |
| status          |    VARCHAR(10) | NOT NULL, CHECK status IN 'SUCCESS', 'FAILED', 'PENDING'  |                                         |
| motiv_esuare    |    VARCHAR(64) | NULL                                                      |                                         |

---

### 15. Beneficii_Abonamente_NM

> Pentru fiecare combinație de `Abonament` + `Valută`, care este dobânda la economii și care este rata de generare a punctelor.

| **Câmp**             |  **Tip Date** | **Constrângeri**                           | **Notă / Motivație**                               |
|:---------------------|--------------:|:-------------------------------------------|:---------------------------------------------------|
| abonament_id         |    NUMERIC(8) | PRIMARY KEY, AUTO_INCREMENT                | 7*10<sup>7</sup> utilizatori globali * 1 abonament |
| valuta_id            |    NUMERIC(1) | NOT NULL                                   | RON, GBP, EUR, USD                                 |
| rata_dobanda_anuala  | NUMERIC(5, 4) | NOT NULL, CHECK (rata_dobanda_anuala >= 0) |                                                    |
| multiplicator_puncte | NUMERIC(3, 2) | NOT NULL, DEFAULT 1.00                     |                                                    |

---

### 16. Conturi_Economii

> Clientul poate deschide un cont de economii pentru fiecare valută. Depunerile și retragerile de economii se fac între contul curent și cel de economii ale aceluiași client, în aceeași valută.

| Câmp | Tip Oracle | Chei, constrângeri și valori implicite |
| --- | --- | --- |
| `id` | `NUMBER(9)` | Cheie primară. Generare automată de la `1600` |
| `client_id` | `NUMBER(8)` | `NOT NULL`, FK către `Clienti(id)` |
| `valuta_id` | `NUMBER(3)` | `NOT NULL`, FK către `Valute(id)` |
| `sold` | `NUMBER(15,2)` | `NOT NULL`, `DEFAULT 0`, `CHECK (sold >= 0)` |
| `status` | `VARCHAR2(8)` | `NOT NULL`, `DEFAULT 'ACTIVE'`, `CHECK (status IN ('ACTIVE', 'INACTIVE'))` |
| `data_deschidere` | `DATE` | `NOT NULL`, `DEFAULT SYSDATE` |

- `CE_client_valuta_uk` permite cel mult un cont de economii pentru fiecare pereche `(client_id, valuta_id)`, indiferent de status.
- Fiecare cont are exact un client și o valută. Un client sau o valută poate avea zero, unul sau mai multe conturi de economii.
- `Tranzactii_Economii` și `istoric_dobanzi` referă cheia primară a contului.
- În Oracle 11g, o secvență cu `START WITH 1600` și un trigger de inserare generează ID-ul când acesta lipsește.

### 17. Tranzactii_Economii

> Aici înregistrăm mișcările de bani făcute de client între contul curent și contul de economii: depuneri sau retrageri.

| **Câmp**         |   **Tip Date** | **Constrângeri**                                             | **Notă / Motivație**                                                            |
|:-----------------|---------------:|:-------------------------------------------------------------|:--------------------------------------------------------------------------------|
| id               |    NUMERIC(10) | PRIMARY KEY, AUTO_INCREMENT(start: 1700, pas: 1)             | numerotarea pornește de la 1700 (100 × #17)                                     |
| cont_curent_id   |     NUMERIC(9) | NOT NULL, FOREIGN KEY REFERENCES Conturi_Curente(id)         | contul curent din care pleacă sau în care vin banii                             |
| cont_economii_id |     NUMERIC(9) | NOT NULL, FOREIGN KEY REFERENCES Conturi_Economii(id)        | contul de economii;  al aceluiași client și în aceeași valută     |
| suma             | NUMERIC(10, 2) | NOT NULL, CHECK(suma > 0)                                    | mereu pozitivă; sensul banilor e dat de `tip_operatiune`                        |
| tip_operatiune   |    VARCHAR(10) | NOT NULL, CHECK(tip_operatiune IN ('DEPUNERE', 'RETRAGERE')) | `DEPUNERE` (curent → economii) \ `RETRAGERE` (economii → curent)                |
| status           |     VARCHAR(8) | NOT NULL, CHECK(status IN ('SUCCESS', 'FAIL'))               | `SUCCESS` \ `FAIL`                                                              |
| data_tranzactie  |           DATE | NOT NULL                                                     | nu poate fi în viitor; verificat prin trigger-ul `trg_tranzactii_economii_BRIU` |
| motiv_esuare     |    VARCHAR(64) | NULL                                                         | `NULL` dacă tranzacția a reușit; vezi constrângerea la nivel de tabel           |

> **Constrângere la nivel de tabel:** `CHECK ((status = 'SUCCESS' AND motiv_esuare IS NULL) OR (status = 'FAIL' AND motiv_esuare IS NOT NULL))` – motivul e obligatoriu doar dacă tranzacția a eșuat

### 18. Istoric_Dobanzi

> Intrări zilnice pentru acordări de dobânzi.

| **Câmp**             |   **Tip Date** | **Constrângeri**                                              | **Notă / Motivație** |
|:---------------------|---------------:|:--------------------------------------------------------------|:---------------------|
| id                   |    NUMERIC(10) | PRIMARY KEY                                                   |                      |
| cont_economii_id     |     NUMERIC(9) | NOT NULL                                                      |                      |
| sold_initial         | NUMERIC(15, 2) | NOT NULL, CHECK(sold_initial >= 0)                            |                      |
| rata_dobanda_zilnica |  NUMERIC(7, 6) | NOT NULL, CHECK(rata_dobanda_zilnica >= 0)                    |                      |
| suma_generata        | NUMERIC(10, 2) | NOT NULL, CHECK(suma_generata >= 0)                           |                      |
| status               |    VARCHAR(10) | NOT NULL, CHECK(status IN ('SUCCES', 'PENDING', 'FAILED'))    |                      |
| data_acordare        |           DATE | NOT NULL                                                      |                      |

---

### 19. Portofele_Puncte

> Fiecare client are exact un singur portofel de puncte.

| **Câmp**    | **Tip Date** | **Constrângeri**          | **Notă / Motivație**                              |
|:------------|-------------:|:--------------------------|:--------------------------------------------------|
| id          |   NUMERIC(8) | PRIMARY KEY, AUTO_INCREMENT (IDENTITY)| 7*10<sup>7</sup> utilizatori globali * 1 portofel , start secventa: 1900|
| client_id   |  NUMERIC(8) | NOT NULL, UNIQUE, FOREIGN KEY (referă `Clienti.id`)          | Un singur portofel per client; același tip ca `Clienti.id`                     |
| sold        |  NUMERIC(10) | NOT NULL, CHECK (sold>=0) |                                                   |
| data_creare |         DATE | NOT NULL                  |                                                   |

### 20. Optiuni_Rascumparare

> Este "magazinul" de unde clienții își pot cheltui punctele.

| **Câmp**        |  **Tip Date** | **Constrângeri**                       | **Notă / Motivație**                |
|:----------------|--------------:|:---------------------------------------|:------------------------------------|
| id              |   NUMERIC(10) | PRIMARY KEY, AUTO_INCREMENT (IDENTITY)                           | Start secventa: 2000                                    |
| denumire        |  VARCHAR(100) | NOT NULL, UNIQUE                       |                                     |
| descriere       |  VARCHAR(500) |                                        | NULL dacă opțiunea nu are descriere |
| cost            |   NUMERIC(10) | NOT NULL, CHECK (cost > 0)             |                                     |
| stoc_disponibil |   NUMERIC(10) | NOT NULL, CHECK (stoc_disponibil >= 0) |                                     |

### 21. Tranzactii_Puncte

> Intrările sunt trimiteri către `Plati` sau `Optiuni_Rascumparare`.

| **Câmp**                | **Tip Date** | **Constrângeri**                                                  | **Notă / Motivație**                                                                                                       |
|:------------------------|-------------:|:------------------------------------------------------------------|:---------------------------------------------------------------------------------------------------------------------------|
| id                      |  NUMERIC(11) | PRIMARY KEY, AUTO_INCREMENT (IDENTITY)                                                      | 7*10<sup>7</sup> utilizatori globali * 3 luni perioadă simulare * 30 zile * 10 plați / zi (1 tranzacție de câștig / plată), Start secventa: 2100|
| portofel_id             |   NUMERIC(8) | NOT NULL, FOREIGN KEY (referă `Portofele_Puncte.id`)                                                          |                                                                                                                            |
| suma                    |  NUMERIC(10) | NOT NULL, CHECK (suma <> 0)                                       | număr de puncte, nenul                                                                                                     |
| tip_operatiune          |  VARCHAR(20) | NOT NULL, CHECK (tip_operatiune IN ('CASTIGARE', 'RASCUMPARARE')) | CASTIGARE \ RASCUMPARARE                                                                                                   |
| plata_referinta_id      |  NUMERIC(11) | FOREIGN KEY (referă `Plati.id`)                                                                  | NULL dacă tranzacția este o răscumpărare                                                                                   |
| optiune_rascumparare_id |  NUMERIC(10) | FOREIGN KEY (referă `Optiuni_Rascumparare.id`)                                                                  | NULL dacă tranzacția este un câștig                                                                                        |
| data_tranzactie         |         DATE | NOT NULL                                                          |                                                                                                                            |

> **Constrângere la nivel de tabel:** `CHECK ((tip_operatiune = 'CASTIGARE' AND plata_referinta_id IS NOT NULL AND optiune_rascumparare_id IS NULL) OR (tip_operatiune = 'RASCUMPARARE' AND optiune_rascumparare_id IS NOT NULL AND plata_referinta_id IS NULL))`

---

### 22. Campanii_Referral

> Definește regulile temporale și financiare ale promoției.

| **Câmp**       | **Tip Date** | **Constrângeri**                                  | **Notă / Motivație**                                                                    |
|:---------------|-------------:|:--------------------------------------------------|:----------------------------------------------------------------------------------------|
| id             |   NUMERIC(4) | PRIMARY KEY, AUTO_INCREMENT(start: 2200, pas: 1)  | o campanie pe lună; 4 cifre pentru că numerotarea pornește de la 2200 (100 × #22)       |
| denumire       | VARCHAR(100) | NOT NULL, CHECK(length(denumire) > 1)             | aceeași campanie se repetă lunar cu același nume; vezi constrângerile la nivel de tabel |
| data_inceput   |         DATE | NOT NULL                                          |                                                                                         |
| data_sfarsit   |         DATE | NOT NULL                                          | termenul până la care invitatul face plățile; vezi constrângerile la nivel de tabel     |
| min_tranzactii |   NUMERIC(1) | NOT NULL, CHECK(min_tranzactii > 0)               | numărul minim de plăți ale invitatului; între 1 și 9                                    |
| min_suma_ron   |   NUMERIC(2) | NOT NULL, CHECK(min_suma_ron BETWEEN 30 AND 50)   | prag întreg între 30 și 50 RON per plată; proiectul simulează doar piața din România    |
| status         |   VARCHAR(8) | NOT NULL, CHECK(status IN ('ACTIVE', 'INACTIVE')) | `ACTIVE` \ `INACTIVE`                                                                   |

> **Constrângeri la nivel de tabel:**
> - `UNIQUE (denumire, data_inceput)` – aceeași campanie se repetă lunar, dar nu poate exista de două ori pentru aceeași dată de început
> - `CHECK (data_sfarsit > data_inceput AND data_sfarsit <= ADD_MONTHS(data_inceput, 1))` – campania durează cel mult o lună
### 23. Recompense_Referral_NM

> Unifică tipul de abonament cu campania.

| **Câmp**       |          **Tip Date** | **Constrângeri**        | **Notă / Motivație**                                                                                         |
|:---------------|----------------------:|:------------------------|:-------------------------------------------------------------------------------------------------------------|
| id_recompensa  |            NUMERIC(9) | PRIMARY KEY             |                                                                                                              |
| id_abonament   |            NUMERIC(1) | FOREIGN KEY             | o recompensa apartine unui singur tip de abonament , dar un tip de abonament poate avea mai multe recompense |
| id_campanie    |            NUMERIC(4) | FOREIGN KEY             | o recompensa apartine unei singure campanii , dar o campanie poate avea mai multe recompense                 |
| suma           |            NUMERIC(4) | NOT NULL, CHECK(suma>0) | o recompensa nu poate avea o suma de bani negativa                                                           |

### 24. Invitatii_Referral

> Urmărește exact cine pe cine a invitat și în ce stadiu de completare este.

| **Câmp**         | **Tip Date** | **Constrângeri**                                               | **Notă / Motivație**                                                           |
|:-----------------|-------------:|:---------------------------------------------------------------|:-------------------------------------------------------------------------------|
| id               |   NUMERIC(7) | PRIMARY KEY, AUTO_INCREMENT(start: 2400, pas: 1)               | 10<sup>7</sup> invitații; numerotarea pornește de la 2400 (100 × #24)          |
| client_invita_id |   NUMERIC(8) | NOT NULL, FOREIGN KEY REFERENCES Clienti(id)                   | clientul existent care trimite invitația; 7*10<sup>7</sup> utilizatori globali |
| client_nou_id    |   NUMERIC(8) | NOT NULL, FOREIGN KEY REFERENCES Clienti(id)                   | clientul invitat; vezi constrângerea la nivel de tabel                         |
| campanie_id      |   NUMERIC(4) | NOT NULL, FOREIGN KEY REFERENCES Campanii_Referral(id)         | campania în care a fost trimisă invitația                                      |
| status           |  VARCHAR(10) | NOT NULL, CHECK(status IN ('PENDING', 'COMPLETED', 'EXPIRED')) | `PENDING` \ `COMPLETED` \ `EXPIRED`                                            |
| data_invitatie   |         DATE | NOT NULL                                                       | nu poate fi în viitor; verificat prin trigger-ul `trg_invitatii_referral_BRIU` |

> **Constrângere la nivel de tabel:** `CHECK (client_invita_id <> client_nou_id)` – un client nu se poate invita pe sine

### 25. Istoric_Referral

> Dacă invitația este `Completed`, intrarea în acest tabel este o referință către `Depozite`.

| **Câmp**             |   **Tip Date** | **Constrângeri**            | **Notă / Motivație**                               |
|:---------------------|---------------:|:----------------------------|:---------------------------------------------------|
| id                   |     NUMERIC(7) | PRIMARY KEY, AUTO_INCREMENT |                                                    |
| invitatie_id         |     NUMERIC(7) | NOT NULL, UNIQUE            | 10<sup>7</sup> invitatii                           |
| suma                 | NUMERIC(10, 2) | NOT NULL, CHECK(suma > 0)   | Revolut oferă diferite sume în funcție de promoții |
| depozit_referinta_id |    NUMERIC(10) | NOT NULL                    |                                                    |
| data_tranzactie      |           DATE | NOT NULL                    |                                                    |
