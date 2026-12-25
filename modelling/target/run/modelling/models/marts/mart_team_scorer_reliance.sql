
  
  create view "football"."main"."mart_team_scorer_reliance__dbt_tmp" as (
    WITH standings AS (

    SELECT *
    FROM "football"."main"."stg_standings"

),

top_scorers AS (

    SELECT *
    FROM "football"."main"."int_team_top_scorer_goals"

),

team_reliance AS (

    SELECT
        s.competition_code,
        s.season,
        s.team_id,
        s.team_name,
        s.goals_for AS total_team_goals,

        COALESCE(t.top_scorer_count, 0)
            AS top_scorer_count,

        COALESCE(t.top_scorer_goals, 0)
            AS top_scorer_goals,

        100.0 * COALESCE(t.top_scorer_goals, 0)
            / NULLIF(s.goals_for, 0)
            AS reliance_pct

    FROM standings s

    LEFT JOIN top_scorers t
        ON s.competition_code = t.competition_code
        AND s.season = t.season
        AND s.team_id = t.team_id

)

SELECT
    *,
    DENSE_RANK() OVER (
        PARTITION BY competition_code, season
        ORDER BY reliance_pct DESC NULLS LAST
    ) AS reliance_rank

FROM team_reliance
  );
