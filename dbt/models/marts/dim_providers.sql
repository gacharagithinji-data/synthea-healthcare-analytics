with providers as (
    select * from {{ ref('stg_providers') }}
),

states as (
    select * from {{ ref('us_states') }}
),

final as (
    select
        p.provider_id,
        p.organization_id,
        p.first_name,
        p.last_name,
        p.gender,
        p.speciality,
        p.street_address,
        p.city,
        s.state_name,
        p.zip_code,
        p.utilization_count
    from providers as p
    left join states as s
        on p.state_code = s.state_code
)

select * from final