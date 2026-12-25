with patients as (
    select * from {{ ref('stg_patients') }}
),

final as (
    select
        patient_id,
        name_prefix,
        first_name,
        last_name,
        ssn,
        drivers_license,
        passport,
        birth_date,
        death_date,
        case
            when death_date is not null then true
            else false
        end as is_deceased,
        cast(floor(datediff(coalesce(death_date, current_date()), birth_date) / 365.25) as integer) as age,
        marital_status,
        race,
        ethnicity,
        gender,
        birth_place,
        street_address,
        city,
        county,
        state,
        zip_code,
        healthcare_expenses,
        healthcare_coverage,
        income
    from patients
)

select * from final