
------------------------------------------------------------
-- 1. CREATE THE PDB
------------------------------------------------------------
CREATE PLUGGABLE DATABASE wed_27206_arsene_artmarketplace_db
ADMIN USER artadmin IDENTIFIED BY arsene
FILE_NAME_CONVERT = (
  'C:\Oracle21c\oradata\ORCL\pdbseed',
  'C:\Oracle21c\oradata\ORCL\wed_27206_arsene_artmarketplace_db'
)
STORAGE (MAXSIZE 3G)
DEFAULT TABLESPACE users
  DATAFILE 'C:\Oracle21c\oradata\ORCL\wed_27206_arsene_artmarketplace_db\users01.dbf'
  SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 500M
PATH_PREFIX = 'C:\Oracle21c\oradata\ORCL\wed_27206_arsene_artmarketplace_db';

------------------------------------------------------------
-- 2. OPEN THE PDB
------------------------------------------------------------
ALTER PLUGGABLE DATABASE wed_27206_arsene_artmarketplace_db OPEN;

------------------------------------------------------------
-- 3. SAVE STATE (AUTO-OPEN ON STARTUP)
------------------------------------------------------------
ALTER PLUGGABLE DATABASE wed_27206_arsene_artmarketplace_db SAVE STATE;

------------------------------------------------------------
-- 4. CONNECT TO THE PDB AS SYS
------------------------------------------------------------
CONNECT sys/your_sys_password@//localhost:1521/wed_27206_arsene_artmarketplace_db.mshome.net AS SYSDBA;

------------------------------------------------------------
-- 5. CREATE TABLESPACES
------------------------------------------------------------

-- Data Tablespace
CREATE TABLESPACE art_data
DATAFILE 'C:\Oracle21c\oradata\ORCL\wed_27206_arsene_artmarketplace_db\art_data01.dbf'
SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Index Tablespace
CREATE TABLESPACE art_indexes
DATAFILE 'C:\Oracle21c\oradata\ORCL\wed_27206_arsene_artmarketplace_db\art_indexes01.dbf'
SIZE 50M AUTOEXTEND ON NEXT 5M MAXSIZE 250M;

-- Temporary Tablespace
CREATE TEMPORARY TABLESPACE art_temp
TEMPFILE 'C:\Oracle21c\oradata\ORCL\wed_27206_arsene_artmarketplace_db\art_temp01.dbf'
SIZE 50M AUTOEXTEND ON NEXT 5M MAXSIZE 200M;

------------------------------------------------------------
-- 6. GRANT NECESSARY PRIVILEGES TO ARTADMIN
------------------------------------------------------------
GRANT CONNECT, RESOURCE, DBA TO artadmin;
GRANT CREATE SESSION TO artadmin;
GRANT CREATE TABLE TO artadmin;
GRANT CREATE VIEW TO artadmin;
GRANT CREATE PROCEDURE TO artadmin;
GRANT CREATE TRIGGER TO artadmin;
GRANT CREATE SEQUENCE TO artadmin;

------------------------------------------------------------
-- 7. CONNECT AS ARTADMIN (TEST)
------------------------------------------------------------
CONNECT artadmin/arsene@//localhost:1521/wed_27206_arsene_artmarketplace_db.mshome.net;

------------------------------------------------------------
-- 8. OPTIONAL: VERIFY
------------------------------------------------------------
SHOW USER;
SHOW PDBS;