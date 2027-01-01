{% macro apply_databricks_column_masks(results) %}
  {% if execute and target.name == 'prod' %}
    {% set tag_query %}
      select table_name, column_name, tag_name
      from {{ target.database }}.information_schema.column_tags
      where schema_name = 'gold'
        and tag_name in ('pii', 'phi')
        and tag_value = 'true'
        and column_name not like '%_id'
    {% endset %}
    
    {% set tagged_cols = run_query(tag_query) %}
    {% for row in tagged_cols %}
      {% if row['column_name'] in ('birth_date', 'death_date') %}
        {% do run_query("alter table " ~ target.database ~ ".gold." ~ row['table_name'] ~ " alter column " ~ row['column_name'] ~ " set mask " ~ target.database ~ ".gold.mask_phi_date") %}
      {% else %}
        {% do run_query("alter table " ~ target.database ~ ".gold." ~ row['table_name'] ~ " alter column " ~ row['column_name'] ~ " set mask " ~ target.database ~ ".gold.mask_pii_string") %}
      {% endif %}
    {% endfor %}
  {% endif %}
{% endmacro %}
