
  
  create view "football"."main"."stg_scorers__dbt_tmp" as (
    WITH source AS (

    SELECT *
    FROM "football"."main"."raw_scorers"

)

SELECT
    source_file,
    competition_code,
    season,
    CAST(record ->> '$.player.id' AS INTEGER) AS player_id,
    record ->> '$.player.name' AS player_name,
    CAST(record ->> '$.team.id' AS INTEGER) AS team_id,
    record ->> '$.team.name' AS team_name,
    CAST(record ->> '$.goals' AS INTEGER) AS goals

FROM source
  );
