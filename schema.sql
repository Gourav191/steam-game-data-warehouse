-- ============================================================
-- OPERATIONAL DATABASE SCHEMA
-- ============================================================

CREATE TABLE Games(
    app_id INT PRIMARY KEY,
    game_name VARCHAR(255) NOT NULL
);

CREATE TABLE Game_Snapshots(
    app_id INT,
    snapshot_date DATE,
    price DECIMAL(10,2),
    initial_price DECIMAL(10,2),
    is_free BOOLEAN,
    positive_reviews INT,
    negative_reviews INT,
    owners_min BIGINT,
    owners_max BIGINT,
    discount_percent SMALLINT,
    PRIMARY KEY (app_id, snapshot_date),
    FOREIGN KEY (app_id)
        REFERENCES Games(app_id)
        ON DELETE CASCADE
);

CREATE TABLE Genres(
    genre_id SERIAL PRIMARY KEY,
    genre_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Game_Genres(
    app_id INT,
    genre_id INT,
    PRIMARY KEY(app_id, genre_id),
    FOREIGN KEY(app_id)
        REFERENCES Games(app_id)
        ON DELETE CASCADE,
    FOREIGN KEY(genre_id)
        REFERENCES Genres(genre_id)
        ON DELETE CASCADE
);

CREATE TABLE Developers(
    developer_id SERIAL PRIMARY KEY,
    developer_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Game_Developers(
    app_id INT,
    developer_id INT,
    PRIMARY KEY(app_id, developer_id),
    FOREIGN KEY(app_id)
        REFERENCES Games(app_id)
        ON DELETE CASCADE,
    FOREIGN KEY(developer_id)
        REFERENCES Developers(developer_id)
        ON DELETE CASCADE
);

CREATE TABLE Publishers(
    publisher_id SERIAL PRIMARY KEY,
    publisher_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Game_Publishers(
    app_id INT,
    publisher_id INT,
    PRIMARY KEY(app_id, publisher_id),
    FOREIGN KEY(app_id)
        REFERENCES Games(app_id)
        ON DELETE CASCADE,
    FOREIGN KEY(publisher_id)
        REFERENCES Publishers(publisher_id)
        ON DELETE CASCADE
);

CREATE TABLE Languages(
    lang_id SERIAL PRIMARY KEY,
    lang_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Game_Languages(
    app_id INT,
    lang_id INT,
    PRIMARY KEY(app_id, lang_id),
    FOREIGN KEY(app_id)
        REFERENCES Games(app_id)
        ON DELETE CASCADE,
    FOREIGN KEY(lang_id)
        REFERENCES Languages(lang_id)
        ON DELETE CASCADE
);

CREATE TABLE Tags(
    tag_id SERIAL PRIMARY KEY,
    tag_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Game_Tags(
    app_id INT,
    tag_id INT,
    tag_score INT,
    PRIMARY KEY(app_id, tag_id),
    FOREIGN KEY(app_id)
        REFERENCES Games(app_id)
        ON DELETE CASCADE,
    FOREIGN KEY(tag_id)
        REFERENCES Tags(tag_id)
        ON DELETE CASCADE
);

-- ============================================================
-- WAREHOUSE SCHEMA
-- ============================================================

CREATE TABLE warehouse.dim_game(
    game_key SERIAL PRIMARY KEY,
    app_id INT UNIQUE NOT NULL,
    game_name VARCHAR(255) NOT NULL
);

CREATE TABLE warehouse.dim_genre(
    genre_key SERIAL PRIMARY KEY,
    genre_name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE warehouse.dim_publisher(
    publisher_key SERIAL PRIMARY KEY,
    publisher_name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE warehouse.dim_developer(
    developer_key SERIAL PRIMARY KEY,
    developer_name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE warehouse.dim_language(
    language_key SERIAL PRIMARY KEY,
    language_name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE warehouse.dim_tag(
    tag_key SERIAL PRIMARY KEY,
    tag_name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE warehouse.dim_date(
    date_key INT PRIMARY KEY,
    full_date DATE UNIQUE NOT NULL,

    day SMALLINT NOT NULL,
    day_name VARCHAR(10) NOT NULL,

    week SMALLINT NOT NULL,

    month SMALLINT NOT NULL,
    month_name VARCHAR(15) NOT NULL,

    quarter SMALLINT NOT NULL,

    year SMALLINT NOT NULL,

    weekday SMALLINT NOT NULL,

    is_weekend BOOLEAN NOT NULL
);

CREATE TABLE warehouse.fact_game_snapshot(
    snapshot_key SERIAL PRIMARY KEY,

    game_key INT NOT NULL,
    date_key INT NOT NULL,

    price DECIMAL(10,2),
    initial_price DECIMAL(10,2),
    is_free BOOLEAN,

    positive_reviews INT,
    negative_reviews INT,

    owners_min BIGINT,
    owners_max BIGINT,

    discount_percent SMALLINT,

    UNIQUE(game_key, date_key),

    FOREIGN KEY(game_key)
        REFERENCES warehouse.dim_game(game_key),

    FOREIGN KEY(date_key)
        REFERENCES warehouse.dim_date(date_key)
);

CREATE TABLE warehouse.bridge_game_genre(
    game_key INT NOT NULL,
    genre_key INT NOT NULL,

    PRIMARY KEY(game_key, genre_key),

    FOREIGN KEY(game_key)
        REFERENCES warehouse.dim_game(game_key),

    FOREIGN KEY(genre_key)
        REFERENCES warehouse.dim_genre(genre_key)
);

CREATE TABLE warehouse.bridge_game_developer(
    game_key INT NOT NULL,
    developer_key INT NOT NULL,

    PRIMARY KEY(game_key, developer_key),

    FOREIGN KEY(game_key)
        REFERENCES warehouse.dim_game(game_key),

    FOREIGN KEY(developer_key)
        REFERENCES warehouse.dim_developer(developer_key)
);

CREATE TABLE warehouse.bridge_game_publisher(
    game_key INT NOT NULL,
    publisher_key INT NOT NULL,

    PRIMARY KEY(game_key, publisher_key),

    FOREIGN KEY(game_key)
        REFERENCES warehouse.dim_game(game_key),

    FOREIGN KEY(publisher_key)
        REFERENCES warehouse.dim_publisher(publisher_key)
);

CREATE TABLE warehouse.bridge_game_language(
    game_key INT NOT NULL,
    language_key INT NOT NULL,

    PRIMARY KEY(game_key, language_key),

    FOREIGN KEY(game_key)
        REFERENCES warehouse.dim_game(game_key),

    FOREIGN KEY(language_key)
        REFERENCES warehouse.dim_language(language_key)
);

CREATE TABLE warehouse.bridge_game_tag(
    game_key INT NOT NULL,
    tag_key INT NOT NULL,
    score SMALLINT NOT NULL,

    PRIMARY KEY(game_key, tag_key),

    FOREIGN KEY(game_key)
        REFERENCES warehouse.dim_game(game_key),

    FOREIGN KEY(tag_key)
        REFERENCES warehouse.dim_tag(tag_key)
);