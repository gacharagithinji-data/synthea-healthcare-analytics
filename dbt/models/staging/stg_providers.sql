with source as (
    select * from {{ source('synthea_bronze', 'raw_providers') }}
),

renamed as (
    select
        id as provider_id,
        organization as organization_id,
        {{ dbt.split_part(string_text = 'ltrim(name)', delimiter_text = "' '", part_number = 1) }} as first_name,
        {{ dbt.split_part(string_text = 'ltrim(name)', delimiter_text = "' '", part_number = 2) }} as last_name,
        gender,
        speciality,
        upper(address) as street_address,
        initcap(city) as city,
        state as state_code,
        zip as zip_code,
        cast(lat as double) as latitude,
        cast(lon as double) as longitude,
        cast(utilization as integer) as utilization_count,
        cast(procedures as integer) as procedures_count,
        _ingested_at
    from source
)

select * from renamed