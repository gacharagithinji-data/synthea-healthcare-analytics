with encounters as (
    select * from {{ ref('stg_encounters') }}
),

patients as (
    select * from {{ ref('stg_patients') }}
),

enriched as (
    select
        e.encounter_id,
        e.patient_id,
        e.organization_id,
        e.provider_id,
        e.payer_id,
        e.encounter_class,
        e.encounter_code,
        e.encounter_description,
        e.encounter_start_at,
        e.encounter_stop_at,

        -- Patient age at the start of the encounter (in full years)
        least(cast(floor(datediff(cast(e.encounter_start_at as date), p.birth_date) / 365.25) as int), 90) as patient_age_at_encounter,

        -- Encounter length of stay in hours
        round((unix_timestamp(e.encounter_stop_at) - unix_timestamp(e.encounter_start_at)) / 3600, 2) as encounter_length_hours,
        e.base_encounter_cost,
        e.total_claim_cost,
        e.payer_coverage,

        -- Out-of-pocket cost
        case
            when e.total_claim_cost is null or e.payer_coverage is null then null
            else
                greatest(e.total_claim_cost - e.payer_coverage, cast(0 as decimal(18,2)))
        end as out_of_pocket_cost,

        e.reason_code,
        e.reason_description

    from encounters as e
    left join patients as p
        on e.patient_id = p.patient_id
)

select * from enriched