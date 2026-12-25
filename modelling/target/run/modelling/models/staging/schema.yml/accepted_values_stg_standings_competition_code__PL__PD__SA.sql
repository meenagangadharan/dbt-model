
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with all_values as (

    select
        competition_code as value_field,
        count(*) as n_records

    from "football"."main"."stg_standings"
    group by competition_code

)

select *
from all_values
where value_field not in (
    'PL','PD','SA'
)



  
  
      
    ) dbt_internal_test