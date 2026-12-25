SELECT
    competition_code,
    season,
    team_name,
    total_team_goals,
    top_scorer_count,
    top_scorer_goals,
    ROUND(reliance_pct, 2) AS reliance_pct,
    reliance_rank

FROM {{ ref('mart_team_scorer_reliance') }}

WHERE reliance_rank = 1

ORDER BY competition_code, season, team_id