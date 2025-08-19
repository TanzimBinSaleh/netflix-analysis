-- Creating new tables for raw data

DROP TABLE IF EXISTS raw_titles CASCADE;
DROP TABLE IF EXISTS raw_credits CASCADE;

CREATE TABLE raw_titles
(index INTEGER,
id VARCHAR(15),
title TEXT,
type VARCHAR(5),
release_year INTEGER,
age_certification VARCHAR(10),
runtime INTEGER,
genres VARCHAR(100),
production_countries VARCHAR(50),
seasons FLOAT,
imdb_id VARCHAR(15),
imdb_score FLOAT,
imdb_votes FLOAT
);

CREATE TABLE raw_credits(
index INTEGER,
person_id INTEGER,	
id VARCHAR(15),
name TEXT,
character TEXT,
role VARCHAR(8)
);

-- Copying csv content to database tables

\copy raw_titles(index,id,title,type,release_year,age_certification,runtime,genres,production_countries,seasons,imdb_id,imdb_score,imdb_votes) FROM '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/raw/raw_titles.csv' WITH DELIMITER ',' CSV HEADER;

\copy raw_credits(index,person_id,id,name,character,role) FROM '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/raw/raw_credits.csv' WITH DELIMITER ',' CSV HEADER;



-- Checking the size of the dataset

SELECT COUNT(*) FROM raw_titles;
SELECT COUNT(*) FROM raw_credits;



-- Checking the data types

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'raw_titles';

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'raw_credits';


-- Displaying the first 15 rows from each table

SELECT * 
FROM raw_titles 
LIMIT 15;

SELECT * 
FROM raw_credits 
LIMIT 15;

