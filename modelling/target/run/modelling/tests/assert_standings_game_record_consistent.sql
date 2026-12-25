
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  -- Test: standings records must have complete game totals and won + drawn + lost must equal played_games.
SELECT
    *
FROM "football"."main"."stg_standings"
WHERE played_games IS NULL
   OR won IS NULL
   OR drawn IS NULL
   OR lost IS NULL
   OR won + drawn + lost != played_games
  
  
      
    ) dbt_internal_test