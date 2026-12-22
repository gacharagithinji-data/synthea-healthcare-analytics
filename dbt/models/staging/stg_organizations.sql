with source as (
    select * from {{ source('synthea_bronze', 'raw_organizations') }}
),

renamed as (
    select
        id as organization_id,
        upper(name) as organization_name,
        upper(address) as street_address,
        initcap(city) as city,
        state as state_code,
        zip as zip_code,
        cast(lat as double) as latitude,
        cast(lon as double) as longitude,
        phone as phone_number,
        cast(revenue as decimal(18,2)) as revenue,
        cast(utilization as integer) as utilization_count,
        _ingested_at
    from source
)

select * from renamed