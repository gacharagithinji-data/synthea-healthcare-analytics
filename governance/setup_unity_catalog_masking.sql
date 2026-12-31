-- Masking functions
create or replace function healthcare_analytics_prod.gold.mask_pii_string(val string)
  returns string
  return case
            when is_account_group_member('clinical_staff') then val
            else '***Redacted***'
        end;

create or replace function healthcare_analytics_prod.gold.mask_phi_date(val date)
  returns date
  return case
            when val is null then null
            when is_account_group_member('clinical_staff') then val 
            else date('1900-01-01')
        end;

create or replace function healthcare_analytics_prod.gold.mask_phi_age(val int)
  returns int
  return case
            when val is null then null
            when is_account_group_member('clinical_staff') then val 
            when val >= 90 then 90
            else val
        end;

-- Attach masks to sensitive columns on dim_patients

alter table healthcare_analytics_prod.gold.dim_patients
    alter column first_name set mask healthcare_analytics_prod.gold.mask_pii_string;

alter table healthcare_analytics_prod.gold.dim_patients
    alter column last_name set mask healthcare_analytics_prod.gold.mask_pii_string;

alter table healthcare_analytics_prod.gold.dim_patients
    alter column ssn set mask healthcare_analytics_prod.gold.mask_pii_string;

alter table healthcare_analytics_prod.gold.dim_patients
    alter column drivers_license set mask healthcare_analytics_prod.gold.mask_pii_string;

alter table healthcare_analytics_prod.gold.dim_patients
    alter column passport set mask healthcare_analytics_prod.gold.mask_pii_string;

alter table healthcare_analytics_prod.gold.dim_patients
    alter column street_address set mask healthcare_analytics_prod.gold.mask_pii_string;

alter table healthcare_analytics_prod.gold.dim_patients
    alter column zip_code set mask healthcare_analytics_prod.gold.mask_pii_string;

alter table healthcare_analytics_prod.gold.dim_patients
    alter column birth_place set mask healthcare_analytics_prod.gold.mask_pii_string;

alter table healthcare_analytics_prod.gold.dim_patients
    alter column birth_date set mask healthcare_analytics_prod.gold.mask_phi_date;

alter table healthcare_analytics_prod.gold.dim_patients
    alter column death_date set mask healthcare_analytics_prod.gold.mask_phi_date;

alter table healthcare_analytics_prod.gold.dim_patients
    alter column age set mask healthcare_analytics_prod.gold.mask_phi_age;

-- Attach masks to sensitive columns on dim_providers
alter table healthcare_analytics_prod.gold.dim_providers
    alter column first_name set mask healthcare_analytics_prod.gold.mask_pii_string;

alter table healthcare_analytics_prod.gold.dim_providers
    alter column last_name set mask healthcare_analytics_prod.gold.mask_pii_string;

alter table healthcare_analytics_prod.gold.dim_providers
    alter column street_address set mask healthcare_analytics_prod.gold.mask_pii_string;

alter table healthcare_analytics_prod.gold.dim_providers
    alter column zip_code set mask healthcare_analytics_prod.gold.mask_pii_string;

-- Attach masks to sensitive columns on fct_encounters
alter table healthcare_analytics_prod.gold.fct_encounters
    alter column patient_age_at_encounter set mask healthcare_analytics_prod.gold.mask_phi_age;

