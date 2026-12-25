
  
  create view "football"."main"."int_team_top_scorer_goals__dbt_tmp" as (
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
  );
