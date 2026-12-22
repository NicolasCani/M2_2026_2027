
-- correction TP2
Question 1. (2 points)
-- creation de la table COMMUNE a partir de la COMMUNE venant d'un autre schema utilisateur
CREATE TABLE COMMUNE AS SELECT * FROM P00000009432.COMMUNE;
-- ajout contrainte de cle primaire et donc d'un index de type B+Tree
ALTER TABLE COMMUNE ADD CONSTRAINT COMMUNE_PK PRIMARY KEY (CODEINSEE) ;
-- meme procede pour DEPARTEMENT
CREATE TABLE DEPARTEMENT AS SELECT * FROM P00000009432.DEPARTEMENT;
-- ajout contrainte de cle primaire et donc d'un index de type B+Tree
ALTER TABLE DEPARTEMENT ADD CONSTRAINT DEPARTEMENT_PK PRIMARY KEY (NUMDEP) ;
-- ajout contrainte de cle etrangere sans index associe
ALTER TABLE COMMUNE ADD CONSTRAINT COMMUNE_FK FOREIGN KEY (NUMDEP) 
REFERENCES DEPARTEMENT (NUMDEP) ;

Question 2. (1 point)
-- index non unique de type B+Tree
CREATE INDEX numdep_idx on COMMUNE (numdep);

Question 3. (6 points)
-- mise a jour statistiques
-- sur schema
EXEC DBMS_UTILITY.ANALYZE_SCHEMA(user,'COMPUTE')
-- sur index
ANALYZE INDEX COMMUNE_PK VALIDATE STRUCTURE;

-- 1. Quelle est la hauteur de la taille index COMMUNE PK sur la table COMMUNE ?
select height from index_stats;
-- taille de 2
--2. Quels sont les nombres de blocs de branches et de feuilles réservés pour index COMMUNE PK de la table COMMUNE ?
select lf_blks as nbreBlocsFeuilles, br_blks as nbreBlocsBranches from index_stats;
-- respectivement 89 et 1 (normal puisque le niveau branche est ici aussi le niveau racine)
-- si on regarde blocks c'est 104 blocs car il existe des blocs alloues et vides
-- 3. Pour cet index, quelle est la taille de chaque tuple (clé, pointeurs, rowid) présent au niveau des blocs des feuilles ?
select lf_rows_len/lf_rows from index_stats;
-- valeur de 16 octets
--4. Par comparaison, taille moyenne tuples de la table COMMUNE et facteur de blocage en tenant compte de PCT_FREE depuis USER TABLES
select (8192 - PCT_FREE/100) / AVG_ROW_LEN from user_tables where table_name='COMMUNE'; 
-- je trouve autour de 160 octets mais je ne dispose pas de tous les tuples de la table commune
-- 5. Quelle est la hauteur de la taille de l’index NUMDEP_IDX de la table COMMUNE ?
-- analyse avec index_stats ou travailler avec user_indexes
select blevel+1 from user_indexes where index_name =  'NUMDEP_IDX';
ANALYZE INDEX NUMDEP_IDX VALIDATE STRUCTURE;
select height, distinct_keys, most_repeated_key from index_stats;

    HEIGHT DISTINCT_KEYS MOST_REPEATED_KEY
---------- ------------- -----------------
	 2	      93	       784
-- la heuteur est de 2 car les cles sont repetes de multiples fois
-- je n'ai pas les bonnes valeurs car je n'ai pas des tuples bien construits dans Commune

-- les valeurs de cles d'acces sont tres repetees, 784 pour le departement le plus riche en communes

Question 4. (5 points)
select rowid, rownum, codeinsee from commune;
-- id/adresse physique du tuple, pseudo-numero d'ordre : ordre dans le bloc et dans l'extent, et enfin valeur de codeinsee de chaque commune 

--procedure PL/SQL 1
-- test 
SELECT count(distinct DBMS_ROWID.ROWID_BLOCK_NUMBER(rowid)) as block_count FROM Commune;
SELECT blocks + empty_blocks from user_tables where table_name = 'COMMUNE';
-- necessite une auto-jointure sur COMMUNE
select dbkls.codeInsee as code, dbkls.nomcommaj as nom, 
DBMS_ROWID.ROWID_BLOCK_NUMBER(ins.rowid) as numBloc from
commune dbkls, commune ins 
where DBMS_ROWID.ROWID_BLOCK_NUMBER(ins.rowid)
= DBMS_ROWID.ROWID_BLOCK_NUMBER(dbkls.rowid)
and ins.codeInsee = '34172'  and ins.codeInsee != dbkls.codeInsee order by dbkls.codeInsee;

-- 142 tuples trouves

set serveroutput on

create or replace procedure MemeBlocQue (codeins varchar)
as
cursor c is 
select dbkls.codeInsee as code, dbkls.nomcommaj as nom, 
DBMS_ROWID.ROWID_BLOCK_NUMBER(ins.rowid) as numBloc from
commune dbkls, commune ins 
where DBMS_ROWID.ROWID_BLOCK_NUMBER(ins.rowid)
= DBMS_ROWID.ROWID_BLOCK_NUMBER(dbkls.rowid)
and ins.codeInsee = codeins 
and ins.codeInsee != dbkls.codeInsee order by dbkls.codeInsee;
begin
for t in c
loop
dbms_output.put_line(t.code||'  '||t.nom||'  '||t.numBloc);
end loop;
end;
/

exec MemeBlocQue ('34172')



SELECT DBMS_ROWID.ROWID_BLOCK_NUMBER(rowid) as block_number, count(DBMS_ROWID.ROWID_ROW_NUMBER(rowid)) as object_count FROM Commune group by DBMS_ROWID.ROWID_BLOCK_NUMBER(rowid);


create or replace procedure NBRETUPLESPARBLOC
as
cursor c is 
SELECT DBMS_ROWID.ROWID_BLOCK_NUMBER(rowid) as block_number, count(DBMS_ROWID.ROWID_ROW_NUMBER(rowid)) as object_count FROM Commune group by DBMS_ROWID.ROWID_BLOCK_NUMBER(rowid);
begin
for t in c
loop
dbms_output.put_line('numero bloc : '||t.block_number||' nombre tuples : '||t.object_count);
end loop;
end;
/

exec NBRETUPLESPARBLOC

Question 5. (6 points)
select distinct
DBMS_ROWID.ROWID_BLOCK_NUMBER(rowid) as numBloc from
commune where numdep = '34';

create or replace procedure BLOCSDUDEPARTEMENT (numD in varchar)
as
cursor c is 
select distinct
DBMS_ROWID.ROWID_BLOCK_NUMBER(rowid) as numBloc from
commune where numdep = numD ;
begin
for t in c
loop
dbms_output.put_line('numero de departement'||numD||' numero de bloc '||t.numBloc);
end loop;
end;
/

exec BLOCSDUDEPARTEMENT('48')

select distinct
DBMS_ROWID.ROWID_BLOCK_NUMBER(c.rowid) as numBloc from
commune c, v$bh where DBMS_ROWID.ROWID_BLOCK_NUMBER(c.rowid)=block#;


create or replace procedure DANSCACHE
as
cursor c is 
select distinct
DBMS_ROWID.ROWID_BLOCK_NUMBER(c.rowid) as numBloc from
commune c, v$bh where DBMS_ROWID.ROWID_BLOCK_NUMBER(c.rowid)=block#;
begin
for t in c
loop
dbms_output.put_line('numero bloc : '||t.numBloc);
end loop;
end;
/

exec DANSCACHE


