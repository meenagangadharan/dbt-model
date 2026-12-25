# dbt-model

## Pull scorer reliance data

The [pull_football_reliance.py](pull_football_reliance.py) script downloads
the top 10 scorers and standings for La Liga, the Premier League, and Serie A
for seasons 2023 and 2024. In football-data.org, `2023` means the 2023/24
season and `2024` means the 2024/25 season.

Set your API token and run:

```bash
export FOOTBALL_DATA_API_KEY='your-token'
python pull_football_reliance.py
```

The script writes raw API responses to `data/football_data/`, overwriting the
fixed `{competition}_{season}_{endpoint}.json` files on rerun. It does not
calculate team reliance; that analysis is intended for dbt. The script makes
12 requests, paced at least 6.5 seconds apart to stay within the free-tier
limit of 10 requests per minute.

## Load extracted JSON into DuckDB

After the extracted `*_scorers.json` and `*_standings.json` files are present
under `data/football_data/`, run [load_raw_json.py](load_raw_json.py) from the
repository root:

```bash
python data/source_ingestion/load_raw_json.py
```

The script requires the Python `duckdb` package (and uses the repository's
Python environment). Install project dependencies if needed:

```bash
python -m pip install -r requirements.txt
```

The loader creates or replaces these tables in `data/football.duckdb`:

- `raw_scorers` for records in the `scorers` array of every
  `*_scorers.json` file.
- `raw_standings` for team-table records in the `standings[].table` arrays of
  every `*_standings.json` file.

Both tables include `source_file`, `competition_code`, `season`, and the
nested API record in a `record` JSON column. `raw_standings` also includes
`standing_type`, sourced from the standing record's `type` field.

The script replaces each table on every run, so rerunning it reloads the
current extracted JSON files and removes rows left from a previous run. To
check the loaded data:

```bash
python - <<'PY'
import duckdb

con = duckdb.connect("data/football.duckdb", read_only=True)
print(con.execute("SELECT * FROM raw_scorers LIMIT 10").fetchall())
print(con.execute("SELECT * FROM raw_standings LIMIT 10").fetchall())
con.close()
PY
```

