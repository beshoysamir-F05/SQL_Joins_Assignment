/*
SQL JOINS ASSIGNMENT
Database: joins
Platform: Microsoft SQL Server (SSMS)

IMPORTANT:
- The assignment PDF shows column names and relationships, but does not specify SQL data types.
- The data types below are reasonable SQL Server choices based on the column names.
- Import the provided CSV files into the matching tables after creating the tables.
*/

IF DB_ID(N'joins') IS NULL
    CREATE DATABASE joins;
GO

USE joins;
GO

/* 1. TABLE CREATION */

IF OBJECT_ID(N'dbo.movies', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.movies
    (
        movie_id INT NOT NULL,
        title NVARCHAR(500) NULL,
        budget BIGINT NULL,
        CONSTRAINT PK_movies PRIMARY KEY (movie_id)
    );
END;
GO

IF OBJECT_ID(N'dbo.credits', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.credits
    (
        credit_id INT NOT NULL,
        movie_id INT NOT NULL,
        person_name NVARCHAR(255) NULL,
        role_type NVARCHAR(100) NULL,
        character_name NVARCHAR(255) NULL,
        department NVARCHAR(150) NULL,
        gender NVARCHAR(50) NULL,
        nationality NVARCHAR(100) NULL,
        salary DECIMAL(18, 2) NULL,
        credit_order INT NULL,
        CONSTRAINT PK_credits PRIMARY KEY (credit_id),
        CONSTRAINT FK_credits_movies
            FOREIGN KEY (movie_id) REFERENCES dbo.movies(movie_id)
    );
END;
GO

IF OBJECT_ID(N'dbo.ratings', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ratings
    (
        user_id INT NOT NULL,
        movie_id INT NOT NULL,
        rating DECIMAL(4, 2) NULL,
        CONSTRAINT PK_ratings PRIMARY KEY (user_id, movie_id),
        CONSTRAINT FK_ratings_movies
            FOREIGN KEY (movie_id) REFERENCES dbo.movies(movie_id)
    );
END;
GO

/* 2. ASSIGNMENT QUESTIONS */

/* Q1. Display all movie IDs that appear in the ratings table. */
SELECT movie_id
FROM dbo.ratings;


/* Q2. Display movie titles along with their ratings. */
SELECT m.title, r.rating
FROM dbo.movies AS m
INNER JOIN dbo.ratings AS r
    ON m.movie_id = r.movie_id;


/* Q3. Display movie titles and budgets for movies that have ratings. */
SELECT DISTINCT m.title, m.budget
FROM dbo.movies AS m
INNER JOIN dbo.ratings AS r
    ON m.movie_id = r.movie_id;


/* Q4. Display movies that appear in both Movies and Credits tables. */
SELECT DISTINCT m.movie_id, m.title, m.budget
FROM dbo.movies AS m
INNER JOIN dbo.credits AS c
    ON m.movie_id = c.movie_id;


/* Q5. Display all movies and their ratings, including movies with no ratings. */
SELECT m.movie_id, m.title, r.rating
FROM dbo.movies AS m
LEFT JOIN dbo.ratings AS r
    ON m.movie_id = r.movie_id;


/* Q6. Display movies that have no ratings. */
SELECT m.movie_id, m.title
FROM dbo.movies AS m
LEFT JOIN dbo.ratings AS r
    ON m.movie_id = r.movie_id
WHERE r.movie_id IS NULL;


/* Q7. Display movie title and average rating, including movies with no ratings. */
SELECT
    m.title,
    AVG(r.rating) AS average_rating
FROM dbo.movies AS m
LEFT JOIN dbo.ratings AS r
    ON m.movie_id = r.movie_id
GROUP BY m.movie_id, m.title;


/* Q8. Display all movie IDs from Movies and Ratings, matched where possible. */
SELECT
    m.movie_id AS movies_movie_id,
    r.movie_id AS ratings_movie_id
FROM dbo.movies AS m
FULL OUTER JOIN dbo.ratings AS r
    ON m.movie_id = r.movie_id;


/* Q9. Identify movies that exist in Movies but not in Ratings,
      and movies that exist in Ratings but not in Movies. */
SELECT
    COALESCE(m.movie_id, r.movie_id) AS movie_id,
    CASE
        WHEN r.movie_id IS NULL THEN 'In Movies only'
        WHEN m.movie_id IS NULL THEN 'In Ratings only'
    END AS where_it_exists
FROM dbo.movies AS m
FULL OUTER JOIN dbo.ratings AS r
    ON m.movie_id = r.movie_id
WHERE m.movie_id IS NULL
   OR r.movie_id IS NULL;


/* Q10. Display all movie IDs from Movies and Ratings without duplicates. */
SELECT movie_id FROM dbo.movies
UNION
SELECT movie_id FROM dbo.ratings;


/* Q11. Display all movie IDs from Movies and Ratings, including duplicates. */
SELECT movie_id FROM dbo.movies
UNION ALL
SELECT movie_id FROM dbo.ratings;


/* Q12. Display all movie titles and all user IDs in a single column. */
SELECT CAST(title AS NVARCHAR(500)) AS item
FROM dbo.movies
UNION ALL
SELECT CAST(user_id AS NVARCHAR(500)) AS item
FROM dbo.ratings;


/* Q13. Display movies that have ratings from more than 10 different users. */
SELECT
    m.movie_id,
    m.title,
    COUNT(DISTINCT r.user_id) AS number_of_users
FROM dbo.movies AS m
INNER JOIN dbo.ratings AS r
    ON m.movie_id = r.movie_id
GROUP BY m.movie_id, m.title
HAVING COUNT(DISTINCT r.user_id) > 10;


/* Q14. Display movies whose average rating is higher than the overall average rating. */
SELECT
    m.movie_id,
    m.title,
    AVG(r.rating) AS movie_average_rating
FROM dbo.movies AS m
INNER JOIN dbo.ratings AS r
    ON m.movie_id = r.movie_id
GROUP BY m.movie_id, m.title
HAVING AVG(r.rating) > (SELECT AVG(rating) FROM dbo.ratings);


/* Q15. Display movies that appear in Credits but have no ratings. */
SELECT DISTINCT
    m.movie_id,
    m.title
FROM dbo.movies AS m
INNER JOIN dbo.credits AS c
    ON m.movie_id = c.movie_id
LEFT JOIN dbo.ratings AS r
    ON m.movie_id = r.movie_id
WHERE r.movie_id IS NULL;
