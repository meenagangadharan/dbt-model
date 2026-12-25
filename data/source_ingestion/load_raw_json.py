#!/usr/bin/env python3

import json
import re
from pathlib import Path

import duckdb


DATA_DIR = Path(__file__).resolve().parents[1]
FOOTBALL_DATA_DIR = DATA_DIR / "football_data"
DATABASE_PATH = DATA_DIR / "football.duckdb"


def source_metadata(path: Path, endpoint: str):
    match = re.fullmatch(r"([A-Za-z0-9]+)_(\d+)_(scorers|standings)\.json", path.name)
    if not match:
        raise ValueError(f"Unexpected {endpoint} filename: {path.name}")

    competition_code, season, file_endpoint = match.groups()
    if file_endpoint != endpoint:
        raise ValueError(f"Filename endpoint mismatch for {path.name}")

    return competition_code, int(season)


def load_scorers(connection: duckdb.DuckDBPyConnection):
    rows = []
    files = sorted(FOOTBALL_DATA_DIR.glob("*_scorers.json"))

    for path in files:
        competition_code, season = source_metadata(path, "scorers")
        payload = json.loads(path.read_text(encoding="utf-8"))
        for record in payload.get("scorers", []):
            rows.append(
                (
                    path.name,
                    competition_code,
                    season,
                    json.dumps(record, ensure_ascii=False),
                )
            )

    connection.execute(
        """
        CREATE OR REPLACE TABLE raw_scorers (
            source_file VARCHAR,
            competition_code VARCHAR,
            season INTEGER,
            record JSON
        )
        """
    )
    connection.executemany(
        "INSERT INTO raw_scorers VALUES (?, ?, ?, cast(? AS JSON))",
        rows,
    )
    return len(files), len(rows)


def load_standings(connection: duckdb.DuckDBPyConnection):
    rows = []
    files = sorted(
        FOOTBALL_DATA_DIR.glob("*_standings.json")
    )

    for path in files:
        competition_code, season = source_metadata(
            path, "standings"
        )

        payload = json.loads(
            path.read_text(encoding="utf-8")
        )

        for standing in payload["standings"]:
            standing_type = standing["type"]

            for record in standing["table"]:
                rows.append(
                    (
                        path.name,
                        competition_code,
                        season,
                        standing_type,
                        json.dumps(
                            record,
                            ensure_ascii=False
                        ),
                    )
                )

    connection.execute("""
        CREATE OR REPLACE TABLE raw_standings (
            source_file VARCHAR,
            competition_code VARCHAR,
            season INTEGER,
            standing_type VARCHAR,
            record JSON
        )
    """)

    connection.executemany(
        """
        INSERT INTO raw_standings
        VALUES (?, ?, ?, ?, CAST(? AS JSON))
        """,
        rows,
    )

    return len(files), len(rows)


def main():
    if not FOOTBALL_DATA_DIR.is_dir():
        raise FileNotFoundError(f"Football data directory not found: {FOOTBALL_DATA_DIR}")

    DATABASE_PATH.parent.mkdir(parents=True, exist_ok=True)
    with duckdb.connect(str(DATABASE_PATH)) as connection:
        scorers_file_count, scorers_row_count = load_scorers(connection)
        standings_file_count, standings_row_count = load_standings(connection)

    print(
        f"Loaded {scorers_row_count} records from {scorers_file_count} scorer files "
        f"into raw_scorers"
    )
    print(
        f"Loaded {standings_row_count} records from {standings_file_count} standings files "
        f"into raw_standings"
    )


if __name__ == "__main__":
    main()
