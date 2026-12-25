
  
  create view "football"."main"."stg_standings__dbt_tmp" as (
    WITH source AS (

    SELECT *
    FROM "football"."main"."raw_standings"
    WHERE standing_type = 'TOTAL'

)

SELECT
    source_file,
    competition_code,
    season,
    CAST(record ->> '$.team.id' AS INTEGER) AS team_id,
    record ->> '$.team.name' AS team_name,
    CAST(record ->> '$.position' AS INTEGER) AS league_position,
    CAST(record ->> '$.playedGames' AS INTEGER) AS played_games,
    CAST(record ->> '$.won' AS INTEGER) AS won,
    CAST(record ->> '$.draw' AS INTEGER) AS drawn,
    CAST(record ->> '$.lost' AS INTEGER) AS lost,
    CAST(record ->> '$.points' AS INTEGER) AS points,
    CAST(record ->> '$.goalsFor' AS INTEGER) AS goals_for,
    CAST(record ->> '$.goalsAgainst' AS INTEGER) AS goals_against

FROM source
  );
