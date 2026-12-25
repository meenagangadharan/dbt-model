
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select competition_code
from "football"."main"."stg_standings"
where competition_code is null



  
  
      
    ) dbt_internal_test