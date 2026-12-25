
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  -- Test: each team must appear only once for a competition and season in the mart.
SELECT
    competition_code,
    season,
    team_id,
    COUNT(*) AS duplicate_count
FROM "football"."main"."mart_team_scorer_reliance"
GROUP BY
    competition_code,
    season,
    team_id
HAVING COUNT(*) > 1
  
  
      
    ) dbt_internal_test