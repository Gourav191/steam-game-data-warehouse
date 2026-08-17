INSERT INTO warehouse.fact_game_snapshot(
    game_key,
    date_key,
    price,
    initial_price,
    is_free,
    positive_reviews,
    negative_reviews,
    owners_min,
    owners_max,
    discount_percent
)
SELECT
    dg.game_key,
    dd.date_key,
    gs.price,
    gs.initial_price,
    gs.is_free,
    gs.positive_reviews,
    gs.negative_reviews,
    gs.owners_min,
    gs.owners_max,
    gs.discount_percent
FROM operational.game_snapshots gs
JOIN warehouse.dim_game dg
    ON gs.app_id=dg.app_id
JOIN warehouse.dim_date dd
    ON gs.snapshot_date=dd.full_date
ON CONFLICT (game_key, date_key)
DO NOTHING;

