with enriched as (
    select * from {{ ref('int_encounters_enriched') }}
),

clinical_summary as (
    select * from {{ ref('int_encounter_clinical_summary') }}
),

final as (
    select
        -- Primary key
        e.encounter_id,

        -- Foreign keys
        e.patient_id,
        e.organization_id,
        e.provider_id,
        e.payer_id,

        -- Time attributes
        cast(e.encounter_start_at as date) as encounter_date,
        e.encounter_start_at,
        e.encounter_stop_at,
        e.encounter_length_hours,
        e.patient_age_at_encounter,

        -- Encounter attributes
        e.encounter_class,
        e.encounter_code,
        e.encounter_description,
        e.reason_code,
        e.reason_description,

        -- Clinical summary/complexity measures
        c.diagnoses_count,
        c.distinct_diagnoses_count,
        c.medications_count,
        c.distinct_medications_count,
        c.total_dispenses,

        -- Cost measures
        e.base_encounter_cost,
        e.total_claim_cost,
        e.payer_coverage,
        e.out_of_pocket_cost,
        c.medications_total_cost
    from enriched as e
    left join clinical_summary as c
        on e.encounter_id = c.encounter_id
)

select * from final