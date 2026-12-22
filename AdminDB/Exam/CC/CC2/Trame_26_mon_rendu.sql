--NOM : CANI
--PRENOM : Nicolas


--Question 1 : privilèges accordés sur la seule table rendue accessible par frodon (dba_tab_privs)
SELECT TABLE_NAME FROM dba_tab_privs WHERE grantor = 'FRODON'; --obtention de la table FIGURE
SELECT GRANTEE, PRIVILEGE FROM dba_tab_privs WHERE table_name = 'FIGURE'; 
-- ici je suis pas certain d'être aller sur la bonne table

--Question 2 : informations générales sur la table (dba_tables)
SELECT table_name, t.owner, blocks, num_rows, avg_row_len
FROM dba_tables t JOIN dba_objects o ON table_name = object_name AND o.owner = t.owner
WHERE table_name = 'FIGURE'; 

-- Question 3 : tuples et blocs de données paquetage dbms_rowid
SELECT DBMS_ROWID.ROWID_BLOCK_NUMBER(rowid) FROM frodon.FIGURE;

-- Question 4 : la table de frodon et le cache de données (data buffer cache) (v$bh et dba_objects)
SELECT file#, block#, class#, dirty, objd, object_name, owner
FROM v$bh, dba_objects 
WHERE dirty = 'Y' 
AND objd = object_id
AND object_name = 'FIGURE';

--Question 5 : caractériser les transactions (v\$transaction (attributs addr, name, start_time, used_ublk, used_urec)).
SELECT addr, name, start_time, used_ublk, used_urec from v$transaction;

--Question 6 : caractériser les verrous et leurs détenteurs (v$locked_object et dba_objects).

SELECT lo.oracle_username, lo.session_id, o.owner, o.object_name, lo.locked_mode
FROM v$locked_object lo JOIN dba_objects o ON o.object_id = lo.object_id
WHERE object_name = 'FIGURE';

--Question 7 : caractériser les sessions conflictuelles (v$lock et v\$session) 
SELECT s.username, l.sid, l.type, l.id1, l.id2, l.lmode, l.request, l.block, l.ctime
FROM v$lock l JOIN v$session s ON s.sid = l.sid
WHERE s.username IN ('USER1','USER2') AND l.type IN ('TM','TX') ORDER BY l.sid;

SELECT sa.username bloquant, a.sid, sb.username bloque, b.sid, b.request, -- pour savoir qui est le bloquant (ici GALADRIEL)
qb.sql_text ordre_bloque, qa.sql_text dernier_ordre_bloquant
FROM v$lock a JOIN v$lock b ON a.id1 = b.id1 AND a.id2 = b.id2 AND a.sid != b.sid
JOIN v$session sa ON sa.sid = a.sid JOIN v$session sb ON sb.sid = b.sid
LEFT JOIN v$sqlarea qb ON qb.sql_id = sb.sql_id
LEFT JOIN v$sqlarea qa ON qa.sql_id = sa.prev_sql_id
WHERE a.block = 1 AND b.request > 0;
--Question 8 : question plus ouverte que la question 7 (dba_objects, v$transaction et v$locked\_object)


--bonus de 2 points : procédure PL/SQL

--Question 9 : caractériser les tuples verrouillés (v$session avec les attributs row_wait_obj#, row_wait_file#, row_wait_block#, row_wait_row#) plus dbms_rowid

-- Question 10 : curseurs de la mémoire partagée


