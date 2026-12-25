
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select goals_for
from "football"."main"."stg_standings"
where goals_for is null



  
  
      
    ) dbt_internal_test