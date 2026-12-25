
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select season
from "football"."main"."stg_scorers"
where season is null



  
  
      
    ) dbt_internal_test