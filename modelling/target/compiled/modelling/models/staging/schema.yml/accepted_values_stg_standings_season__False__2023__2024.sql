
    
    

with all_values as (

    select
        season as value_field,
        count(*) as n_records

    from "football"."main"."stg_standings"
    group by season

)

select *
from all_values
where value_field not in (
    2023,2024
)


