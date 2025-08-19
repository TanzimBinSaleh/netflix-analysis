-- Removing columns not needed for analysis

ALTER TABLE  raw_titles DROP COLUMN index;
ALTER TABLE raw_titles DROP COLUMN imdb_id;
ALTER TABLE raw_credits DROP COLUMN index;

-- Looking for null values

SELECT COUNT(*) FROM raw_titles WHERE id IS NULL;
SELECT COUNT(*) FROM raw_titles WHERE title IS NULL;
SELECT COUNT(*) FROM raw_titles WHERE type IS NULL;
SELECT COUNT(*) FROM raw_titles WHERE release_year IS NULL;
SELECT COUNT(*) FROM raw_titles WHERE runtime = 0;
SELECT COUNT(*) FROM raw_titles WHERE genres IS NULL;
SELECT COUNT(*) FROM raw_titles WHERE genres= '[]';
SELECT COUNT(*) FROM raw_titles WHERE production_countries IS NULL;
SELECT COUNT(*) FROM raw_titles WHERE production_countries= '[]';
SELECT type, COUNT(*) AS nulls FROM raw_titles WHERE seasons IS NULL GROUP BY type; 
SELECT COUNT(*) FROM raw_titles WHERE imdb_score IS NULL AND imdb_votes IS NULL;
SELECT COUNT(*) FROM raw_titles WHERE imdb_score IS NULL OR imdb_votes IS NULL;

-- Deleting null values from title table

DELETE FROM raw_titles
WHERE title IS NULL 
       OR runtime = 0 
       OR imdb_score IS NULL
       OR imdb_votes IS NULL;
       
       
-- Looking for duplicates

-- checking id with multiple entries from raw_titles

SELECT id, COUNT(id) as count
FROM raw_titles
GROUP BY id
HAVING COUNT(id) >1 ;

-- In raw_credits table

-- combinations of id and person_id, and count how many times each appears with the same role

SELECT id, person_id, COUNT(*) as count
FROM raw_credits
GROUP BY id, person_id, role
HAVING COUNT(*) > 1
ORDER BY count desc limit 10;


-- same movie, same person with different character/role causing multiple entries

SELECT t.title, c.name, c.character, c.role
FROM raw_titles t
JOIN raw_credits c ON t.id = c.id
WHERE c.id ='tm127384' AND c.person_id =11475;

SELECT t.title, c.name, c.character, c.role
FROM raw_titles t
JOIN raw_credits c ON t.id = c.id
WHERE c.id ='tm226362' AND c.person_id =307659;

SELECT t.title, c.name, c.character, c.role
FROM raw_titles t
JOIN raw_credits c ON t.id = c.id
WHERE c.id ='tm238748' AND c.person_id =19894;

-- Converting to title case for consistency

UPDATE raw_titles SET type = initcap(type);
UPDATE raw_titles SET title= initcap(title);
UPDATE raw_titles SET genres= initcap(genres);
UPDATE raw_credits SET role = initcap(role);
UPDATE raw_credits SET name = initcap(name);

-- Trimming leading and trailing spaces

UPDATE raw_credits SET name = TRIM(name);
UPDATE raw_credits SET character = TRIM(character);
UPDATE raw_titles SET title = TRIM(title);
UPDATE raw_titles SET genres = TRIM(genres);


-- Replacing the Null Values

-- Setting the null values in character column to 'No information'
UPDATE raw_credits 
SET character = 'N/A' 
WHERE character IS NULL;

-- Setting the values in character column to 'Director' where role is Director
UPDATE raw_credits 
SET character = 'Director' 
WHERE role = 'Director';

-- Setting the null values in seasons to 0 which corresponds to Movies
UPDATE raw_titles 
SET seasons = 0 
WHERE seasons IS NULL;

-- Setting the null values in age_certification to 'Others'
UPDATE raw_titles 
SET age_certification = 'Others' 
WHERE age_certification IS NULL;

-- Setting the values with [] in genres column with 'N/A'
UPDATE raw_titles 
SET genres = 'N/A' 
WHERE genres = '[]';

-- Setting the values with [] in production_countries column with 'N/A'
UPDATE raw_titles 
SET production_countries = 'N/A' 
WHERE production_countries = '[]';

-- Removing the [ ] and ' ' from production_countries and genre columns

-- creating new 'country' and 'genre' column for cleaned versions

ALTER TABLE raw_titles ADD COLUMN country TEXT;
ALTER TABLE raw_titles ADD COLUMN genre TEXT;

UPDATE raw_titles 
SET country = SUBSTRING(production_countries, 2, (length(production_countries)-2)) 
WHERE id=id;

UPDATE raw_titles 
SET genre = SUBSTRING(genres, 2, (length(genres)-2)) 
WHERE id=id;

UPDATE raw_titles
SET genre = REPLACE(genre, '''', '')
WHERE genre LIKE '%''%';

UPDATE raw_titles
SET country = REPLACE(country, '''', '')
WHERE country LIKE '%''%';

-- inspecting titles with dates in their name

SELECT t.id, t.title, t.runtime,t.release_year, c.person_id, c.id, c.name, c.character, c.role
FROM raw_titles t 
LEFT JOIN raw_credits c
ON t.id=c.id
WHERE t.id IN ('tm197423','tm461427', 'tm348993','tm1011248');

-- Fixing unusual title names

SELECT title 
FROM raw_titles 
WHERE title ~ '^#' 
ORDER BY title;

UPDATE raw_titles 
SET title = LTRIM(title, '#') 
WHERE title ~ '^#';

-- Deleted the genres and production_countries columns which have been processed

ALTER TABLE raw_titles DROP COLUMN genres;
ALTER TABLE raw_titles DROP COLUMN production_countries;

-- Concatenating multiple characters of a person in the same movie with the same role

DROP TABLE IF EXISTS credits;

CREATE TABLE credits (
person_id INTEGER, 
id VARCHAR(20), 
name TEXT, 
role VARCHAR(8), 
character TEXT);

-- Looking for duplicates in credit column. this give 2 as the count which means that its for 
-- different roles(actor or director)

SELECT id, person_id, COUNT(*) AS count 
FROM credits 
GROUP BY id, person_id 
HAVING COUNT(*) >1 
ORDER BY COUNT(*) DESC 
LIMIT 10;

-- Creating new title table with cleaned columns

DROP TABLE IF EXISTS titles;
CREATE TABLE titles (LIKE raw_titles including all);

-- CHecking for null values and final touch up for some bad entries

SELECT * 
FROM titles 
WHERE title IS NULL 
OR type IS NULL 
OR age_certification IS NULL 
OR runtime = 0 
OR seasons IS NULL 
OR country IS NULL 
OR genre IS NULL 
OR type IS NULL 
OR imdb_score IS NULL 
OR imdb_votes IS NULL ;

SELECT * 
FROM raw_credits 
WHERE name IS NULL 
OR character IS NULL 
OR role IS NULL;

UPDATE titles SET genre = 'N/A' WHERE genre = '/';
UPDATE titles SET country = 'N/A' WHERE country = '/';
UPDATE credits SET character = 'N/A' WHERE character = '--';

-- Saving the tables into a cleaned csv

\copy titles to '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/cleaned/titles.csv' DELIMITER ',' CSV HEADER;

\copy credits to '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/cleaned/credits.csv' DELIMITER ',' CSV HEADER;

