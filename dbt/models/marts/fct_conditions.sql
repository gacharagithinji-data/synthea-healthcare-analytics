with conditions as (
    select * from {{ ref('stg_conditions') }}
),

final as (
    select
        -- Surrogate key as primary key for each condition record
        md5(
            concat_ws(
                '||',
                coalesce(patient_id, ''),
                coalesce(encounter_id, ''),
                coalesce(snomed_code, ''),
                coalesce(cast(condition_start_date as string), '')
            )
        ) as condition_id,

        -- Foreign keys
        patient_id,
        encounter_id,

        -- Time attributes
        condition_start_date,
        condition_stop_date,

        -- Condition attributes
        snomed_code,
        condition_description,
        case
            when condition_stop_date is not null then true
            else false
        end as is_resolved,
        case
            when condition_stop_date is not null then
                datediff(condition_stop_date, condition_start_date)
            else null
        end as condition_duration_days
    from conditions
)

select * from final