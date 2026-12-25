
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select season
from "football"."main"."stg_standings"
where season is null



  
  
      
    ) dbt_internal_test