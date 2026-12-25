WITH scorers AS (

    SELECT *
    FROM "football"."main"."stg_scorers"

)

SELECT
    competition_code,
    season,
    team_id,
    COUNT(DISTINCT player_id) AS top_scorer_count,
    SUM(goals) AS top_scorer_goals

FROM scorers

GROUP BY
    competition_code,
    season,
    team_id