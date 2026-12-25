-- Test: standings records must have complete game totals and won + drawn + lost must equal played_games.
SELECT
    *
FROM "football"."main"."stg_standings"
WHERE played_games IS NULL
   OR won IS NULL
   OR drawn IS NULL
   OR lost IS NULL
   OR won + drawn + lost != played_games