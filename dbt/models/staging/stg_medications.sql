with source as (
    select * from {{ source('synthea_bronze', 'raw_medications') }}
),

renamed as (
    select 
        cast(start as timestamp) as medication_start_at,
        cast(stop as timestamp) as medication_stop_at,
        patient as patient_id,
        payer as payer_id,
        encounter as encounter_id,
        code as rxcui_code, -- RxNorm Concept Unique Identifiers
        description as medication_description,
        cast(base_cost as decimal(18,2)) as medication_base_cost,
        cast(payer_coverage as decimal(18,2)) as payer_coverage,
        cast(dispenses as integer) as dispenses,
        cast(totalcost as decimal(18,2)) as medication_total_cost,
        reasoncode as reason_code,
        reasondescription as reason_description,
        _ingested_at
    from source
)

select * from renamed