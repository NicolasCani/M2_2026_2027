DROP TABLE ABCD;
CREATE TABLE ABCD (A integer, B varchar(20), C varchar(12), D date) ; 

--programme principal PL/SQL
declare i number;
begin 
for i in 1..1000000
 loop 
 insert into abcd values (i,dbms_random.string('L', 20),
 dbms_random.string('U', 12), 
 to_date(trunc(dbms_random.value(to_char(date '1900-01-01','J'),
 			to_char(date '2100-12-31','J'))),'J')) ;
 end loop ; 
commit ;
end ; 
/


ALTER TABLE ABCD ADD CONSTRAINT ABCD_PK PRIMARY KEY (A);

ANALYZE TABLE ABCD COMPUTE STATISTICS ;

SELECT avg_row_len, num_rows, blocks, avg_space, empty_blocks 
FROM USER_TABLES WHERE table_name = 'ABCD';

ANALYZE INDEX ABCD_PK VALIDATE STRUCTURE ;

set linesize 180
SELECT height, blocks, lf_rows, lf_rows_len, lf_blks,
 br_rows, br_blks, br_rows_len  FROM INDEX_STATS;

SELECT segment_name, blocks, bytes/1024/1024 
FROM DBA_SEGMENTS where owner = 'E20....';

declare i number;
begin 
for i in 500001..10000000
 loop 
 insert into abcd values (i,dbms_random.string('L', 20),
 dbms_random.string('U', 12), 
 to_date(trunc(dbms_random.value(to_char(date '1900-01-01','J'),
 			to_char(date '2100-12-31','J'))),'J')) ;
 end loop ; 
commit ;
end ; 
/

