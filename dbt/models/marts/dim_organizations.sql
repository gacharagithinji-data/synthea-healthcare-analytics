with organizations as (
    select * from {{ ref('stg_organizations') }}
),

states as (
    select * from {{ ref('us_states') }}
),

final as (
    select
        o.organization_id,
        o.organization_name,
        o.street_address,
        o.city,
        s.state_name,
        o.zip_code,
        o.phone_number,
        o.revenue,
        o.utilization_count
    from organizations as o
    left join states as s
        on o.state_code = s.state_code
)

select * from final