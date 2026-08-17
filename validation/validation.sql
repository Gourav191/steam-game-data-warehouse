-- ============================================================
-- STEAM GAME DATA WAREHOUSE VALIDATION
-- PostgreSQL
-- ============================================================
-- These queries verify that the warehouse has been loaded
-- correctly and that important relationships are valid.
-- ============================================================


-- ============================================================
-- 1. ROW COUNTS
-- ============================================================
-- Provides a summary of the number of records in each
-- warehouse table.
-- ============================================================

SELECT
    'dim_game' AS table_name,
    COUNT(*) AS row_count
FROM warehouse.dim_game

UNION ALL

SELECT
    'dim_genre',
    COUNT(*)
FROM warehouse.dim_genre

UNION ALL

SELECT
    'dim_publisher',
    COUNT(*)
FROM warehouse.dim_publisher

UNION ALL

SELECT
    'dim_developer',
    COUNT(*)
FROM warehouse.dim_developer

UNION ALL

SELECT
    'dim_language',
    COUNT(*)
FROM warehouse.dim_language

UNION ALL

SELECT
    'dim_tag',
    COUNT(*)
FROM warehouse.dim_tag

UNION ALL

SELECT
    'dim_date',
    COUNT(*)
FROM warehouse.dim_date

UNION ALL

SELECT
    'fact_game_snapshot',
    COUNT(*)
FROM warehouse.fact_game_snapshot

UNION ALL

SELECT
    'bridge_game_genre',
    COUNT(*)
FROM warehouse.bridge_game_genre

UNION ALL

SELECT
    'bridge_game_developer',
    COUNT(*)
FROM warehouse.bridge_game_developer

UNION ALL

SELECT
    'bridge_game_publisher',
    COUNT(*)
FROM warehouse.bridge_game_publisher

UNION ALL

SELECT
    'bridge_game_language',
    COUNT(*)
FROM warehouse.bridge_game_language

UNION ALL

SELECT
    'bridge_game_tag',
    COUNT(*)
FROM warehouse.bridge_game_tag;


-- ============================================================
-- 2. DUPLICATE FACT SNAPSHOTS
-- ============================================================
-- A game should have only one snapshot for a particular date.
--
-- Expected result: 0 rows.
-- ============================================================

SELECT
    game_key,
    date_key,
    COUNT(*) AS occurrences
FROM warehouse.fact_game_snapshot
GROUP BY
    game_key,
    date_key
HAVING COUNT(*) > 1;


-- ============================================================
-- 3. ORPHANED GAME KEYS IN FACT TABLE
-- ============================================================
-- Every game_key in the fact table should exist in dim_game.
--
-- Expected result: 0.
-- ============================================================

SELECT
    COUNT(*) AS orphaned_games
FROM warehouse.fact_game_snapshot s
LEFT JOIN warehouse.dim_game g
    ON s.game_key = g.game_key
WHERE g.game_key IS NULL;


-- ============================================================
-- 4. ORPHANED DATE KEYS IN FACT TABLE
-- ============================================================
-- Every date_key in the fact table should exist in dim_date.
--
-- Expected result: 0.
-- ============================================================

SELECT
    COUNT(*) AS orphaned_dates
FROM warehouse.fact_game_snapshot s
LEFT JOIN warehouse.dim_date d
    ON s.date_key = d.date_key
WHERE d.date_key IS NULL;


-- ============================================================
-- 5. ORPHANED GENRE BRIDGE RECORDS
-- ============================================================
-- Every bridge record should reference a valid game and genre.
--
-- Expected result: 0.
-- ============================================================

SELECT
    COUNT(*) AS orphaned_genre_records
FROM warehouse.bridge_game_genre b
LEFT JOIN warehouse.dim_game g
    ON b.game_key = g.game_key
LEFT JOIN warehouse.dim_genre gen
    ON b.genre_key = gen.genre_key
WHERE g.game_key IS NULL
   OR gen.genre_key IS NULL;


-- ============================================================
-- 6. ORPHANED DEVELOPER BRIDGE RECORDS
-- ============================================================
-- Every bridge record should reference a valid game
-- and developer.
--
-- Expected result: 0.
-- ============================================================

SELECT
    COUNT(*) AS orphaned_developer_records
FROM warehouse.bridge_game_developer b
LEFT JOIN warehouse.dim_game g
    ON b.game_key = g.game_key
LEFT JOIN warehouse.dim_developer d
    ON b.developer_key = d.developer_key
WHERE g.game_key IS NULL
   OR d.developer_key IS NULL;


-- ============================================================
-- 7. ORPHANED PUBLISHER BRIDGE RECORDS
-- ============================================================
-- Every bridge record should reference a valid game
-- and publisher.
--
-- Expected result: 0.
-- ============================================================

SELECT
    COUNT(*) AS orphaned_publisher_records
FROM warehouse.bridge_game_publisher b
LEFT JOIN warehouse.dim_game g
    ON b.game_key = g.game_key
LEFT JOIN warehouse.dim_publisher p
    ON b.publisher_key = p.publisher_key
WHERE g.game_key IS NULL
   OR p.publisher_key IS NULL;


-- ============================================================
-- 8. ORPHANED LANGUAGE BRIDGE RECORDS
-- ============================================================
-- Every bridge record should reference a valid game
-- and language.
--
-- Expected result: 0.
-- ============================================================

SELECT
    COUNT(*) AS orphaned_language_records
FROM warehouse.bridge_game_language b
LEFT JOIN warehouse.dim_game g
    ON b.game_key = g.game_key
LEFT JOIN warehouse.dim_language l
    ON b.language_key = l.language_key
WHERE g.game_key IS NULL
   OR l.language_key IS NULL;


-- ============================================================
-- 9. ORPHANED TAG BRIDGE RECORDS
-- ============================================================
-- Every bridge record should reference a valid game and tag.
--
-- Expected result: 0.
-- ============================================================

SELECT
    COUNT(*) AS orphaned_tag_records
FROM warehouse.bridge_game_tag b
LEFT JOIN warehouse.dim_game g
    ON b.game_key = g.game_key
LEFT JOIN warehouse.dim_tag t
    ON b.tag_key = t.tag_key
WHERE g.game_key IS NULL
   OR t.tag_key IS NULL;


-- ============================================================
-- 10. DATE DIMENSION RANGE
-- ============================================================
-- Verifies the date range and total number of dates.
--
-- Expected:
-- 2026-01-01 through 2028-12-31
-- 1096 dates
-- ============================================================

SELECT
    MIN(full_date) AS first_date,
    MAX(full_date) AS last_date,
    COUNT(*) AS total_dates
FROM warehouse.dim_date;


-- ============================================================
-- 11. DUPLICATE DATES
-- ============================================================
-- full_date should be unique in dim_date.
--
-- Expected result: 0 rows.
-- ============================================================

SELECT
    full_date,
    COUNT(*) AS occurrences
FROM warehouse.dim_date
GROUP BY full_date
HAVING COUNT(*) > 1;


-- ============================================================
-- 12. INVALID DATE KEYS
-- ============================================================
-- Checks whether date_key matches the YYYYMMDD representation
-- of full_date.
--
-- Expected result: 0 rows.
-- ============================================================

SELECT
    date_key,
    full_date
FROM warehouse.dim_date
WHERE date_key <> TO_CHAR(full_date, 'YYYYMMDD')::INT;


-- ============================================================
-- 13. INVALID WEEKEND FLAGS
-- ============================================================
-- Verifies that Saturday and Sunday are marked as weekends.
--
-- Expected result: 0 rows.
-- ============================================================

SELECT
    full_date,
    weekday,
    is_weekend
FROM warehouse.dim_date
WHERE is_weekend <>
    CASE
        WHEN weekday IN (6, 7) THEN TRUE
        ELSE FALSE
    END;


-- ============================================================
-- 14. INVALID FACT REFERENCES
-- ============================================================
-- Ensures every fact record references a valid game and date.
--
-- Expected result: 0.
-- ============================================================

SELECT
    COUNT(*) AS invalid_fact_records
FROM warehouse.fact_game_snapshot s
LEFT JOIN warehouse.dim_game g
    ON s.game_key = g.game_key
LEFT JOIN warehouse.dim_date d
    ON s.date_key = d.date_key
WHERE g.game_key IS NULL
   OR d.date_key IS NULL;