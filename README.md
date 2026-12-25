# dbt-model

This repository extracts football standings and top-scorer data, loads it into
a DuckDB database, and uses dbt to build staging, intermediate, and mart
models that measure team scorer reliance.

## Project layout

- `data/source_ingestion/` - scripts and documentation for downloading and
  loading source data.
- `data/football_data/` - extracted JSON responses.
- `data/football.duckdb` - local DuckDB database containing raw and dbt-built
  tables.
- `modelling/` - dbt project.
- `requirements.txt` - Python dependencies.

## Setup

Create and activate a virtual environment from the repository root, then install
dependencies:

```bash
python -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

## Load source data

The ingestion scripts download and load the top scorers and standings for La
Liga, the Premier League, and Serie A for the 2023 and 2024 seasons.

Set the football-data.org API token and download the source files:

```bash
export FOOTBALL_DATA_API_KEY='your-token'
python data/source_ingestion/pull_football_reliance.py
```

Load the extracted JSON files into DuckDB:

```bash
python data/source_ingestion/load_raw_json.py
```

The loader creates or replaces `raw_scorers` and `raw_standings` in
`data/football.duckdb`. See
[`data/source_ingestion/README.md`](data/source_ingestion/README.md) for
details.

## Run dbt

Run dbt commands from the dbt project directory:

```bash
cd modelling
dbt run --profiles-dir .
dbt test --profiles-dir .
```

The development profile connects to `../data/football.duckdb`. dbt builds:

- staging models: `stg_scorers` and `stg_standings`
- intermediate model: `int_team_top_scorer_goals`
- mart model: `mart_team_scorer_reliance`

## Tests

Schema tests in `modelling/models/staging/schema.yml` check required staging
columns and accepted competition and season values.

The SQL data tests in `modelling/tests/` check additional data-quality rules:

- `assert_scorers_goals_not_negative.sql` - scorer goal totals are not null or
  negative.
- `assert_standings_game_record_consistent.sql` - standing game totals are
  present and wins, draws, and losses equal games played.
- `assert_mart_reliance_pct_between_zero_and_100.sql` - non-null reliance
  percentages are between 0 and 100.
- `assert_mart_team_season_unique.sql` - each team appears once per
  competition and season in the mart.

## Outputs

The main output is `mart_team_scorer_reliance`, which joins team standings to
top-scorer totals and calculates:

- `top_scorer_goals`
- `top_scorer_count`
- `reliance_pct` - top-scorer goals as a percentage of team goals
- `reliance_rank` - rank within competition and season

## Check the final output

dbt show --profiles-dir . \
  --inline "SELECT
      competition_code as code,
      season,
      <!-- team_name, -->
      total_team_goals,
      top_scorer_count,
      top_scorer_goals,
      ROUND(reliance_pct, 2) AS reliance_pct
    FROM {{ ref('mart_team_scorer_reliance') }}
    ORDER BY reliance_pct DESC NULLS LAST" \
  --limit 10
