with source as (
    select * from {{ source('synthea_bronze', 'raw_conditions') }}    
),

renamed as (
    select
        cast(start as date) as condition_start_date,
        cast(stop as date) as condition_stop_date,
        patient as patient_id,
        encounter as encounter_id,
        code as snomed_code,
        description as condition_description,
        _ingested_at
    from source
)

select * from renamed