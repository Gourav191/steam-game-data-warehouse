INSERT INTO warehouse.dim_game(app_id, game_name)
SELECT DISTINCT app_id, game_name
FROM operational.games
ON CONFLICT (app_id) DO NOTHING;

INSERT INTO warehouse.dim_genre (genre_name)
SELECT DISTINCT genre_name
FROM operational.genres
ON CONFLICT (genre_name) DO NOTHING;

INSERT INTO warehouse.dim_publisher (publisher_name)
SELECT DISTINCT publisher_name
FROM operational.publishers
ON CONFLICT (publisher_name) DO NOTHING;

INSERT INTO warehouse.dim_developer (developer_name)
SELECT DISTINCT developer_name
FROM operational.developers
ON CONFLICT (developer_name) DO NOTHING;

INSERT INTO warehouse.dim_language (language_name)
SELECT DISTINCT lang_name
FROM operational.languages
ON CONFLICT (language_name) DO NOTHING;

INSERT INTO warehouse.dim_tag (tag_name)
SELECT DISTINCT tag_name
FROM operational.tags
ON CONFLICT (tag_name) DO NOTHING;

INSERT INTO warehouse.dim_date(
    date_key,
    full_date,
    day,
    day_name,
    week,
    month,
    month_name,
    quarter,
    year,
    weekday,
    is_weekend
)
SELECT
    TO_CHAR(d,'yyyymmdd')::INT,
    d,
    EXTRACT(day FROM d)::SMALLINT,
    TRIM(TO_CHAR(d,'Day')),
    EXTRACT(WEEK FROM d)::SMALLINT,
    EXTRACT(MONTH FROM d)::SMALLINT,
    TRIM(TO_CHAR(d,'Month')),
    EXTRACT(QUARTER FROM d)::SMALLINT,
    EXTRACT(YEAR FROM d)::SMALLINT,
    EXTRACT(ISODOW FROM d)::SMALLINT,
    CASE
        WHEN EXTRACT(ISODOW FROM d) IN (6, 7) THEN TRUE
        ELSE FALSE
    END
FROM generate_series(
    '2026-01-01'::date,
    '2028-12-31'::date,
    interval '1 day'
) as d;
