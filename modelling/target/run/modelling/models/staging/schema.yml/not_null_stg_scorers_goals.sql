
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select goals
from "football"."main"."stg_scorers"
where goals is null



  
  
      
    ) dbt_internal_test