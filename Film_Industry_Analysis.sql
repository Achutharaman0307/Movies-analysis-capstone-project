create database FilmIndustryAnalysis;
GO

use FilmIndustryAnalysis;
GO

-- See all records --

select * from films;

-- Delete Null Values in ID --

delete from films
where id is null;

-- Check Duplicate Movie id --

select id, count(*) AS duplicate_count from films
group by id
having count(*) > 1;

-- check all columns --

select count(*) as total_columns
from INFORMATION_SCHEMA.COLUMNS
where TABLE_NAME = 'films';

-- Check Null values in important columns --

select 
	count(*) as total_movies,
	sum(case when title is null then 1 else 0 end) as missings_titles,
	sum(case when budget is null then 1 else 0 end) as missing_budget,
	sum(case when revenue is null then 1 else 0 end) as missing_revenue,
	sum(case when avg_rating is null then 1 else 0 end) as missing_ratings
FROM dbo.films;


select id, title, release_date, primary_genre, budget, revenue, profit, avg_rating 
from dbo.films;

-- Unique Genres --

SELECT DISTINCT primary_genre
FROM films
WHERE primary_genre IS NOT NULL
ORDER BY primary_genre;

-- TOP 10 Movies greater then 5crore revenue --

SELECT TOP 10 title, budget, revenue, profit
FROM films
WHERE revenue > 50000000
ORDER BY revenue DESC;

-- Movies releases after 2000 --

SELECT count(id) AS total_movies, release_year
FROM films
WHERE release_year > 2000
GROUP BY release_year
ORDER BY release_year;

-- Movies are have ratings greater then 4 --

SELECT title, avg_rating, rating_count
FROM films
WHERE avg_rating > 4
ORDER BY avg_rating DESC;

-- Movies names in AVENGERS with the movies revenue--

SELECT title, release_year, revenue
FROM films
WHERE title LIKE '%Avengers%';

-- Movies with missing director name and movies count --

SELECT title, director_name
FROM films
WHERE director_name IS NULL;

SELECT COUNT(*) AS total_movies, director_name AS missing_name
FROM films
WHERE director_name IS NULL
GROUP BY director_name;

-- Movies count without collection --

SELECT COUNT(id) AS total_movies, revenue
FROM films
WHERE revenue = 0
GROUP BY revenue;

SELECT title, revenue
FROM films
WHERE revenue = 0;

-- Movies count with collection --

SELECT COUNT(id) AS total_movies
FROM films
WHERE collection_id IS NOT NULL;

SELECT title, collection_name
FROM films
WHERE collection_name IS NOT NULL;

-- Total Number of Movies --

SELECT COUNT(*) AS total_movies FROM films;

-- Total Budget and Revenue and Prodit --

SELECT 
	SUM(budget) AS total_budget, 
	SUM(revenue) AS total_revenue,
	SUM(profit) AS total_profit
FROM films;

-- Averagge Budget and Average Revenue and Average Profit --

SELECT
	AVG(CASE WHEN budget > 0 THEN budget END) AS avg_budget,
	AVG(CASE WHEN revenue > 0 THEN revenue END) AS avg_revenue,
	AVG(CASE WHEN profit > 0 THEN profit END) AS avg_profit
FROM films;

-- Mininum and Maximum Revenue --

SELECT 
	MIN(CASE WHEN revenue > 0 THEN revenue END) AS minimum_revenue,
	MAX(CASE WHEN revenue > 0 THEN revenue END) AS maximum_revenue
FROM films;

-- AVG Revenue by Genres --

SELECT primary_genre, COUNT(*) AS total_movies, AVG(revenue) as avg_revenue
FROM films 
WHERE primary_genre IS NOT NULL
GROUP BY primary_genre
ORDER BY AVG(revenue) DESC;

-- AVG Rating by Decades --

SELECT release_decade, AVG(avg_rating) AS average_rating
FROM films
WHERE release_decade IS NOT NULL
GROUP BY release_decade
ORDER BY average_rating DESC;

-- AVG Budget and Revenue by Decades --

SELECT release_decade, AVG(budget) AS avg_budget, AVG(revenue) AS avg_revenue
FROM films
WHERE release_decade IS NOT NULL
GROUP BY release_decade
ORDER BY avg_budget, avg_revenue DESC;

-- Movies count by Genre --

SELECT primary_genre, COUNT(*) AS total_movies
FROM films
WHERE primary_genre IS NOT NULL
GROUP BY primary_genre
ORDER BY total_movies DESC;

-- Total Revenue by Genre --

SELECT primary_genre, SUM(revenue) AS total_revenue
FROM films
WHERE primary_genre IS NOT NULL
GROUP BY primary_genre
ORDER BY total_revenue DESC;

-- Genres with more than 500 movies --

SELECT primary_genre, COUNT(*) AS total_movies
FROM films
WHERE primary_genre IS NOT NULL
GROUP BY primary_genre
HAVING COUNT(*) > 500
ORDER BY total_movies DESC;

-- Decades with more than 500 movies --

SELECT release_decade, COUNT(*) AS total_movies
FROM films
WHERE release_decade IS NOT NULL
GROUP BY release_decade
HAVING count(*) > 500
ORDER BY total_movies DESC;


-- COMMERCIAL PERFORMANCE
-- Q1.a)- Which are the highest-grossing films --

SELECT TOP 10 title, release_year, revenue
FROM films
WHERE revenue > 0
ORDER BY revenue DESC;

--Q1.b) - Which are the highest-profit films --

SELECT TOP 10 title, release_year, profit
FROM films
WHERE profit > 0
ORDER BY profit DESC;

-- Q2 - How does profitability (ROI) vary across films and across genres? --

SELECT primary_genre, COUNT(*) AS total_movies, AVG(profit) AS avg_profit, AVG(ROI) AS avg_ROI
FROM films
WHERE primary_genre IS NOT NULL
	AND profit IS NOT NULL
	AND ROI IS NOT NULL
GROUP BY primary_genre
ORDER BY avg_ROI DESC;


-- Audience Recenption --
-- Q1 -  What does the distribution of audience ratings look like? --

SELECT 
	CASE
		WHEN avg_rating < 1 THEN '0 - 1'
		WHEN avg_rating < 2 THEN '1 - 2'
		WHEN avg_rating < 3 THEN '2 - 3'
		WHEN avg_rating < 4 THEN '3 - 4'
		ELSE '4 - 5'
	END AS rating_range,
	COUNT(*) AS total_movies
FROM films
WHERE avg_rating IS NOT NULL
GROUP BY 
	CASE
		WHEN avg_rating < 1 THEN '0 - 1'
		WHEN avg_rating < 2 THEN '1 - 2'
		WHEN avg_rating < 3 THEN '2 - 3'
		WHEN avg_rating < 4 THEN '3 - 4'
		ELSE '4 - 5'
	END
ORDER BY rating_range;

-- Q2 - Which genres or eras are the best and worst rated? --

SELECT 
	primary_genre,
	AVG(avg_rating) AS avg_rating,
	COUNT(avg_rating) AS rated_movies
FROM films
WHERE primary_genre IS NOT NULL
GROUP BY primary_genre
HAVING COUNT(avg_rating) > 0
ORDER BY avg_rating DESC;


-- Genre and Marget Trends --
-- Q1 - How has the number of films released changed over the decades? --
-- Total movies in decades --

SELECT release_decade, COUNT(*) AS total_movies
FROM films
WHERE release_decade IS NOT NULL
GROUP BY release_decade
ORDER BY release_decade;

-- Movies releases in Decades --

SELECT release_decade, COUNT(*) as total_movies
FROM films
WHERE release_decade IS NOT NULL
	AND status = 'Released'
GROUP BY release_decade
ORDER BY release_decade;

-- Q2 - which genres earn the most? --

SELECT primary_genre, SUM(revenue) AS total_revenue, COUNT(id) AS total_movies
FROM films
WHERE primary_genre IS NOT NULL
	AND revenue > 0
GROUP BY primary_genre
ORDER BY total_revenue DESC;

-- Q3 - Is there a seasonal pattern in when films are released? --

SELECT COUNT(id) AS total_movies, 
CASE 
	WHEN release_month BETWEEN 1 AND 3 THEN 'First Quarter'
	WHEN release_month BETWEEN 4 AND 6 THEN 'Second Quarter' 
	WHEN release_month BETWEEN 7 AND 9 THEN 'Third Quarter'
	WHEN release_month BETWEEN 10 AND 12 THEN 'Fourth Quarter'
END AS quarterly_releases
FROM films
WHERE release_month IS NOT NULL
GROUP BY 
CASE 
	WHEN release_month BETWEEN 1 AND 3 THEN 'First Quarter'
	WHEN release_month BETWEEN 4 AND 6 THEN 'Second Quarter' 
	WHEN release_month BETWEEN 7 AND 9 THEN 'Third Quarter'
	WHEN release_month BETWEEN 10 AND 12 THEN 'Fourth Quarter'
END
ORDER BY quarterly_releases;


-- Budget & Risk --
-- Q1 - What share of Movies Profitable? --

SELECT 
	profitable_flog, 
	COUNT(*) As movies_count, 
	CAST(COUNT(*) * 100.0 / 
	SUM(COUNT(*)) OVER() 
	AS DECIMAl (10,2)
	) AS percentage
FROM films
WHERE profitable_flog IS NOT NULL
GROUP BY profitable_flog;

-- Q2 - How Strongly does Budget relate to Revenue? --

SELECT
    CORR_VALUE =
    (
        COUNT(*) * SUM(CAST(budget AS FLOAT) * CAST(revenue AS FLOAT))
        - SUM(CAST(budget AS FLOAT)) * SUM(CAST(revenue AS FLOAT))
    )
    /
    NULLIF(
        SQRT(
            (
                COUNT(*) * SUM(POWER(CAST(budget AS FLOAT), 2))
                - POWER(SUM(CAST(budget AS FLOAT)), 2)
            )
            *
            (
                COUNT(*) * SUM(POWER(CAST(revenue AS FLOAT), 2))
                - POWER(SUM(CAST(revenue AS FLOAT)), 2)
            )
        ),
        0
    )
FROM films
WHERE budget > 0
  AND revenue > 0;

-- Q3 - Do more expensive films tend to get better ratings? --

SELECT 
	CASE
		WHEN budget < 10000000 THEN 'Low Budget'
		WHEN budget < 50000000 THEN 'Medium Budget'
		ELSE 'High Budget'
	END AS budget_category,
	COUNT(*) AS total_movies,
	AVG(avg_rating) AS avg_rating
FROM films
WHERE budget > 0
	AND avg_rating IS NOT NULL
GROUP BY 
	CASE
		WHEN budget < 10000000 THEN 'Low Budget'
		WHEN budget < 50000000 THEN 'Medium Budget'
		ELSE 'High Budget'
	END
ORDER BY avg_rating DESC;
