.bail on
.timeout 2400
.mode list
.separator |
PRAGMA temp_store=MEMORY;
BEGIN;
CREATE TEMP TABLE meta AS SELECT date('now','+3 hours') AS today, strftime('%Y','now','+3 hours') AS yr;
CREATE TEMP TABLE library AS
 SELECT replace(replace(trim(Title),'  ',' '),'  ',' ') AS t,
        replace(replace(trim(coalesce(Attribution,'')),'  ',' '),'  ',' ') AS a,
        date(coalesce(nullif(LastTimeFinishedReading,''),DateLastRead),'+3 hours') AS day,
        max(0,cast(coalesce(TimeSpentReading,0) as integer)) AS secs, ReadStatus AS rs
 FROM main.content WHERE ContentType=6 AND BookID IS NULL;
CREATE TEMP TABLE prior AS SELECT value->>0 AS t,value->>1 AS a,value->>2 AS day,cast(value->>3 AS integer) AS secs
 FROM json_each(cast(readfile('reading.json') as text));
CREATE TEMP TABLE finished AS
 WITH events AS (
 SELECT replace(replace(trim(json_extract(Attributes,'$.title')),'  ',' '),'  ',' ') t,
        replace(replace(trim(coalesce(json_extract(Attributes,'$.author'),'')),'  ',' '),'  ',' ') a,
        min(date(Timestamp,'+3 hours')) d
 FROM main.AnalyticsEvents WHERE Type='FinishedReadingBook' AND json_valid(Attributes) GROUP BY 1,2
 ), tally AS (
 SELECT t,a,day,secs FROM prior UNION ALL
 SELECT l.t,l.a,coalesce(e.d,l.day),l.secs FROM library l LEFT JOIN events e ON e.t=l.t AND e.a=l.a
 WHERE l.rs=2 AND length(l.t)>0
 )
 SELECT t,a,min(day) day,max(secs) secs FROM tally GROUP BY t,a;
CREATE TEMP TABLE notes AS SELECT date(DateCreated,'+3 hours') day FROM main.Bookmark
 WHERE Text IS NOT NULL AND length(trim(Text))>0 AND lower(cast(coalesce(Hidden,0) AS text)) NOT IN ('true','1');
SELECT 'date',today,yr FROM meta;
SELECT 'library',count(*),coalesce(sum(secs),0),
       (SELECT count(*) FROM (SELECT t,a FROM library WHERE rs=2 AND length(t)>0 GROUP BY t,a)),
       coalesce(sum(rs=1),0)
 FROM library;
SELECT 'total',count(*),count(distinct nullif(a,'')),coalesce(sum(secs),0),min(day),count(day) FROM finished;
SELECT 'yr',count(*),count(distinct nullif(a,'')),coalesce(sum(secs),0) FROM finished,meta WHERE substr(day,1,4)=yr;
SELECT 'quotes',count(*),coalesce(sum(substr(day,1,4)=yr),0) FROM notes,meta;
SELECT 'month',cast(substr(day,6,2) AS integer),count(*) FROM finished,meta WHERE substr(day,1,4)=yr GROUP BY 2;
SELECT 'prior',count(*) FROM prior;
SELECT 'json',json_group_array(json_array(t,a,day,secs)) FROM (SELECT * FROM finished ORDER BY t,a);
COMMIT;
