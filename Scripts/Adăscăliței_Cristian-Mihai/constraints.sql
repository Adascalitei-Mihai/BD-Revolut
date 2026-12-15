-- 1.1 PK (id duplicat)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.ABONAMENTE_PK) violated
INSERT INTO Abonamente (id, denumire, taxa_zilnica)
VALUES (100, 'Standard', 0);

-- 1.2 NN (denumire nulla)
-- Eroare: ORA-01400: cannot insert NULL into ("REVOLUT_USER"."ABONAMENTE"."DENUMIRE")
INSERT INTO Abonamente (denumire, taxa_zilnica)
VALUES (NULL, 2);

-- 1.3 UK (denumire duplicata)
-- Eroare: ORA-00001: unique constraint (REVOLUT_USER.ABONAMENTE_DENUMIRE_UK) violated
INSERT INTO Abonamente (denumire, taxa_zilnica)
VALUES ('Standard', 3);

-- 1.4.1 CK (taxa negativa - denumire unica 'Ultra' pentru a evita UK)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.ABONAMENTE_TAXA_CK) violated
INSERT INTO Abonamente (denumire, taxa_zilnica)
VALUES ('Ultra', -1.50);

-- 1.4.2 CK (denumire invalida)
-- Eroare: ORA-02290: check constraint (REVOLUT_USER.ABONAMENTE_DENUMIRE_CK) violated
INSERT INTO Abonamente (denumire, taxa_zilnica)
VALUES ('Gold', 10);

-- 1.5 FK la DELETE (abonament referit in alte tabele)
-- Eroare: ORA-02292: integrity constraint (REVOLUT_USER.ABONAMENTE_P_C_FK) violated - child record found
DELETE FROM Abonamente
WHERE denumire = 'Standard';