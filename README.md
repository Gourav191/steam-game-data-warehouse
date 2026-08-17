
# Steam Game Analytics Data Warehouse

A PostgreSQL-based data warehouse project for analyzing Steam game data.

The project transforms operational Steam game data into a dimensional warehouse and performs analytical queries on game ownership, genres, publishers, developers, reviews, discounts, and historical trends.

---

## Overview

The project follows an ETL-style workflow:

```text
Operational Database
        |
        v
   Data Loading
        |
        v
 Warehouse Schema
        |
   +----+----+
   |         |
Fact      Dimensions
Table     + Bridges
   |         |
   +----+----+
        |
        v
   Validation
        |
        v
    Analytics
```

The warehouse uses a dimensional model consisting of:

- Fact table: `fact_game_snapshot`
- Dimension tables: games, genres, publishers, developers, languages, tags, and dates
- Bridge tables for many-to-many relationships

---

## Technology

- PostgreSQL
- SQL
- pgAdmin 4
- Dimensional Data Warehouse

---

## Warehouse Schema

The warehouse is stored under the PostgreSQL schema:

```text
warehouse
```

Main tables:

```text
fact_game_snapshot

dim_game
dim_genre
dim_publisher
dim_developer
dim_language
dim_tag
dim_date

bridge_game_genre
bridge_game_developer
bridge_game_publisher
bridge_game_language
bridge_game_tag
```

The fact table stores game metrics for different snapshot dates, while the dimensions provide descriptive information used for analysis.

---

## Analytics

The project includes analytical queries covering:

- Top genres by estimated owners
- Top publishers by estimated owners
- Review positivity by genre
- Free vs paid game review positivity
- Developer review performance
- Top games within each genre
- Rankings using `DENSE_RANK()`
- Monthly ownership trends
- Month-over-month changes
- Growth percentages using `LAG()`
- Genre ownership changes over time

Estimated ownership is calculated using the midpoint of the available owner range:

```text
(owners_min + owners_max) / 2
```

---

## Project Structure

```text
10/
│
├── analytics/
│   └── analytics.sql
│
├── validation/
│   └── validation.sql
│
├── schema.sql
├── load_dimensions.sql
├── load_fact.sql
├── load_bridges.sql
└── README.md
```

---

## How to Run

Run the SQL scripts in this order:

```text
1. schema.sql
2. load_dimensions.sql
3. load_fact.sql
4. load_bridges.sql
5. validation/validation.sql
6. analytics/analytics.sql
```

The validation script should be run after loading the warehouse to verify data integrity.

The analytics script can then be used to perform the analytical queries.

---

## SQL Concepts Used

The project demonstrates practical use of:

- Joins
- Aggregations
- Subqueries
- `GROUP BY`
- `HAVING`
- CTEs
- `RANK()`
- `DENSE_RANK()`
- `LAG()`
- Date-based analysis
- Data validation

---

## Key Design Concepts

### Dimensional Modeling

The warehouse separates measurable game data from descriptive dimensions to make analytical queries easier to write and understand.

### Bridge Tables

Bridge tables are used to represent many-to-many relationships such as games and genres, developers, publishers, languages, and tags.

### Date Dimension

A dedicated date dimension allows historical and time-based analysis without repeatedly deriving calendar information from the fact table.

### Snapshot Fact Table

The snapshot-based fact table allows game metrics to be analyzed across different dates rather than only representing the latest state.

---

## Project Status

**Completed**

The warehouse has been created, populated, validated, and used for analytical SQL queries.
