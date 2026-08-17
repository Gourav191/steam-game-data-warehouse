INSERT INTO warehouse.bridge_game_genre(game_key, genre_key)
SELECT
    dg.game_key,
    dgen.genre_key
FROM operational.game_genres gg
JOIN warehouse.dim_game dg
    ON gg.app_id = dg.app_id
JOIN operational.genres g
    ON gg.genre_id = g.genre_id
JOIN warehouse.dim_genre dgen
    ON g.genre_name = dgen.genre_name
ON CONFLICT (game_key, genre_key)
DO NOTHING;


INSERT INTO warehouse.bridge_game_developer(game_key, developer_key)
SELECT
    dg.game_key,
    ddev.developer_key
FROM operational.game_developers gd
JOIN warehouse.dim_game dg
    ON gd.app_id = dg.app_id
JOIN operational.developers d
    ON gd.developer_id = d.developer_id
JOIN warehouse.dim_developer ddev
    ON d.developer_name = ddev.developer_name
ON CONFLICT (game_key, developer_key)
DO NOTHING;


INSERT INTO warehouse.bridge_game_publisher(game_key,publisher_key)
SELECT
    dg.game_key,
    dpub.publisher_key
FROM operational.game_publishers gp
JOIN warehouse.dim_game dg
    ON gp.app_id=dg.app_id
JOIN operational.publishers pub
    ON gp.publisher_id=pub.publisher_id
JOIN warehouse.dim_publisher dpub
    ON pub.publisher_name=dpub.publisher_name
ON CONFLICT (game_key, publisher_key)
DO NOTHING;


INSERT INTO warehouse.bridge_game_language(game_key,language_key)
SELECT
    dg.game_key,
    dlan.language_key
FROM operational.game_languages gl
JOIN warehouse.dim_game dg
    ON gl.app_id=dg.app_id
JOIN operational.Languages lan
    ON gl.lang_id=lan.lang_id
JOIN warehouse.dim_language dlan
    ON lan.lang_name=dlan.language_name
ON CONFLICT (game_key, language_key)
DO NOTHING;


INSERT INTO warehouse.bridge_game_tag(game_key,tag_key,score)
SELECT
    dg.game_key,
    dtag.tag_key,
    gt.score
FROM operational.game_tags gt
JOIN warehouse.dim_game dg
    ON gt.app_id=dg.app_id
JOIN operational.tags tag
    ON gt.tag_id=tag.tag_id
JOIN warehouse.dim_tag dtag
    ON tag.tag_name=dtag.tag_name
ON CONFLICT (game_key, tag_key)
DO NOTHING;