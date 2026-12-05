SHOW VARIABLES LIKE 'local_infile';

USE ott_analysis;

DROP TABLE IF EXISTS ott_titles;

CREATE TABLE ott_titles (
    id VARCHAR(50),
    title TEXT,
    type VARCHAR(30),
    description TEXT,
    release_year INT,
    age_certification VARCHAR(50),
    runtime INT,
    genres TEXT,
    production_countries TEXT,
    seasons DECIMAL(6,2),
    imdb_id VARCHAR(30),
    imdb_score DECIMAL(4,2),
    imdb_votes BIGINT,
    tmdb_popularity DECIMAL(12,4),
    tmdb_score DECIMAL(4,2),
    platform VARCHAR(50)
);

LOAD DATA LOCAL INFILE 'C:/OTT Streaming analysis/ott_cleaned.csv'
INTO TABLE ott_titles
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM ott_titles;

SELECT * FROM ott_titles
LIMIT 10;

SELECT
    platform,
    COUNT(*) AS total_titles
FROM ott_titles
GROUP BY platform
ORDER BY total_titles DESC;

SELECT
    platform,
    type,
    COUNT(*) AS total
FROM ott_titles
GROUP BY platform, type
ORDER BY platform, total DESC;

SELECT
    title,
    platform,
    release_year,
    imdb_score
FROM ott_titles
WHERE type = 'MOVIE'
AND imdb_score IS NOT NULL
ORDER BY imdb_score DESC
LIMIT 10;

SELECT
    title,
    platform,
    release_year,
    seasons,
    imdb_score
FROM ott_titles
WHERE type = 'SHOW'
AND imdb_score IS NOT NULL
ORDER BY imdb_score DESC
LIMIT 10;

SELECT
    release_year,
    COUNT(*) AS total_titles
FROM ott_titles
GROUP BY release_year
ORDER BY release_year DESC;

SELECT
    release_year,
    COUNT(*) AS total_titles
FROM ott_titles
GROUP BY release_year
ORDER BY release_year DESC;

SELECT
    production_countries,
    COUNT(*) AS total_titles
FROM ott_titles
WHERE production_countries IS NOT NULL
GROUP BY production_countries
ORDER BY total_titles DESC
LIMIT 10;

SELECT
    platform,
    ROUND(AVG(runtime), 2) AS average_runtime
FROM ott_titles
WHERE type = 'MOVIE'
AND runtime > 0
GROUP BY platform
ORDER BY average_runtime DESC;

SELECT
    platform,
    title,
    ROUND(tmdb_popularity, 2) AS popularity
FROM ott_titles
WHERE tmdb_popularity IS NOT NULL
ORDER BY platform, tmdb_popularity DESC;

WITH ranked_titles AS (
    SELECT
        platform,
        title,
        type,
        imdb_score,
        ROW_NUMBER() OVER (
            PARTITION BY platform
            ORDER BY imdb_score DESC
        ) AS ranking
    FROM ott_titles
    WHERE imdb_score IS NOT NULL
)
SELECT
    platform,
    title,
    type,
    imdb_score,
    ranking
FROM ranked_titles
WHERE ranking <= 5
ORDER BY platform, ranking;

SELECT
    platform,
    type,
    ROUND(AVG(imdb_score), 2) AS average_rating,
    COUNT(*) AS total_titles
FROM ott_titles
WHERE imdb_score IS NOT NULL
GROUP BY platform, type
ORDER BY platform, average_rating DESC;

WITH popular_titles AS (
    SELECT
        platform,
        title,
        imdb_score,
        imdb_votes,
        ROW_NUMBER() OVER (
            PARTITION BY platform
            ORDER BY imdb_votes DESC
        ) AS ranking
    FROM ott_titles
    WHERE imdb_votes IS NOT NULL
)
SELECT
    platform,
    title,
    imdb_score,
    imdb_votes
FROM popular_titles
WHERE ranking <= 5
ORDER BY platform, imdb_votes DESC;

SELECT
    genres,
    COUNT(*) AS total_titles
FROM ott_titles
WHERE genres IS NOT NULL
GROUP BY genres
ORDER BY total_titles DESC
LIMIT 10;

SELECT
    platform,
    COUNT(*) AS indian_titles
FROM ott_titles
WHERE production_countries LIKE '%IN%'
GROUP BY platform
ORDER BY indian_titles DESC;

SELECT
    CONCAT(FLOOR(release_year / 10) * 10, 's') AS decade,
    COUNT(*) AS total_titles
FROM ott_titles
WHERE release_year IS NOT NULL
GROUP BY CONCAT(FLOOR(release_year / 10) * 10, 's')
ORDER BY MIN(release_year);

SELECT
    type,
    ROUND(AVG(runtime), 2) AS average_runtime,
    MIN(runtime) AS minimum_runtime,
    MAX(runtime) AS maximum_runtime
FROM ott_titles
WHERE runtime > 0
GROUP BY type;

SELECT
    platform,
    ROUND(AVG(imdb_score), 2) AS average_rating,
    RANK() OVER (
        ORDER BY AVG(imdb_score) DESC
    ) AS platform_rank
FROM ott_titles
WHERE imdb_score IS NOT NULL
GROUP BY platform;

SELECT
    platform,
    COUNT(*) AS total_titles,

    SUM(CASE
        WHEN type = 'MOVIE' THEN 1
        ELSE 0
    END) AS total_movies,

    SUM(CASE
        WHEN type = 'SHOW' THEN 1
        ELSE 0
    END) AS total_shows,

    ROUND(AVG(imdb_score), 2) AS average_imdb_rating,

    ROUND(AVG(tmdb_score), 2) AS average_tmdb_rating,

    ROUND(AVG(runtime), 2) AS average_runtime

FROM ott_titles
GROUP BY platform
ORDER BY total_titles DESC;