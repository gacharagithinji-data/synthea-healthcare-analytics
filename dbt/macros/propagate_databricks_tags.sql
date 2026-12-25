-- File: dbt/macros/propagate_databricks_tags.sql

{% macro _collect_upstream_tags(node_id, visited, inherited_table_tags, inherited_col_tags, is_direct_parent=true) %}
    {% if node_id not in visited %}
        {% do visited.append(node_id) %}
        {% set parent = graph.nodes.get(node_id) %}
        {% if parent is not none and parent.resource_type == 'model' %}
            {# First recurse further upstream so closer parents take precedence #}
            {% for grandparent_id in parent.depends_on.nodes %}
                {% do _collect_upstream_tags(grandparent_id, visited, inherited_table_tags, inherited_col_tags, false) %}
            {% endfor %}

            {# Inherit table-level tags from direct parent models #}
            {% if is_direct_parent %}
                {% set parent_table_tags = parent.config.get('databricks_tags', {}) %}
                {% for k, v in parent_table_tags.items() %}
                    {% do inherited_table_tags.update({k: v}) %}
                {% endfor %}
            {% endif %}

            {# Inherit column-level tags across all upstream hops (Silver -> Intermediate -> Gold) #}
            {% for col_name, col_meta in parent.columns.items() %}
                {% set col_tags = col_meta.config.get('databricks_tags', {}) %}
                {% if col_tags %}
                    {% if col_name not in inherited_col_tags %}
                        {% do inherited_col_tags.update({col_name: {}}) %}
                    {% endif %}
                    {% for k, v in col_tags.items() %}
                        {% do inherited_col_tags[col_name].update({k: v}) %}
                    {% endfor %}
                {% endif %}
            {% endfor %}
        {% endif %}
    {% endif %}
{% endmacro %}

{% macro propagate_databricks_tags(results) %}
    {% if execute %}
        {% for res in results %}
            {% set node = res.node %}
            {% if node.resource_type == 'model' and res.status in ['success', 'pass'] %}
                {% set relation_type = 'VIEW' if node.config.materialized == 'view' else 'TABLE' %}
                {% set target_relation = adapter.get_relation(
                    database=node.database,
                    schema=node.schema,
                    identifier=node.alias
                ) %}

                {% if target_relation is not none %}
                    {% set inherited_table_tags = {} %}
                    {% set inherited_col_tags = {} %}
                    {% set visited = [] %}

                    {% for parent_id in node.depends_on.nodes %}
                        {% do _collect_upstream_tags(parent_id, visited, inherited_table_tags, inherited_col_tags, true) %}
                    {% endfor %}

                    {# Apply inherited table-level tags #}
                    {% if inherited_table_tags %}
                        {% set tag_pairs = [] %}
                        {% for k, v in inherited_table_tags.items() %}
                            {% do tag_pairs.append("'" ~ k ~ "' = '" ~ v ~ "'") %}
                        {% endfor %}
                        {% set sql_table_tags %}
                            ALTER {{ relation_type }} {{ target_relation }} SET TAGS ({{ tag_pairs | join(', ') }})
                        {% endset %}
                        {% do run_query(sql_table_tags) %}
                    {% endif %}

                    {# Apply inherited column-level tags for matching column names #}
                    {% set target_cols = adapter.get_columns_in_relation(target_relation) | map(attribute='name') | map('lower') | list %}
                    {% for col_name, tags in inherited_col_tags.items() %}
                        {% if col_name | lower in target_cols and tags %}
                            {% set col_tag_pairs = [] %}
                            {% for k, v in tags.items() %}
                                {% do col_tag_pairs.append("'" ~ k ~ "' = '" ~ v ~ "'") %}
                            {% endfor %}
                            {% set sql_col_tags %}
                                ALTER {{ relation_type }} {{ target_relation }} ALTER COLUMN `{{ col_name }}` SET TAGS ({{ col_tag_pairs | join(', ') }})
                            {% endset %}
                            {% do run_query(sql_col_tags) %}
                        {% endif %}
                    {% endfor %}
                {% endif %}
            {% endif %}
        {% endfor %}
    {% endif %}
{% endmacro %}
