
-- 1) Total shows
\COPY (SELECT COUNT(*) AS total_shows FROM show) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/total_shows.csv' CSV HEADER;

-- 2) Content by type (share included)
\COPY (SELECT t.type, COUNT(*) AS count_content, COUNT(*)::numeric / SUM(COUNT(*)) OVER () AS pct_of_total FROM show s JOIN type t ON t.id = s.type_id GROUP BY t.type ORDER BY count_content DESC) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/content_by_type.csv' CSV HEADER;

-- 3) Movies vs Shows by year (trend)
\COPY (SELECT s.release_year AS year, COUNT(*) FILTER (WHERE t.type = 'MOVIE') AS num_movies, COUNT(*) FILTER (WHERE t.type = 'SHOW') AS num_shows FROM show s JOIN type t ON t.id = s.type_id GROUP BY s.release_year ORDER BY year) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/movies_vs_shows_by_year.csv' CSV HEADER;

-- 4) Decade distribution (1953–2022)
\COPY (SELECT ((release_year / 10) * 10)::int AS decade_start, (((release_year / 10) * 10) + 9)::int AS decade_end, COUNT(*) AS num_content FROM show WHERE release_year BETWEEN 1953 AND 2022 GROUP BY 1,2 ORDER BY 1) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/decade_distribution.csv' CSV HEADER;

-- 5) Top genres for MOVIE
\COPY (SELECT g.genre, COUNT(DISTINCT sg.show_id) AS num_movies FROM show_genre sg JOIN show s ON s.show_id = sg.show_id JOIN type t ON t.id = s.type_id JOIN genre g ON g.id = sg.genre_id WHERE t.type = 'MOVIE' GROUP BY g.genre ORDER BY num_movies DESC) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/top_genres_movies.csv' CSV HEADER;

-- 6) Top genres for SHOW
\COPY (SELECT g.genre, COUNT(DISTINCT sg.show_id) AS num_shows FROM show_genre sg JOIN show s ON s.show_id = sg.show_id JOIN type t ON t.id = s.type_id JOIN genre g ON g.id = sg.genre_id WHERE t.type = 'SHOW' GROUP BY g.genre ORDER BY num_shows DESC) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/top_genres_shows.csv' CSV HEADER;

-- 7) Content by country (movies & shows)
\COPY (SELECT c.country_name, COUNT(DISTINCT s.show_id) FILTER (WHERE t.type = 'MOVIE') AS num_movies, COUNT(DISTINCT s.show_id) FILTER (WHERE t.type = 'SHOW') AS num_shows FROM show_country sc JOIN country c ON c.id = sc.country_id JOIN show s ON s.show_id = sc.show_id JOIN type t ON t.id = s.type_id GROUP BY c.country_name ORDER BY (COUNT(DISTINCT s.show_id)) DESC) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/content_by_country.csv' CSV HEADER;

-- 8) Top 10 countries by # of SHOWS
\COPY (WITH top10 AS (SELECT c.id, c.country_name FROM show_country sc JOIN show s ON s.show_id = sc.show_id JOIN country c ON c.id = sc.country_id WHERE s.type_id = 2 GROUP BY c.id, c.country_name ORDER BY COUNT(DISTINCT sc.show_id) DESC LIMIT 10) SELECT t.country_name, COUNT(DISTINCT s.show_id) FILTER (WHERE s.type_id = 1) AS num_movies, COUNT(DISTINCT s.show_id) FILTER (WHERE s.type_id = 2) AS num_shows FROM top10 t JOIN show_country sc ON sc.country_id = t.id JOIN show s ON s.show_id = sc.show_id GROUP BY t.country_name ORDER BY num_shows DESC) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/top10_countries_shows.csv' CSV HEADER;

-- 9) Certification popularity (with readable descriptions)
\COPY (WITH d AS (SELECT age_certification, CASE age_certification WHEN 'G' THEN 'All Ages' WHEN 'PG' THEN 'Some Parental Guidance' WHEN 'PG-13' THEN 'Teens 13+ (Parental Caution)' WHEN 'R' THEN 'Adults 17+ or with Parent' WHEN 'NC-17' THEN 'Adults 18+ Only' WHEN 'TV-14' THEN 'Teens 14+ (Parental Guidance)' WHEN 'TV-G' THEN 'General TV Audience' WHEN 'TV-MA' THEN 'Mature Audience Only' WHEN 'TV-PG' THEN 'TV Parental Guidance' WHEN 'TV-Y' THEN 'Children ≤6' WHEN 'TV-Y7' THEN 'Children 7+' ELSE 'Not Rated / Unknown' END AS certification_description FROM age_certification), c AS (SELECT ac.age_certification, COUNT(*) AS num_content FROM show s JOIN age_certification ac ON ac.id = s.certification_id GROUP BY ac.age_certification) SELECT c.age_certification, d.certification_description, c.num_content FROM c LEFT JOIN d ON d.age_certification = c.age_certification ORDER BY c.num_content DESC) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/certification_popularity.csv' CSV HEADER;

-- 10) Runtime buckets
\COPY (SELECT CASE WHEN runtime > 0 AND runtime <= 60 THEN 'Short' WHEN runtime > 60 AND runtime <= 120 THEN 'Medium' WHEN runtime > 120 THEN 'Long' ELSE 'Unknown' END AS duration_bucket, COUNT(*) AS frequency FROM show GROUP BY 1 ORDER BY frequency DESC) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/runtime_buckets.csv' CSV HEADER;

-- 11) IMDb rating buckets (3 buckets)
\COPY (SELECT CASE WHEN imdb_score IS NULL THEN 'No Rating' WHEN imdb_score >= 8.0 THEN 'High Quality' WHEN imdb_score >= 5.0 AND imdb_score < 8.0 THEN 'Average Quality' WHEN imdb_score > 0.0 AND imdb_score < 5.0 THEN 'Low Quality' ELSE 'Invalid' END AS rating_category, COUNT(*) AS num_content FROM show GROUP BY 1 ORDER BY num_content DESC) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/imdb_rating_buckets.csv' CSV HEADER;

-- 12) Descriptive stats — IMDb score
\COPY (SELECT ROUND(AVG(imdb_score)::numeric, 4) AS avg_score, ROUND(MIN(imdb_score)::numeric, 4) AS min_score, ROUND(MAX(imdb_score)::numeric, 4) AS max_score, ROUND(VARIANCE(imdb_score)::numeric, 4) AS var_score, ROUND(STDDEV(imdb_score)::numeric, 4) AS sd_score, COUNT(imdb_score) AS non_null_rows FROM show) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/imdb_score_stats.csv' CSV HEADER;

-- 13) Descriptive stats — IMDb votes
\COPY (SELECT ROUND(AVG(imdb_votes)::numeric, 2) AS avg_votes, MIN(imdb_votes) AS min_votes, MAX(imdb_votes) AS max_votes, ROUND(VARIANCE(imdb_votes)::numeric, 2) AS var_votes, ROUND(STDDEV(imdb_votes)::numeric, 2) AS sd_votes, COUNT(imdb_votes) AS non_null_rows FROM show) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/imdb_votes_stats.csv' CSV HEADER;

-- 14) Descriptive stats — runtime
\COPY (SELECT ROUND(AVG(runtime)::numeric, 2) AS avg_runtime, MIN(runtime) AS min_runtime, MAX(runtime) AS max_runtime, ROUND(VARIANCE(runtime)::numeric, 2) AS var_runtime, ROUND(STDDEV(runtime)::numeric, 2) AS sd_runtime, COUNT(runtime) AS non_null_rows FROM show) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/runtime_stats.csv' CSV HEADER;

-- 15) Above-average runtime (KPI)
\COPY (WITH a AS (SELECT AVG(runtime) AS avg_rt FROM show) SELECT COUNT(*) AS num_above_avg_runtime FROM show WHERE runtime > (SELECT avg_rt FROM a)) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/above_avg_runtime.csv' CSV HEADER;

-- 16) Above-average IMDb score (KPI)
\COPY (WITH a AS (SELECT AVG(imdb_score) AS avg_score FROM show) SELECT COUNT(*) AS num_above_avg_score FROM show WHERE imdb_score > (SELECT avg_score FROM a)) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/above_avg_imdb.csv' CSV HEADER;

-- 17) Raw IMDb scores (for histogram)
\COPY (SELECT imdb_score FROM show WHERE imdb_score IS NOT NULL) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/imdb_scores_raw.csv' CSV HEADER;

-- 18) Runtime vs IMDb score (scatter)
\COPY (SELECT runtime, imdb_score FROM show WHERE runtime IS NOT NULL AND imdb_score IS NOT NULL) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/runtime_vs_score.csv' CSV HEADER;

-- 19) Year × Type matrix (heatmap)
\COPY (SELECT s.release_year AS year, t.type, COUNT(*) AS count_content FROM show s JOIN type t ON t.id = s.type_id GROUP BY s.release_year, t.type ORDER BY s.release_year, t.type) TO '/Users/tanzimbinsaleh/Downloads/netflix-analysis/data/exports/year_type_matrix.csv' CSV HEADER;

