-- ============================================================
-- STEAM GAME ANALYTICS
-- PostgreSQL Data Warehouse
-- ============================================================


-- ============================================================
-- 1. TOP 10 GENRES BY ESTIMATED OWNERS
-- ============================================================
-- Estimated owners = midpoint of owners_min and owners_max.
-- Uses the latest available snapshot.
-- ============================================================

SELECT
    dg.genre_name,
    AVG((s.owners_min + s.owners_max) / 2.0) AS estimated_owners
FROM warehouse.fact_game_snapshot s
JOIN warehouse.bridge_game_genre bgg
    ON s.game_key = bgg.game_key
JOIN warehouse.dim_genre dg
    ON bgg.genre_key = dg.genre_key
WHERE s.date_key = (
    SELECT MAX(date_key)
    FROM warehouse.fact_game_snapshot
)
GROUP BY dg.genre_name
ORDER BY estimated_owners DESC
LIMIT 10;


-- ============================================================
-- 2. TOP 10 PUBLISHERS BY ESTIMATED OWNERS
-- ============================================================
-- Calculates the average estimated ownership of games
-- associated with each publisher using the latest snapshot.
-- ============================================================

SELECT
    dp.publisher_name,
    AVG((s.owners_min + s.owners_max) / 2.0) AS estimated_owners
FROM warehouse.fact_game_snapshot s
JOIN warehouse.bridge_game_publisher bgp
    ON s.game_key = bgp.game_key
JOIN warehouse.dim_publisher dp
    ON bgp.publisher_key = dp.publisher_key
WHERE s.date_key = (
    SELECT MAX(date_key)
    FROM warehouse.fact_game_snapshot
)
GROUP BY dp.publisher_name
ORDER BY estimated_owners DESC
LIMIT 10;


-- ============================================================
-- 3. TOP 10 GENRES BY REVIEW POSITIVITY
-- ============================================================
-- Review positivity:
--
-- positive_reviews
-- ---------------------------- * 100
-- positive_reviews + negative_reviews
--
-- Only games with at least one review are included.
-- ============================================================

SELECT
    dg.genre_name,
    AVG(
        s.positive_reviews * 100.0
        / (s.positive_reviews + s.negative_reviews)
    ) AS review_positivity
FROM warehouse.fact_game_snapshot s
JOIN warehouse.bridge_game_genre bgg
    ON s.game_key = bgg.game_key
JOIN warehouse.dim_genre dg
    ON bgg.genre_key = dg.genre_key
WHERE (s.positive_reviews + s.negative_reviews) > 0
  AND s.date_key = (
      SELECT MAX(date_key)
      FROM warehouse.fact_game_snapshot
  )
GROUP BY dg.genre_name
ORDER BY review_positivity DESC
LIMIT 10;


-- ============================================================
-- 4. REVIEW POSITIVITY: FREE VS PAID GAMES
-- ============================================================
-- Compares review positivity between free and paid games.
-- ============================================================

SELECT
    s.is_free,
    AVG(
        s.positive_reviews * 100.0
        / (s.positive_reviews + s.negative_reviews)
    ) AS review_positivity
FROM warehouse.fact_game_snapshot s
WHERE (s.positive_reviews + s.negative_reviews) > 0
  AND s.date_key = (
      SELECT MAX(date_key)
      FROM warehouse.fact_game_snapshot
  )
GROUP BY s.is_free
ORDER BY review_positivity DESC;


-- ============================================================
-- 5. TOP DEVELOPERS BY REVIEW POSITIVITY
-- ============================================================
-- Developers must have more than 5 games.
-- This avoids rankings being dominated by developers
-- with very small numbers of games.
-- ============================================================

SELECT
    dd.developer_name,
    AVG(
        s.positive_reviews * 100.0
        / (s.positive_reviews + s.negative_reviews)
    ) AS review_positivity
FROM warehouse.fact_game_snapshot s
JOIN warehouse.bridge_game_developer bgd
    ON s.game_key = bgd.game_key
JOIN warehouse.dim_developer dd
    ON bgd.developer_key = dd.developer_key
WHERE (s.positive_reviews + s.negative_reviews) > 0
  AND s.date_key = (
      SELECT MAX(date_key)
      FROM warehouse.fact_game_snapshot
  )
GROUP BY dd.developer_name
HAVING COUNT(bgd.developer_key) > 5
ORDER BY review_positivity DESC
LIMIT 10;


-- ============================================================
-- 6. TOP 3 GAMES WITHIN EACH GENRE
-- ============================================================
-- Ranks games independently within each genre.
-- DENSE_RANK() allows ties to receive the same rank.
--
-- A game belonging to multiple genres can appear in
-- multiple genre rankings.
-- ============================================================

WITH genre_data AS (
    SELECT
        g.game_name,
        dg.genre_name,
        (s.owners_min + s.owners_max) / 2.0 AS estimated_owners
    FROM warehouse.dim_game g
    JOIN warehouse.fact_game_snapshot s
        ON g.game_key = s.game_key
    JOIN warehouse.bridge_game_genre bgg
        ON s.game_key = bgg.game_key
    JOIN warehouse.dim_genre dg
        ON bgg.genre_key = dg.genre_key
    WHERE s.date_key = (
        SELECT MAX(date_key)
        FROM warehouse.fact_game_snapshot
    )
),
ranked_genre_data AS (
    SELECT
        game_name,
        genre_name,
        estimated_owners,
        DENSE_RANK() OVER (
            PARTITION BY genre_name
            ORDER BY estimated_owners DESC
        ) AS genre_rank
    FROM genre_data
)
SELECT
    game_name,
    genre_name,
    estimated_owners,
    genre_rank
FROM ranked_genre_data
WHERE genre_rank <= 3
ORDER BY
    genre_name,
    genre_rank,
    estimated_owners DESC;


-- ============================================================
-- 7. TOP 3 GAMES PER GENRE WITH AT LEAST 100,000 REVIEWS
-- ============================================================
-- Filters games by total review count before ranking them.
-- ============================================================

WITH genre_data AS (
    SELECT
        g.game_name,
        dg.genre_name,
        (s.owners_min + s.owners_max) / 2.0 AS estimated_owners
    FROM warehouse.dim_game g
    JOIN warehouse.fact_game_snapshot s
        ON g.game_key = s.game_key
    JOIN warehouse.bridge_game_genre bgg
        ON s.game_key = bgg.game_key
    JOIN warehouse.dim_genre dg
        ON bgg.genre_key = dg.genre_key
    WHERE s.date_key = (
        SELECT MAX(date_key)
        FROM warehouse.fact_game_snapshot
    )
      AND (s.positive_reviews + s.negative_reviews) > 100000
),
ranked_genre_data AS (
    SELECT
        game_name,
        genre_name,
        estimated_owners,
        DENSE_RANK() OVER (
            PARTITION BY genre_name
            ORDER BY estimated_owners DESC
        ) AS genre_rank
    FROM genre_data
)
SELECT
    game_name,
    genre_name,
    estimated_owners,
    genre_rank
FROM ranked_genre_data
WHERE genre_rank <= 3
ORDER BY
    genre_name,
    genre_rank,
    estimated_owners DESC;


-- ============================================================
-- 8. MONTHLY AVERAGE ESTIMATED OWNERS
-- ============================================================
-- Calculates average estimated ownership for each
-- year/month combination.
--
-- ORDER BY year, month is important so that different years
-- do not get mixed together.
-- ============================================================

WITH month_data AS (
    SELECT
        d.month,
        d.month_name,
        d.year,
        AVG(
            (s.owners_min + s.owners_max) / 2.0
        ) AS estimated_owners
    FROM warehouse.fact_game_snapshot s
    JOIN warehouse.dim_date d
        ON s.date_key = d.date_key
    GROUP BY
        d.month,
        d.month_name,
        d.year
)
SELECT
    year,
    month,
    month_name,
    estimated_owners
FROM month_data
ORDER BY
    year,
    month;


-- ============================================================
-- 9. MONTH-OVER-MONTH CHANGE
-- ============================================================
-- LAG() retrieves the previous month's estimated owners.
-- ============================================================

WITH month_data AS (
    SELECT
        d.month,
        d.month_name,
        d.year,
        AVG(
            (s.owners_min + s.owners_max) / 2.0
        ) AS estimated_owners
    FROM warehouse.fact_game_snapshot s
    JOIN warehouse.dim_date d
        ON s.date_key = d.date_key
    GROUP BY
        d.month,
        d.month_name,
        d.year
),
lag_month_data AS (
    SELECT
        month,
        month_name,
        year,
        estimated_owners,
        LAG(estimated_owners) OVER (
            ORDER BY year, month
        ) AS previous_owners
    FROM month_data
)
SELECT
    year,
    month,
    month_name,
    estimated_owners,
    previous_owners,
    estimated_owners - previous_owners AS difference
FROM lag_month_data
ORDER BY
    year,
    month;


-- ============================================================
-- 10. MONTH-OVER-MONTH GROWTH PERCENTAGE
-- ============================================================
-- Calculates percentage growth compared with the previous
-- month.
--
-- NULLIF() prevents division by zero.
-- ============================================================

WITH month_data AS (
    SELECT
        d.month,
        d.month_name,
        d.year,
        AVG(
            (s.owners_min + s.owners_max) / 2.0
        ) AS estimated_owners
    FROM warehouse.fact_game_snapshot s
    JOIN warehouse.dim_date d
        ON s.date_key = d.date_key
    GROUP BY
        d.month,
        d.month_name,
        d.year
),
lag_month_data AS (
    SELECT
        month,
        month_name,
        year,
        estimated_owners,
        LAG(estimated_owners) OVER (
            ORDER BY year, month
        ) AS previous_owners
    FROM month_data
)
SELECT
    year,
    month,
    month_name,
    estimated_owners,
    previous_owners,
    (
        (estimated_owners - previous_owners)
        / NULLIF(previous_owners, 0)
    ) * 100 AS growth_percent
FROM lag_month_data
ORDER BY
    year,
    month;


-- ============================================================
-- 11. GENRES WITH THE LARGEST INCREASE IN ESTIMATED OWNERS
-- ============================================================
-- First aggregates estimated owners by genre and date.
--
-- LAG() is then used independently for each genre to find
-- the previous snapshot's estimated owners.
--
-- Finally, only the latest available date is returned.
-- ============================================================

WITH genre_data AS (
    SELECT
        dg.genre_name,
        dd.full_date,
        SUM(
            (s.owners_min + s.owners_max) / 2.0
        ) AS estimated_owners
    FROM warehouse.fact_game_snapshot s
    JOIN warehouse.dim_date dd
        ON s.date_key = dd.date_key
    JOIN warehouse.bridge_game_genre bgg
        ON s.game_key = bgg.game_key
    JOIN warehouse.dim_genre dg
        ON bgg.genre_key = dg.genre_key
    GROUP BY
        dg.genre_name,
        dd.full_date
),
genre_with_previous AS (
    SELECT
        genre_name,
        full_date,
        estimated_owners,
        LAG(estimated_owners) OVER (
            PARTITION BY genre_name
            ORDER BY full_date
        ) AS previous_owners
    FROM genre_data
),
genre_changes AS (
    SELECT
        genre_name,
        full_date,
        estimated_owners,
        previous_owners,
        estimated_owners - previous_owners AS owner_change
    FROM genre_with_previous
)
SELECT
    genre_name,
    full_date,
    estimated_owners,
    previous_owners,
    owner_change
FROM genre_changes
WHERE full_date = (
    SELECT MAX(full_date)
    FROM genre_changes
)
ORDER BY owner_change DESC
LIMIT 10;