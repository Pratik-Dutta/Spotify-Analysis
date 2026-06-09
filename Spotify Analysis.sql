--Advanced SQL Project - Sportify Praject
-- create table
DROP TABLE IF EXISTS spotify;
CREATE TABLE spotify (
    artist VARCHAR(255),
    track VARCHAR(255),
    album VARCHAR(255),
    album_type VARCHAR(50),
    danceability FLOAT,
    energy FLOAT,
    loudness FLOAT,
    speechiness FLOAT,
    acousticness FLOAT,
    instrumentalness FLOAT,
    liveness FLOAT,
    valence FLOAT,
    tempo FLOAT,
    duration_min FLOAT,
    title VARCHAR(255),
    channel VARCHAR(255),
    views FLOAT,
    likes BIGINT,
    comments BIGINT,
    licensed BOOLEAN,
    official_video BOOLEAN,
    stream BIGINT,
    energy_liveness FLOAT,
    most_played_on VARCHAR(50)
);

SELECT COUNT(*) FROM public.spotify;

SELECT COUNT (DISTINCT artist) FROM spotify;

SELECT COUNT (DISTINCT album) FROM spotify;

SELECT DISTINCT album_type FROM spotify;

SELECT MAX(duration_min) FROM spotify;

SELECT MIN(duration_min) FROM spotify;

SELECT * FROM spotify
WHERE duration_min = 0;

DELETE FROM spotify
WHERE duration_min = 0;
SELECT * FROM spotify
WHERE duration_min = 0;

SELECT DISTINCT channel FROM spotify;

SELECT DISTINCT most_played_on FROM spotify;

/*
-- -----------------------------
--Data Analysis - Easy Category
-- -----------------------------
Retrieve the names of all tracks that have more than 1 billion streams.
List all albums along with their respective artists.
Get the total number of comments for tracks where licensed = TRUE.
Find all tracks that belong to the album type single.
Count the total number of tracks by each artist.
*/
--Q.1) Retrieve the names of all tracks that have more than 1 billion streams.
SELECT * FROM spotify
WHERE stream > 1000000000;

--Q.2) List all albums along with their respective artists.
SELECT DISTINCT album, artist FROM spotify;

SELECT DISTINCT album, artist FROM spotify
ORDER BY 1;

SELECT DISTINCT album FROM spotify
ORDER BY 1;

--Q.3) Get the total number of comments for tracks where licensed = TRUE.
SELECT DISTINCT licensed FROM spotify;

SELECT * FROM public.spotify
WHERE licensed = 'true';

SELECT 
SUM(comments) as total_comments
FROM spotify
WHERE Licensed = 'true';

--Q.4) Find all tracks that belong to the album type single.
SELECT * FROM spotify
WHERE album_type = 'single';

SELECT * FROM spotify
WHERE album_type ILIKE 'single';

--Q.5) Count the total number of tracks by each artist.
SELECT
artist,
COUNT(*) as total_no_songs
FROM spotify
GROUP BY artist
ORDER BY 2 DESC;

SELECT
artist, 
COUNT(*) AS total_no_songs
FROM spotify
GROUP BY artist
ORDER BY 2 ASC;


--Q.6) Calculate the average danceability of tracks in each album.
SELECT 
  album,
  AVG(danceability) AS avg_danceability
FROM spotify
GROUP BY 1;


SELECT 
    album,
    AVG(danceability) AS avg_danceability
FROM spotify
GROUP BY album
ORDER BY avg_danceability DESC;

--Q.7) Find the top 5 tracks with the highest energy values.

SELECT 
   track,
   AVG(energy) AS avg_energy
FROM spotify
GROUP BY 1;

SELECT 
    track,
    AVG(energy) AS avg_energy
FROM spotify
GROUP BY track
ORDER BY avg_energy DESC
LIMIT 5;

SELECT 
    track,
    MAX(energy) AS avg_energy
FROM spotify
GROUP BY track
ORDER BY avg_energy DESC
LIMIT 5;

--Q.8) List all tracks along with their views and likes where official_video = TRUE.
SELECT 
    track,
    SUM(views) AS total_views,
    SUM(likes) AS total_likes
FROM spotify
GROUP BY 1;

SELECT 
    track,
	SUM(views) AS total_views,
	SUM(likes) AS total_likes
FROM spotify
WHERE official_video = 'true'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;

--Q.9) For each album, calculate the total views of all associated tracks.
SELECT 
  album,
  track,
  SUM(views)
FROM spotify
GROUP BY 1,2
ORDER BY 3 DESC;


--Q.10)Retrieve the track names that have been streamed on Spotify more than YouTube.
SELECT 
  track,
  most_played_on,
  stream AS streamed_on_youtube,
  stream AS streamed_on_spotify
FROM spotify;

SELECT
  track,
  SUM(CASE WHEN most_played_on = 'Youtube' THEN stream END) AS streamed_on_youtube,
  SUM(CASE WHEN most_played_on = 'spotify' THEN stream END) AS streamed_on_sportify
FROM spotify
GROUP BY 1;

SELECT * FROM
(SELECT 
  track,
  COALESCE(SUM(CASE WHEN most_played_on = 'Youtube' THEN stream END),0) AS streamed_on_youtube,
  COALESCE(SUM(CASE WHEN most_played_on = 'spotify' THEN stream END),0) AS streamed_on_spotify
FROM spotify
GROUP BY 1
) AS t1
WHERE
  streamed_on_spotify > streamed_on_youtube
  AND
  streamed_on_youtube <> 0;


--Q.11) Find the top 3 most-viewed tracks for each artist using window functions.
--each artists and total view for each track
--track with highest view for each artist (we need top)
--dense rank
--cte and filder rank <=3

WITH ranking_artist
AS
(SELECT
  artist,
  track,
  SUM(views) AS total_view,
  DENSE_RANK() OVER(PARTITION BY artist ORDER BY SUM(views) DESC) AS rank
FROM spotify
GROUP BY 1,2
ORDER BY 1,3 DESC
)
SELECT * FROM ranking_artist
WHERE rank <= 3;


--Q.12) Write a query to find tracks where the liveness score is above the average.
SELECT
  track,
  artist,
  liveness
FROM spotify
WHERE liveness > (SELECT AVG(liveness) FROM spotify);
--WHERE liveness > 0.19
--SELECT AVG(liveness) FROM spotify;


--Q.13) Use a WITH clause to calculate the difference between the highest and lowest energy values for tracks in each album.
WITH cte
AS
(SELECT 
	album,
	MAX(energy) as highest_energy,
	MIN(energy) as lowest_energy
FROM spotify
GROUP BY 1
)
SELECT 
	album,
	highest_energy - lowest_energy as energy_diff
FROM cte
ORDER BY 2 DESC;

--Q.14) Find tracks where the energy-to-liveness ratio is greater than 1.2.
SELECT 
  track,
  energy,
  liveness,
  energy / liveness AS energy_liveness_ratio
FROM spotify
WHERE liveness > 0
AND energy / liveness > 1.2
ORDER BY energy_liveness_ratio DESC;


SELECT *
FROM (
  SELECT track, energy, liveness,
         energy / liveness AS energy_liveness_ratio
  FROM spotify
  WHERE  liveness > 0
) t
WHERE energy_liveness_ratio > 1.2
ORDER BY energy_liveness_ratio DESC;
--Q.15) Calculate the cumulative sum of likes for tracks ordered by the number of views, using window functions.
SELECT
    track,
    views,
    likes,
    SUM(likes) OVER (
        ORDER BY views
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_likes
FROM spotify
ORDER BY views;


SELECT
    track,
    artist,
    views,
    likes,
    SUM(likes) OVER (
        PARTITION BY artist
        ORDER BY views
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_likes_per_artist
FROM spotify
ORDER BY artist, views;