
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  -- Test: scorer records must have non-negative, non-null goal totals.
SELECT
    *
FROM "football"."main"."stg_scorers"
WHERE goals IS NULL
   OR goals < 0
  
  
      
    ) dbt_internal_test