with encounters as (
    select
        encounter_id,
        patient_id
    from {{ ref('stg_encounters') }}
),

condition_summary as (
    select
        encounter_id,
        count(*) as diagnoses_count,
        count(distinct snomed_code) as distinct_diagnoses_count
    from {{ ref('stg_conditions') }}
    where encounter_id is not null
    group by encounter_id
),

medication_summary as (
    select
        encounter_id,
        count(*) as medications_count,
        count(distinct rxcui_code) as distinct_medications_count,
        coalesce(sum(dispenses), 0) as total_dispenses,
        coalesce(sum(medication_total_cost), cast(0 as decimal(18,2))) as medications_total_cost
    from {{ ref('stg_medications') }}
    where encounter_id is not null
    group by encounter_id
),

final as (
    select
        e.encounter_id,
        e.patient_id,
        coalesce(c.diagnoses_count, 0) as diagnoses_count,
        coalesce(c.distinct_diagnoses_count, 0) as distinct_diagnoses_count,
        coalesce(m.medications_count, 0) as medications_count,
        coalesce(m.distinct_medications_count, 0) as distinct_medications_count,
        coalesce(m.total_dispenses, 0) as total_dispenses,
        coalesce(m.medications_total_cost, cast(0 as decimal(18,2))) as medications_total_cost
    from encounters as e
    left join condition_summary as c
        on e.encounter_id = c.encounter_id
    left join medication_summary as m
        on e.encounter_id = m.encounter_id
)

select * from final