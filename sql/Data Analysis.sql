-- 1. Total number of shows 

SELECT 
  COUNT(*) 
FROM 
  show;
  
-- 2. number of content per type (movie/show)

WITH total_count AS
(
SELECT COUNT(*) AS total_content 
FROM show 
)
SELECT t.type, COUNT(s.type_id) AS frequency, 
CONCAT(ROUND(COUNT(s.type_id)::NUMERIC / (SELECT total_content FROM total_count),2) * 100, ' %')  AS percentage_frequency 
FROM show s 
JOIN type t ON t.id = s.type_id 
GROUP BY t.type
;

-- 3. movie/shows released in each year

SELECT 
  release_year AS year, 
SUM(CASE WHEN type_id = 1 THEN 1 ELSE 0 END) AS num_movies, 
SUM(CASE WHEN type_id = 2 THEN 1 ELSE 0 END) AS num_shows 
FROM 
  show 
GROUP BY 
  release_year 
ORDER BY 
  year;
  
-- 4. top 10 years with released contents(movie/shows)

SELECT 
  release_year AS year, 
  COUNT(show_id) AS num_content 
FROM 
  show 
GROUP BY 
  release_year 
ORDER BY 
  COUNT(show_id) DESC
LIMIT 10;

-- 5. contents released in each decade

WITH decade AS (
SELECT title, FLOOR((release_year - 1950) / 10) AS decade
FROM show
WHERE release_year BETWEEN 1953 AND 2022 
GROUP BY title, FLOOR((release_year - 1950) / 10)
)
SELECT decade,
CASE WHEN decade = 0 THEN '1950-1960'
	 WHEN decade = 1 THEN '1961-1970'
	 WHEN decade = 2 THEN '1971-1980'
	 WHEN decade = 3 THEN '1981-1990'
	 WHEN decade = 4 THEN '1991-2000'
	 WHEN decade = 5 THEN '2001-2010'
	 WHEN decade = 6 THEN '2011-2020'
	 WHEN decade = 7 THEN '2021-2030'
END range_of_years,
COUNT(title) AS num_content
FROM decade
GROUP BY decade
ORDER BY decade ASC;

-- 6. Top genres of movies and TV shows on Netflix

-- Top 5 genres for movies

SELECT 
  g.genre, 
  COUNT(DISTINCT sg.show_id) AS num_movie 
FROM 
  show_genre sg
JOIN 
  genre g ON g.id = sg.genre_id 
JOIN 
  show s ON s.show_id = sg.show_id
WHERE 
  s.type_id = 1
GROUP BY 
  g.genre
ORDER BY 
  COUNT(DISTINCT sg.show_id) DESC
LIMIT 5;


-- Top 5 genres for shows

SELECT 
  g.genre, 
  COUNT(DISTINCT sg.show_id) AS num_show 
FROM 
  show_genre sg
JOIN 
  genre g ON g.id = sg.genre_id 
JOIN 
  show s ON s.show_id = sg.show_id
WHERE 
  s.type_id = 2
GROUP BY 
  g.genre
ORDER BY 
  COUNT(DISTINCT sg.show_id) DESC
LIMIT 5;

-- 7. Which country produces the most movies and TV shows on Netflix?

-- Top 10 countries producing movies

SELECT c.country_name, 
    COUNT( DISTINCT sc.show_id) AS num_movie 
FROM 
    show_country sc 
JOIN 
    show s ON s.show_id = sc.show_id 
JOIN 
    country c ON c.id = sc.country_id 
WHERE 
    s.type_id = 1 
GROUP BY  
    c.country_name 
ORDER BY  
    COUNT(sc.show_id) DESC 
LIMIT 10;

-- Top 10 countries producing shows

SELECT c.country_name, 
    COUNT( DISTINCT sc.show_id) AS num_show 
FROM 
    show_country sc 
JOIN  
    show s ON s.show_id = sc.show_id 
JOIN 
    country c ON c.id = sc.country_id 
WHERE 
    s.type_id = 2 
GROUP BY 
    c.country_name 
ORDER BY  
    COUNT(sc.show_id) DESC 
LIMIT 10;

-- content released by top 10 country

WITH top10 AS (
    SELECT 
        c.id, 
        c.country_name
    FROM show_country sc
    JOIN show s 
        ON s.show_id = sc.show_id
    JOIN country c 
        ON c.id = sc.country_id
    WHERE s.type_id = 2
    GROUP BY c.id, c.country_name
    ORDER BY COUNT(DISTINCT sc.show_id) DESC
    LIMIT 10
)
SELECT
    t.country_name,
    COUNT(*) FILTER (WHERE s.type_id = 1) AS num_movies,
    COUNT(*) FILTER (WHERE s.type_id = 2) AS num_shows
FROM top10 t
JOIN show_country sc 
    ON sc.country_id = t.id
JOIN show s 
    ON s.show_id = sc.show_id
GROUP BY t.country_name
ORDER BY num_shows DESC;


-- 8. descriptive statistics for imdb score, imdb votes and runtime of shows.

-- imdb_score

CREATE INDEX idx_imdb_score ON show(imdb_score);

SELECT 
     ROUND(AVG(imdb_score)::NUMERIC, 4) AS avg_imdb_score,
     ROUND(MIN(imdb_score)::NUMERIC, 4) AS min_imdb_score,
     ROUND(MAX(imdb_score)::NUMERIC, 4) AS max_imdb_score,
     ROUND(VARIANCE(imdb_score)::NUMERIC, 4) AS variance_imdb_score,
     ROUND(STDDEV(imdb_score)::NUMERIC, 4) AS std_dev_imdb_score
FROM 
    show;

-- imdb_votes

CREATE INDEX idx_imbd_votes ON show(imdb_votes);

SELECT 
    ROUND(AVG(imdb_votes)::NUMERIC, 4) AS avg_imdb_votes,
    ROUND(MIN(imdb_votes)::NUMERIC, 4) AS min_imdb_votes,
    ROUND(MAX(imdb_votes)::NUMERIC, 4) AS max_imdb_votes,
    ROUND(VARIANCE(imdb_votes)::NUMERIC, 4) AS variance_imdb_votes,
    ROUND(STDDEV(imdb_votes)::NUMERIC, 4) AS std_dev_imdb_votes
FROM 
    show;


-- runtime

CREATE INDEX idx_runtime ON show(runtime);

SELECT 
    ROUND(AVG(runtime)::NUMERIC, 2) AS avg_runtime,
    ROUND(MIN(runtime)::NUMERIC, 2) AS min_runtime,
    ROUND(MAX(runtime)::NUMERIC, 2) AS max_runtime,
    ROUND(VARIANCE(runtime)::NUMERIC, 2) AS variance_runtime,
    ROUND(STDDEV(runtime)::NUMERIC, 2) AS std_dev_runtime
FROM 
    show;
    
    
-- 9. shows/movies are of longest and shortest runtime?

WITH max_runtime AS (
SELECT 
    MAX(runtime) AS max_runtime 
FROM 
    show 
)
SELECT 
    title, runtime 
FROM 
    show 
WHERE 
    runtime = (SELECT max_runtime FROM max_runtime);


WITH min_runtime AS (
SELECT 
    MIN(runtime) AS min_runtime 
FROM 
    show 
)
SELECT 
    title, runtime 
FROM 
    show 
WHERE 
    runtime = (SELECT min_runtime FROM min_runtime);
    
-- 10. distribution of seasons for tv series

SELECT seasons, 
    COUNT(*) AS num_shows 
FROM 
    show 
WHERE 
    type_id = 2 
GROUP BY 
    seasons 
ORDER BY 
     COUNT(*) DESC;
     
-- 11. top-rated movies and shows on Netflix

SELECT 
    title AS movie,
    imdb_score, 
    imdb_votes 
FROM 
    show 
WHERE 
    type_id = 1 
ORDER BY 
    imdb_score DESC 
LIMIT 10;

SELECT 
    title AS show,
    imdb_score, 
    imdb_votes 
FROM 
    show 
WHERE 
    type_id = 2 
ORDER BY 
    imdb_score DESC 
LIMIT 10;

-- 12. popular certifications on Netflix

WITH certification_description AS (
    SELECT age_certification, 
           CASE age_certification 
               WHEN 'G' THEN 'All Ages' 
               WHEN 'PG' THEN 'Some Parental Guidance' 
               WHEN 'PG-13' THEN 'Teens 13+ (Parental Caution)' 
               WHEN 'R' THEN 'Adults (17+) or Accompanied by Parent'  
               WHEN 'NC-17' THEN 'Strictly Adults 18+' 
               WHEN 'TV-14' THEN 'Teens 14+ (Parental Guidance)' 
               WHEN 'TV-G' THEN 'Suitable for General TV Audience' 
               WHEN 'TV-MA' THEN 'Mature Audience Only' 
               WHEN 'TV-PG' THEN 'Parental Guidance for TV Content' 
               WHEN 'TV-Y' THEN 'Young Children (6 and under)' 
               WHEN 'TV-Y7' THEN 'Children 7+' 
               WHEN 'Others' THEN 'Not Rated / Unknown' 
           END certification_description 
    FROM age_certification 
),
num_content AS (
    SELECT ac.age_certification, 
           COUNT(s.title) AS num_content 
    FROM show s
    JOIN age_certification ac 
      ON ac.id = s.certification_id 
    GROUP BY ac.age_certification
)
SELECT 
    n.age_certification, 
    d.certification_description, 
    n.num_content 
FROM num_content n
JOIN certification_description d 
  ON d.age_certification = n.age_certification
ORDER BY n.num_content DESC;

-- 13. Which actor has most films/series on Netflix?

SELECT a.name AS actor, 
	COUNT(sa.show_id) AS number_of_contents
FROM 
	show_actor sa 
JOIN 
	actor a ON a.person_id = sa.actor_id 
GROUP BY 
	a.name 
ORDER BY 
	COUNT(sa.show_id) DESC 
LIMIT 10;


-- 14. List Top 10 Directors with number of shows/movies directed.

SELECT d.name AS director, 
	COUNT(sd.show_id) AS number_of_contents 
FROM 	
	show_director sd 
JOIN  
	director d ON d.person_id = sd.director_id 
GROUP BY 
	d.name 
ORDER BY 
	COUNT(sd.show_id) DESC 
LIMIT 10;


-- 15. Categorize the contents in 3 parts (Short, Medium and Long) in terms of duration and give their respective percentage frequency.


WITH total_count AS
(
SELECT 
    COUNT(*) AS total_content
FROM 
    show
)
,
duration AS
(SELECT title,
       runtime,
       CASE WHEN runtime> 0 AND runtime <= 60 THEN 'Short'
       WHEN runtime > 60 AND runtime <= 120 THEN 'Medium'
       WHEN runtime> 120 THEN 'Long'
       END duration
FROM 
    show
ORDER BY 
    title
)
SELECT 
    d.duration, 
    COUNT(d.title)  AS frequency,
    CONCAT(ROUND(COUNT(d.title)::NUMERIC / (SELECT total_content FROM total_count), 2)*100, ' %') AS relative_frequency
FROM 
    show s
JOIN 
    duration d ON d.title = s.title
GROUP BY 
    d.duration;
    
-- 16. catagorizing shows w.r.t imdb scores

WITH rating AS (
    SELECT 
        title, 
        imdb_score,
        CASE 
            WHEN imdb_score IS NULL THEN 'No Rating Available'
            WHEN imdb_score >= 8.0 THEN 'High Quality'
            WHEN imdb_score >= 5.0 AND imdb_score < 8.0 THEN 'Average Quality'
            WHEN imdb_score > 0 AND imdb_score < 5.0 THEN 'Low Quality'
            ELSE 'Unrated or Invalid Score'
        END AS rating_category
    FROM show
)
SELECT 
    rating_category, 
    COUNT(title) AS num_content
FROM rating
GROUP BY rating_category
ORDER BY num_content DESC;

-- 17. percentage frequency of genre?

WITH total_count AS
(
SELECT COUNT(*) AS total_content
FROM show
)
SELECT 
	g.genre, 
	COUNT(s.show_id) AS frequency,
	CONCAT(ROUND(COUNT(s.show_id)::NUMERIC / (SELECT total_content FROM total_count), 2)*100, ' %') AS relative_frequency
FROM 
	show_genre sg
JOIN 
	show s ON s.show_id = sg.show_id
JOIN 
	genre g ON g.id = sg.genre_id
GROUP BY 
	g.genre
ORDER BY 
	COUNT(s.show_id) DESC;
	
-- 18. Calculate the number of shows with runtime greater than the average duration.

WITH avg_runtime AS (
SELECT ROUND(AVG(runtime),2) AS avg_runtime
FROM show
)
SELECT COUNT(*) AS num_content
FROM show 
WHERE runtime > (SELECT avg_runtime FROM avg_runtime)
;

-- 19. Calculate the number of contents with imdb_score greater than average imdb_score.

WITH avg_imdb_score AS (
SELECT AVG(imdb_score) AS avg_imdb_score
FROM show
)
SELECT COUNT(*) AS num_content
FROM show
WHERE imdb_score > (SELECT avg_imdb_score FROM avg_imdb_score)
;