with source as (
    select * from {{ source('synthea_bronze', 'raw_patients') }}
),

renamed as (
    select
        id as patient_id,
        cast(birthdate as date) as birth_date,
        cast(deathdate as date) as death_date,
        ssn,
        drivers as drivers_license,
        passport,
        prefix as name_prefix,
        first as first_name,
        middle as middle_name,
        last as last_name,
        suffix as name_suffix,
        maiden as maiden_name,
        marital as marital_status,
        race,
        ethnicity,
        gender,
        birthplace as birth_place,
        address as street_address,
        city,
        state,
        {{ dbt.split_part(string_text = 'ltrim(county)', delimiter_text = "' '", part_number = 1) }} as county,
        zip as zip_code,
        cast(lat as double) as latitude,
        cast(lon as double) as longitude,
        cast(healthcare_expenses as decimal(18,2)) as healthcare_expenses,
        cast(healthcare_coverage as decimal(18,2)) as healthcare_coverage,
        cast(income as decimal(18,2)) as income,
        _ingested_at
    from source
)

select * from renamed