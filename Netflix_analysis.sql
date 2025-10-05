show databases;
use netflix_db;
show tables;
desc netflix;
select*from netflix;
SELECT COUNT(*) as total_content FROM netflix;

-- 15 Business Problems & Solutions

-- 1. Count the number of Movies vs TV Shows
select type1,count(*) as total_content from netflix group by type1;

-- 2. Find the most common rating for movies and TV shows
select
type1,
rating
from netflix;
-- now finding for each category
select
type1,
rating
from 
(select type1,
rating, 
count(*),
rank() over(partition by type1 order by count(*) desc)as ranking 
from netflix 
group by type1, rating )
as t1
where ranking=1;


-- 3. List all movies released in a specific year (e.g., 2020)
-- filter 2020
-- movies
select*from netflix
where
type1='Movie'
AND
release_year=2020;

-- 4. Find the top 5 countries with the most content on Netflix
SELECT TRIM(SUBSTRING_INDEX(country, ',', 1)) AS country_name,
       COUNT(show_id) AS total_content
FROM netflix
WHERE country IS NOT NULL
GROUP BY country_name
ORDER BY total_content DESC
LIMIT 5;

-- 5. Identify the longest movie
select*from netflix
where type1='Movie'
and
duration=(select max(duration)from netflix);

-- 6. Find content added in the last 5 years
SELECT *FROM netflix
WHERE STR_TO_DATE(date_added, '%M %d, %Y') >= DATE_SUB(CURDATE(), INTERVAL 5 YEAR);


-- 7. Find all the movies/TV shows by director 'Rajiv Chilaka'!
SELECT*FROM netflix
WHERE director like '%Rajiv Chilaka%';



-- 8. List all TV shows with more than 5 seasons
 SELECT *
FROM netflix
WHERE type1 = 'TV Show'
  AND CAST(SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED) > 5;   
    
    
-- 9. Count the number of content items in each genre
SELECT 
    TRIM(SUBSTRING_INDEX(listed_in, ',', 1)) AS genre,
	COUNT(*) as total_content
FROM netflix
GROUP BY 1


-- 10.Find each year and the average numbers of content release in India on netflix. 
-- return top 5 year with highest avg content release
	SELECT 
    release_year,
    COUNT(show_id) AS total_release,
    ROUND(
        COUNT(show_id)::numeric /
        (SELECT COUNT(show_id) FROM netflix WHERE country = 'India')::numeric * 100,
        2
    ) AS avg_release
FROM netflix
WHERE country = 'India'
GROUP BY release_year
ORDER BY avg_release DESC
LIMIT 5;


-- 11. List all movies that are documentaries
SELECT * FROM netflix
WHERE listed_in LIKE '%Documentaries'

-- 12. Find all content without a director
SELECT * FROM netflix
WHERE director IS NULL


-- 13. Find how many movies actor 'Salman Khan' appeared in last 10 years!
SELECT * FROM netflix
WHERE 
	cast_in_movie LIKE '%Salman Khan%'
	AND 
	release_year > EXTRACT(YEAR FROM CURRENT_DATE) - 10
    
    
-- 14. Find the top 10 actors who have appeared in the highest number of movies produced in India.
SELECT 
  TRIM(j.actor) AS actor,
  COUNT(*) AS total_appearances
FROM netflix
JOIN JSON_TABLE(
  CONCAT('["', REPLACE(cast_in_movie, ',', '","'), '"]'),
  '$[*]' COLUMNS(actor VARCHAR(255) PATH '$')
) AS j
  ON TRUE
WHERE country = 'India'
GROUP BY actor
ORDER BY total_appearances DESC
LIMIT 10;



-- 15:
-- Categorize the content based on the presence of the keywords 'kill' and 'violence' in 
-- the description field. Label content containing these keywords as 'Bad' and all other 
-- content as 'Good'. Count how many items fall into each category.
SELECT 
    category,
    type1,
    COUNT(*) AS content_count
FROM (
    SELECT 
        *,
        CASE 
            WHEN LOWER(descriptions) LIKE '%kill%' 
              OR LOWER(descriptions) LIKE '%violence%' THEN 'Bad'
            ELSE 'Good'
        END AS category
    FROM netflix
) AS categorized_content
GROUP BY category, type1
ORDER BY type1;
