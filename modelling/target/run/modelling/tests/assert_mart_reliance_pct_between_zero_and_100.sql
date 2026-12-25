
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  -- Test: a calculated reliance percentage must be null or between 0% and 100%.
SELECT
    *
FROM "football"."main"."mart_team_scorer_reliance"
WHERE reliance_pct IS NOT NULL
  AND (reliance_pct < 0 OR reliance_pct > 100)
  
  
      
    ) dbt_internal_test