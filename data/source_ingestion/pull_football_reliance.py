#!/usr/bin/env python3

import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path
import ssl
import truststore

SSL_CONTEXT = truststore.SSLContext(
    ssl.PROTOCOL_TLS_CLIENT
)
API_BASE_URL = "https://api.football-data.org/v4"
COMPETITIONS = {
    "La Liga": "PD",
    "Premier League": "PL",
    "Serie A": "SA",
}
SEASONS = (2023, 2024)
REQUEST_INTERVAL_SECONDS = 6.5
OUTPUT_DIR = Path(__file__).resolve().parents[1] / "football_data"


def api_get(path, api_token, params=None):
    query = urllib.parse.urlencode(params or {})
    url = f"{API_BASE_URL}{path}"
    if query:
        url = f"{url}?{query}"

    request = urllib.request.Request(
        url,
        headers={
            "X-Auth-Token": api_token,
            "Accept": "application/json",
        },
    )

    for attempt in range(5):
        try:
            with urllib.request.urlopen(request,timeout=30,context=SSL_CONTEXT) as response:
                return json.load(response)
        except urllib.error.HTTPError as error:
            body = error.read().decode("utf-8", errors="replace")
            if error.code in (429, 500, 502, 503, 504) and attempt < 4:
                retry_after = error.headers.get("Retry-After")
                delay = int(retry_after) if retry_after and retry_after.isdigit() else 2 ** attempt
                time.sleep(delay)
                continue
            raise RuntimeError(f"API request failed ({error.code}) for {url}: {body}") from error
        except (urllib.error.URLError, TimeoutError) as error:
            if attempt < 4:
                time.sleep(2 ** attempt)
                continue
            raise RuntimeError(f"API request failed for {url}: {error}") from error

    raise RuntimeError(f"API request failed for {url}")


def main():
    api_token = os.getenv("FOOTBALL_DATA_API_KEY")
    if not api_token:
        print("FOOTBALL_DATA_API_KEY is not set.", file=sys.stderr)
        print("Export it before running: export FOOTBALL_DATA_API_KEY='...'", file=sys.stderr)
        return 1

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    request_count = 0
    for competition_name, competition_code in COMPETITIONS.items():
        for season in SEASONS:
            for endpoint in ("scorers", "standings"):
                if request_count:
                    time.sleep(REQUEST_INTERVAL_SECONDS)
                print(
                    f"Pulling {competition_name} {season} {endpoint}...",
                    flush=True,
                )
                payload = api_get(
                    f"/competitions/{competition_code}/{endpoint}",
                    api_token,
                    {"season": season, "limit": 10} if endpoint == "scorers" else {"season": season},
                )
                request_count += 1

                output_path = OUTPUT_DIR / f"{competition_code}_{season}_{endpoint}.json"
                output_path.write_text(
                    json.dumps(payload, ensure_ascii=False, indent=2),
                    encoding="utf-8",
                )
    print(f"Saved 12 raw API responses to {OUTPUT_DIR}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
